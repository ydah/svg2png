# frozen_string_literal: true

require 'spec_helper'
require 'svg2png'
require 'tempfile'
require 'fileutils'

RSpec.describe Svg2png do
  it 'has a version number' do
    expect(Svg2png::VERSION).not_to be nil
  end

  describe '.convert' do
    let(:svg_content) do
      <<~SVG
        <svg xmlns="http://www.w3.org/2000/svg" width="100" height="100">
          <rect width="100" height="100" fill="blue"/>
        </svg>
      SVG
    end

    it 'converts SVG to PNG' do
      Dir.mktmpdir do |dir|
        input_file = File.join(dir, 'test.svg')
        output_file = File.join(dir, 'test.png')

        File.write(input_file, svg_content)

        result = Svg2png.convert(input_file, output_file, width: 50)

        expect(File.exist?(output_file)).to be true
        expect(result).to eq(output_file)
      end
    end
  end
end

RSpec.describe Svg2png::Config do
  describe '#initialize' do
    it 'sets default values' do
      config = Svg2png::Config.new
      expect(config.default_quality).to eq(95)
      expect(config.maintain_aspect_ratio).to be true
      expect(config.output_dir).to eq('./output')
    end
  end

  describe '#load_from_file' do
    it 'loads configuration from YAML file' do
      Dir.mktmpdir do |dir|
        config_file = File.join(dir, 'test_config.yml')
        File.write(config_file, <<~YAML)
          default:
            width: 2048
            height: 1536
            quality: 98
            output_dir: ./test_output
          presets:
            test:
              width: 100
              height: 100
        YAML

        config = Svg2png::Config.new
        config.load_from_file(config_file)

        expect(config.default_width).to eq(2048)
        expect(config.default_height).to eq(1536)
        expect(config.default_quality).to eq(98)
        expect(config.output_dir).to eq('./test_output')
        expect(config.presets['test']['width']).to eq(100)
      end
    end
  end

  describe '#get_preset' do
    it 'returns preset configuration' do
      config = Svg2png::Config.new
      config.presets = {
        'thumbnail' => { 'width' => 200, 'height' => 200 }
      }

      preset = config.get_preset('thumbnail')
      expect(preset['width']).to eq(200)
    end
  end
end

RSpec.describe Svg2png::Converter do
  describe '#initialize' do
    it 'raises error when input file does not exist' do
      expect do
        Svg2png::Converter.new('nonexistent.svg')
      end.to raise_error(Svg2png::FileNotFoundError)
    end

    it 'raises error when input is not an SVG file' do
      Dir.mktmpdir do |dir|
        non_svg_file = File.join(dir, 'test.txt')
        File.write(non_svg_file, 'not an svg')

        expect do
          Svg2png::Converter.new(non_svg_file)
        end.to raise_error(ArgumentError, /must be an SVG file/)
      end
    end

    it 'accepts valid SVG file' do
      Dir.mktmpdir do |dir|
        svg_file = File.join(dir, 'test.svg')
        File.write(svg_file, '<svg></svg>')

        expect do
          Svg2png::Converter.new(svg_file)
        end.not_to raise_error
      end
    end
  end

  describe '#convert' do
    let(:svg_content) do
      <<~SVG
        <svg xmlns="http://www.w3.org/2000/svg" width="100" height="100">
          <rect width="100" height="100" fill="red"/>
        </svg>
      SVG
    end

    it 'converts SVG to PNG with specified width' do
      Dir.mktmpdir do |dir|
        input_file = File.join(dir, 'input.svg')
        output_file = File.join(dir, 'output.png')

        File.write(input_file, svg_content)

        converter = Svg2png::Converter.new(input_file, width: 200)
        result = converter.convert(output_file)

        expect(File.exist?(output_file)).to be true
        expect(result).to eq(output_file)
      end
    end

    it "creates output directory if it doesn't exist" do
      Dir.mktmpdir do |dir|
        input_file = File.join(dir, 'input.svg')
        output_dir = File.join(dir, 'nested', 'output')
        output_file = File.join(output_dir, 'output.png')

        File.write(input_file, svg_content)

        converter = Svg2png::Converter.new(input_file)
        converter.convert(output_file)

        expect(File.exist?(output_file)).to be true
      end
    end
  end
end
