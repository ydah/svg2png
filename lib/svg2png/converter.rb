# frozen_string_literal: true

require 'rmagick'
require 'fileutils'

module Svg2png
  class Converter
    attr_accessor :width, :height, :quality, :maintain_aspect_ratio
    attr_reader :input_path

    def initialize(input_path, options = {})
      @input_path = input_path
      @width = options[:width]
      @height = options[:height]
      @quality = options[:quality] || 95
      @maintain_aspect_ratio = options.fetch(:maintain_aspect_ratio, true)

      validate_input!
    end

    def convert(output_path)
      image = read_svg
      image = resize_image(image) if @width || @height
      image.background_color = 'transparent'
      image.format = 'PNG'
      output_dir = File.dirname(output_path)
      FileUtils.mkdir_p(output_dir)
      image.write(output_path) do |img|
        img.quality = @quality
      end
      image.destroy!
      output_path
    rescue Magick::ImageMagickError => e
      raise ConversionError, "Failed to convert SVG: #{e.message}"
    end

    private

    def validate_input!
      raise ArgumentError, 'Input file is required' if @input_path.nil? || @input_path.empty?
      raise FileNotFoundError, "Input file does not exist: #{@input_path}" unless File.exist?(@input_path)

      return if File.extname(@input_path).downcase == '.svg'

      raise ArgumentError, 'Input file must be an SVG file'
    end

    def read_svg
      image_list = Magick::Image.read(@input_path).first

      raise ConversionError, 'Failed to read SVG file' if image_list.nil?

      image_list
    end

    def resize_image(image)
      original_width = image.columns
      original_height = image.rows

      target_width = @width
      target_height = @height

      if @maintain_aspect_ratio
        if target_width && target_height.nil?
          aspect_ratio = original_height.to_f / original_width
          target_height = (target_width * aspect_ratio).round
        elsif target_height && target_width.nil?
          aspect_ratio = original_width.to_f / original_height
          target_width = (target_height * aspect_ratio).round
        else
          width_ratio = target_width.to_f / original_width
          height_ratio = target_height.to_f / original_height
          ratio = [width_ratio, height_ratio].min

          target_width = (original_width * ratio).round
          target_height = (original_height * ratio).round
        end
      else
        target_width ||= original_width
        target_height ||= original_height
      end

      image.resize(target_width, target_height)
    end
  end

  class ConversionError < StandardError; end
  class FileNotFoundError < StandardError; end
end
