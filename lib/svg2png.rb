# frozen_string_literal: true

require_relative 'svg2png/version'
require_relative 'svg2png/config'
require_relative 'svg2png/converter'
require_relative 'svg2png/cli'

module Svg2png
  class Error < StandardError; end

  def self.convert(input_path, output_path, options = {})
    converter = Converter.new(input_path, options)
    converter.convert(output_path)
  end

  def self.configure
    yield(Config.instance) if block_given?
  end

  def self.config
    Config.instance
  end
end
