# frozen_string_literal: true

require 'yaml'

module Svg2png
  class Config
    attr_accessor :default_width, :default_height, :default_quality,
                  :maintain_aspect_ratio, :output_dir, :presets

    def initialize
      @default_width = nil
      @default_height = nil
      @default_quality = 95
      @maintain_aspect_ratio = true
      @output_dir = './output'
      @presets = {}
      load_default_config
    end

    def load_default_config
      default_config_path = File.join(__dir__, '../../config/default.yml')
      load_from_file(default_config_path) if File.exist?(default_config_path)
    end

    def load_from_file(file_path)
      return unless File.exist?(file_path)

      config_data = YAML.load_file(file_path)

      if config_data['default']
        @default_width = config_data['default']['width']
        @default_height = config_data['default']['height']
        @default_quality = config_data['default']['quality'] || 95
        @maintain_aspect_ratio = config_data['default']['maintain_aspect_ratio'] != false
        @output_dir = config_data['default']['output_dir'] || './output'
      end

      @presets = config_data['presets'] || {}
    end

    def load_user_config
      user_config_paths = [
        File.expand_path('~/.svg2png.yml'),
        '.svg2png.yml'
      ]

      user_config_paths.each do |path|
        if File.exist?(path)
          load_from_file(path)
          break
        end
      end
    end

    def get_preset(name)
      @presets[name.to_s] || @presets[name.to_sym]
    end

    def self.instance
      @instance ||= new
    end
  end
end
