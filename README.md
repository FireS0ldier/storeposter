# StorePoster

App Store screenshots from the command line. You give it raw simulator screenshots and one JSON file. It draws the background, the headline and a device around each one, in every size and language you list.

![Three finished screenshots: two for iPhone and one for iPad](docs/example.png)

- One config for all devices, languages and shots.
- Long headlines wrap evenly and shrink until they fit, so a German title doesn't break an English layout.
- Mistakes stop the run with a message: a missing translation, a character the font doesn't have, a misspelled key.
- Pictures are opaque RGB files, because App Store Connect refuses transparency.
- The same input always gives the same bytes, so you can keep the results in Git.
- It runs offline and needs no account.

StorePoster is written in [Blood](https://github.com/anomalyco/blood). Blood is in pre-alpha, so this project pins the compiler version it was tested with.

## Install

There are no ready-made downloads yet. You need macOS 15 or newer on Apple silicon, the Xcode Command Line Tools and Blood 0.0.26.

```sh
git clone https://github.com/FireS0ldier/storeposter && cd storeposter
mkdir -p dist && blood build storeposter.main -o dist/storeposter
```

Linux should work too, but nobody has tested it yet.

## Use

```sh
dist/storeposter init      # writes an example storeposter.json
dist/storeposter check     # finds mistakes without drawing anything
dist/storeposter render    # writes out/LOCALE/DEVICE/NAME.png
```

To try it with the pictures in this repository:

```sh
dist/storeposter render example/storeposter.json
```

To take a raw screenshot of the running simulator:

```sh
xcrun simctl io booted screenshot raw/en/home.png
```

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

Paths are relative to the config file.

| Key | Meaning |
|---|---|
| `devices` | Sizes to draw, see below |
| `locales` | Languages to draw; each one becomes a folder |
| `output` | Target folder, `out` by default |
| `font`, `font_index` | A TrueType file, and which font to use if the file holds several. The default is Avenir Next on macOS |
| `background` | One color, or two for a gradient from top to bottom |
| `text_color` | Color of title and subtitle, white by default |
| `shots[].name` | File name without `.png` |
| `shots[].image` | Raw screenshot; `{locale}` and `{device}` are filled in |
| `shots[].title`, `shots[].subtitle` | Text for each locale; the subtitle is optional |
| `shots[].text_position` | `top` (default) or `bottom` |
| `shots[].background`, `shots[].text_color` | Override the general colors for one shot |

| Device | Pixels |
|---|---|
| `iphone-6.9` | 1320 x 2868 |
| `iphone-6.5` | 1284 x 2778 |
| `ipad-13` | 2064 x 2752 |

## Limits

- Portrait only.
- Fonts need TrueType outlines. Fonts with CFF outlines, which most `.otf` files have, are refused.
- No emoji, and no scripts that need shaping or run from right to left, such as Arabic, Hebrew or Hindi. Hebrew and Arabic text is currently drawn in the wrong order instead of being refused.
- The device is a plain drawn frame, not a picture of a real product.

## Development

```sh
blood check && blood lint && blood test
mkdir -p dist && blood build storeposter.main -o dist/storeposter && tools/e2e.sh dist/storeposter
```

## License

[MIT](LICENSE)
