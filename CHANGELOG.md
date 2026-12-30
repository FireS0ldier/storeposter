# Changelog

## 0.1.0

First release, for macOS (Apple silicon) and Linux (x86_64 and arm64).

- Background, headline, subtitle and a drawn device frame around raw screenshots, for every device and language in one config.
- Sizes for iPhone, iPhone Duo, iPad, Mac and Google Play, in portrait and landscape.
- One to three devices per picture; text above, below or beside them.
- Text sizes, device color, background pictures, and a separate font for single languages.
- Line breaks for Chinese and Japanese.
- Text that would be drawn wrongly, such as Arabic, Hebrew, Hindi or Thai, is refused with a message.
- `init` asks a few questions and writes the config; `check` lists every mistake in config, pictures and texts.
