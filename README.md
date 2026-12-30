# StorePoster

[![BloodPkg](https://bloodpkg.org/badge/fires0ldier/storeposter.svg)](https://bloodpkg.org/pkg/fires0ldier/storeposter/)

App Store and Google Play screenshots from the command line. You give it raw simulator screenshots and one JSON file. It draws the background, the headline and a device around each one, in every size and language you list.

![Four finished screenshots: three for iPhone, one of them with two devices, and one for iPad](docs/example.png)

- One config for all devices, languages and shots.
- Long headlines wrap evenly and shrink until they fit, so a German title doesn't break an English layout.
- `check` lists every mistake before anything is drawn: a missing translation or picture, a character the font doesn't have, a misspelled key.
- Pictures are opaque RGB files, because App Store Connect refuses transparency.
- The same input always gives the same bytes, so you can keep the results in Git.
- One small program that runs offline and needs no account.

## Install

Download the file for your computer from the [latest release](https://github.com/FireS0ldier/storeposter/releases/latest), or use the terminal:

```sh
name=storeposter-macos-arm64   # or storeposter-linux-x86_64, storeposter-linux-arm64
curl -fLO "https://github.com/FireS0ldier/storeposter/releases/latest/download/$name.tar.gz"
tar -xzf "$name.tar.gz"
sudo install -d /usr/local/bin && sudo install "$name/storeposter" /usr/local/bin/
```

The Mac version needs macOS 15 or newer on Apple silicon. It isn't notarized, so macOS blocks it if you download it with a browser; the `curl` way above works. `SHA256SUMS.txt` in the release holds the checksums.

The Linux versions need glibc 2.34 or newer (Ubuntu 22.04, Debian 12, Fedora 35), and a TrueType font: DejaVu Sans or Liberation Sans is used when it is installed (`fonts-dejavu-core` on Debian and Ubuntu).

## Use

```sh
storeposter init      # asks a few questions and writes storeposter.json
storeposter check     # looks for mistakes in config, pictures and texts
storeposter render    # writes out/LOCALE/DEVICE/NAME.png
```

`init` tells you where to put your raw screenshots. If they are already in `raw/en`, it finds them there. To take one from the running simulator:

```sh
xcrun simctl io booted screenshot raw/en/home.png
```

To see it work first, clone this repository and run `storeposter render example/storeposter.json`.

## Config

```json
{
  "devices": ["iphone-6.9", "ipad-13"],
  "locales": ["en", "de"],
  "background": ["#6d5dfc", "#241a63"],
  "shots": [
    {
      "name": "01-home",
      "image": "raw/{locale}/{device}/home.png",
      "title": { "en": "Everything at a glance", "de": "Alles auf einen Blick" }
    }
  ]
}
```

Paths are relative to the config file. In picture paths, `{locale}` and `{device}` are filled in.

| Key | Meaning |
|---|---|
| `devices` | Sizes to draw, see below |
| `locales` | Languages to draw; each one becomes a folder |
| `output` | Target folder, `out` by default |
| `font`, `font_index` | A TrueType file, and which font to use if the file holds several. The default is Avenir Next on macOS |
| `locale_fonts` | Another font for single languages: `{ "ja": { "file": "fonts/ja.ttf", "index": 0 } }` |
| `shots` | The pictures to make |

Each shot has:

| Key | Meaning |
|---|---|
| `name` | File name without `.png` |
| `image` | The raw screenshot |
| `images` | One to three raw screenshots instead of `image`, each in its own device. The first one stands in front |
| `title`, `subtitle` | Text for each locale; the subtitle is optional. `\n` starts a new line |

These set the look, for all shots or inside one shot:

| Key | Meaning |
|---|---|
| `background` | One color, or two for a gradient from top to bottom |
| `background_image` | A picture that fills the background; its edges are cropped if the shape differs |
| `background_dim` | Darkens that picture so the text stays readable, from `0` (default) to `1` |
| `text_color` | White by default |
| `text_size` | `small`, `medium` (default) or `large` |
| `text_position` | `top` or `bottom`; on landscape pictures also `left` or `right`. The default is `top`, and `left` on landscape pictures |
| `device_color` | Color of the drawn frame, `#111114` by default |

A `background` inside a shot replaces a `background_image` set for all shots.

![Two landscape screenshots: text beside one phone on a picture, and three phones beside text](docs/landscape.png)

[example/more.json](example/more.json) makes these two.

## Devices

| Device | Pixels | |
|---|---|---|
| `iphone-6.9` | 1320 x 2868 | |
| `iphone-6.5` | 1284 x 2778 | |
| `iphone-6.3` | 1206 x 2622 | |
| `iphone-6.1` | 1170 x 2532 | |
| `iphone-5.5` | 1242 x 2208 | |
| `iphone-duo-outer` | 1398 x 2034 | |
| `iphone-duo-inner` | 2007 x 2853 | |
| `ipad-13` | 2064 x 2752 | Required if the app runs on iPad |
| `ipad-11` | 1668 x 2420 | |
| `mac` | 2880 x 1800 | Landscape only |
| `play-phone` | 1080 x 1920 | Google Play |
| `play-tablet` | 1440 x 2560 | Google Play |

Add `-landscape` to turn a size on its side, for example `iphone-6.9-landscape`. Raw screenshots may be portrait or landscape in both.

For an iPhone app, `iphone-6.9` is enough: App Store Connect scales it down for the smaller iPhones. The sizes follow [Apple's screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/) and [Google's requirements](https://support.google.com/googleplay/android-developer/answer/9866151) as of December 2026.

## Limits

- Fonts need TrueType outlines. Fonts with CFF outlines, which most `.otf` files have, are refused.
- No emoji. No scripts that need shaping or run from right to left, such as Arabic, Hebrew, Hindi or Thai. StorePoster refuses such text instead of drawing it wrongly.
- Chinese and Japanese lines can break between any two characters, even inside a word. Use `\n` to choose the break yourself.
- The device is a plain drawn frame, not a picture of a real product.

## Development

StorePoster is written in [Blood](https://github.com/anomalyco/blood). Blood is in pre-alpha, so this project pins the compiler version it was tested with, 0.0.26.

```sh
blood check && blood lint && blood test
mkdir -p dist && blood build storeposter.main -o dist/storeposter && tools/e2e.sh dist/storeposter
```

Bug reports are welcome. Please add the config and, if you can, the raw screenshot.

To release, update `version` in `package.blood`, `VERSION` in `main.blood` and `CHANGELOG.md`, then push a tag such as `v0.1.0`. GitHub builds all platforms and prepares a draft release.

## License

[MIT](LICENSE)
