# frozen_string_literal: true

require 'thor'
require 'json'

module Svg2png
  class CLI < Thor
    class_option :verbose, type: :boolean, aliases: '-v', desc: 'Verbose output'

    desc 'convert INPUT [OUTPUT]', 'Convert SVG file to PNG'
    option :output, type: :string, aliases: '-o', desc: 'Output file path'
    option :width, type: :numeric, aliases: '-w', desc: 'Width in pixels'
    option :height, type: :numeric, aliases: '-h', desc: 'Height in pixels'
    option :quality, type: :numeric, aliases: '-q', desc: 'Quality (1-100)', default: 95
    option :config, type: :string, aliases: '-c', desc: 'Config file path'
    option :preset, type: :string, aliases: '-p', desc: 'Preset name'
    option :output_dir, type: :string, aliases: '-d', desc: 'Output directory'
    option :no_aspect_ratio, type: :boolean, desc: 'Do not maintain aspect ratio'
    def convert(input, output = nil)
      load_config(options[:config])
      output_path = determine_output_path(input, output, options[:output_dir])
      converter_options = build_converter_options(options)

      log "Converting #{input} to #{output_path}..." if options[:verbose]

      converter = Converter.new(input, converter_options)
      result = converter.convert(output_path)

      puts "Successfully converted: #{result}"
    rescue StandardError => e
      error "Error: #{e.message}"
      exit 1
    end

    desc 'batch BATCH_FILE', 'Batch convert SVG files from JSON/YAML configuration'
    option :config, type: :string, aliases: '-c', desc: 'Config file path'
    def batch(batch_file)
      load_config(options[:config])

      unless File.exist?(batch_file)
        error "Batch file not found: #{batch_file}"
        exit 1
      end

      batch_config = load_batch_file(batch_file)

      batch_config['files'].each do |file_config|
        input = file_config['input']
        output = file_config['output']
        file_options = file_config['options'] || {}

        converter_options = build_converter_options(file_options.transform_keys(&:to_sym))

        log "Converting #{input} to #{output}..."

        converter = Converter.new(input, converter_options)
        converter.convert(output)

        puts "✓ #{input} -> #{output}"
      rescue StandardError => e
        error "✗ Failed to convert #{input}: #{e.message}"
      end
    rescue StandardError => e
      error "Batch conversion error: #{e.message}"
      exit 1
    end

    desc 'version', 'Show version'
    def version
      puts "svg2png version #{Svg2png::VERSION}"
    end

    private

    def load_config(config_path)
      config = Config.instance
      config.load_user_config
      config.load_from_file(config_path) if config_path
    end

    def determine_output_path(input, output, output_dir)
      return output if output

      base_dir = output_dir || Config.instance.output_dir || '.'
      base_name = File.basename(input, '.svg')
      File.join(base_dir, "#{base_name}.png")
    end

    def build_converter_options(options)
      config = Config.instance
      if options[:preset]
        preset = config.get_preset(options[:preset])
        if preset
          options = preset.transform_keys(&:to_sym).merge(options)
        else
          error "Warning: Preset '#{options[:preset]}' not found"
        end
      end

      converter_options = {}
      converter_options[:width] = options[:width] || config.default_width
      converter_options[:height] = options[:height] || config.default_height
      converter_options[:quality] = options[:quality] || config.default_quality
      converter_options[:maintain_aspect_ratio] = !options[:no_aspect_ratio] && config.maintain_aspect_ratio

      converter_options.compact
    end

    def load_batch_file(file_path)
      case File.extname(file_path).downcase
      when '.json'
        JSON.parse(File.read(file_path))
      when '.yml', '.yaml'
        YAML.load_file(file_path)
      else
        raise 'Unsupported batch file format. Use JSON or YAML.'
      end
    end

    def log(message)
      puts message if options[:verbose]
    end

    def error(message)
      warn message
    end
  end
end
