# frozen_string_literal: true

require_relative 'lib/svg2png/version'

Gem::Specification.new do |spec|
  spec.name = 'svg2png'
  spec.version = Svg2png::VERSION
  spec.authors = ['Yudai Takada']
  spec.email = ['t.yudai92@gmail.com']

  spec.summary = 'Convert SVG files to PNG images with ease'
  spec.description = 'A CLI tool and Ruby library for converting SVG files to PNG images using ImageMagick/rmagick with configurable resolution and size options'
  spec.homepage = 'https://github.com/ydah/svg2png'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 2.7.0'

  spec.metadata['homepage_uri'] = spec.homepage
  spec.metadata['source_code_uri'] = spec.homepage
  spec.metadata['changelog_uri'] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata['rubygems_mfa_required'] = 'true'

  spec.files = Dir.chdir(__dir__) do
    `git ls-files -z`.split("\x0").reject do |f|
      (File.expand_path(f) == __FILE__) ||
        f.start_with?(*%w[bin/ test/ spec/ features/ .git .circleci appveyor])
    end
  end
  spec.bindir = 'exe'
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ['lib']

  spec.add_dependency 'rmagick', '>= 5', '< 8'
  spec.add_dependency 'thor', '~> 1.0'
end
