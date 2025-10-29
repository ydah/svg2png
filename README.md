# Svg2png

A Ruby gem for converting SVG files to PNG images. Can be used as both a CLI tool and a Ruby library.

## Installation

Add this to your Gemfile:

```ruby
gem 'svg2png'
```

Then execute:

```bash
$ bundle install
```

Or install directly:

```bash
$ gem install svg2png
```

### Dependencies

This gem depends on ImageMagick. Please install it beforehand:

macOS:
```bash
$ brew install imagemagick
```

Ubuntu/Debian:
```bash
$ sudo apt-get install imagemagick libmagickwand-dev
```

CentOS/RHEL:
```bash
$ sudo yum install ImageMagick ImageMagick-devel
```

## Usage

### As a CLI Tool

#### Basic Usage

```bash
# Basic conversion
$ svg2png input.svg

# Specify output destination
$ svg2png input.svg -o output.png

# Specify size
$ svg2png input.svg -w 800 -h 600

# Specify width only (maintain aspect ratio)
$ svg2png input.svg -w 1920

# Use preset
$ svg2png input.svg -p hd

# Use custom config file
$ svg2png input.svg -c custom_config.yml

# Specify output directory
$ svg2png input.svg -d output_dir/

# Verbose output
$ svg2png input.svg -v
```

#### Batch Processing

Convert multiple files at once:

batch_config.json:
```json
{
  "files": [
    {
      "input": "logo.svg",
      "output": "logo.png",
      "options": {
        "width": 512,
        "height": 512
      }
    },
    {
      "input": "icon.svg",
      "output": "icon.png",
      "options": {
        "preset": "thumbnail"
      }
    }
  ]
}
```

Execute:
```bash
$ svg2png batch batch_config.json
```

#### CLI Options

```
-o, --output FILE        Output filename
-w, --width WIDTH        Width (px)
-h, --height HEIGHT      Height (px)
-q, --quality QUALITY    Quality (1-100)
-c, --config FILE        Config file
-p, --preset NAME        Preset name
-d, --output-dir DIR     Output directory
-v, --verbose            Verbose output
--no-aspect-ratio        Don't maintain aspect ratio
--version                Show version
--help                   Show help
```

### As Ruby Code

```ruby
require 'svg2png'

# Simple conversion
Svg2png.convert('input.svg', 'output.png')

# With options
Svg2png.convert('input.svg', 'output.png',
  width: 800,
  height: 600,
  quality: 90
)

# Class-based API
converter = Svg2png::Converter.new('input.svg')
converter.width = 800
converter.height = 600
converter.maintain_aspect_ratio = true
converter.save('output.png')

# Customize configuration
Svg2png.configure do |config|
  config.default_width = 1024
  config.default_quality = 95
end
```

## Configuration File

You can save settings in `~/.svg2png.yml` or `.svg2png.yml`:

```yaml
default:
  width: 1024
  height: 768
  quality: 95
  maintain_aspect_ratio: true
  output_dir: ./output

presets:
  thumbnail:
    width: 200
    height: 200
  hd:
    width: 1920
    height: 1080
  4k:
    width: 3840
    height: 2160
```

## Presets

The following presets are available by default:

- `thumbnail`: 200x200
- `icon`: 512x512
- `hd` / `fullhd`: 1920x1080
- `4k`: 3840x2160

## Development

```bash
$ git clone https://github.com/yourusername/svg2png.git
$ cd svg2png
$ bundle install
$ bundle exec rspec
```

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE.txt) file for details.

## Contributing

Please submit bug reports and feature requests to [GitHub Issues](https://github.com/yourusername/svg2png/issues).

Pull requests are also welcome!
