# qLOOKS: user guide

Version 1.7.0, macOS 15 or later, Apple Silicon. DESKTOP MAC TOOLKIT.

qLOOKS adds Quick Look previews (space bar) and Finder thumbnails to macOS for files the system does not show, or shows poorly: videos with transparency, older codecs, 3D models, archives, fonts and more. The interface is available in French, English, Spanish and Italian.

## Install

1. Download `qLOOKS-<version>.zip` from the [Releases](https://github.com/starbudweiser/qLOOKS/releases) page.
2. Unzip, move qLOOKS to Applications and open it once.
3. On the Settings page, check that preview and thumbnails read "Enabled". If not, click "Enable".
4. For videos, also enable the qLOOKS media extensions in System Settings > General > Login Items & Extensions > Media Extensions.

## Settings

![Settings page](img/settings-en.png)

- Background behind the video: checkerboard, dark or light.
- "Loop" and "Start playing when the preview opens".
- Status of both extensions, with an "Enable" button if one is off.
- "Open extension settings" takes you to the macOS settings.
- "Rebuild thumbnails" clears the cache so the Finder makes them again.

## Using Quick Look

Select a file in the Finder and press the space bar. Thumbnails appear on their own.

![Thumbnails computed by qLOOKS from made-up files](img/thumbs-en.png)

| File | Preview |
| --- | --- |
| 3D model | slow spin, then drag to rotate, mouse wheel to zoom, format, triangles and size at the bottom |
| Archive or folder | folder tree with sizes; DMG (HFS+ and APFS volumes) read without mounting |
| TrueType or OpenType font | name, alphabet, digits, pangram, text sizes, without installing the font |
| ePUB | cover, details, summary, table of contents, beginning of the text |
| Markdown, source code | formatted text, syntax highlighting |
| App or bundle | version, signature, notarization, architectures, entitlements |
| GPX | Apple map of the track, distance, duration, climb, elevation profile |
| DDS | dimensions, compression, mipmaps |

![Preview of a made-up archive](img/tree-en.png)

## Videos

The Try it page plays a video that you drop onto the area or pick with "Choose a file…".

![Try it page with a video with alpha](img/trial-en.png)

The player bar holds play, the slider, the time, codec, size, frame rate, the background choice and looping. Click the picture to pause.

| Video | Behavior |
| --- | --- |
| PNG or Animation MOV | the qLOOKS decoder lets macOS read them; the space bar opens the system player |
| MOV with alpha | thumbnail on a checkerboard; checkerboard player on the Try it page |
| MKV | H.264, HEVC, VP9, AV1; thumbnails for H.264 and HEVC |
| WebM, AVI, WMV/ASF, FLV, OGV, RealMedia, MXF, DivX | picture only, no sound (reduced FFmpeg) |

## Formats

The Formats page lists the 41 formats of version 1.7.0, with "Preview" and "Thumbnail" tags. The version buttons show the list as it stood at each version, and search accepts a name or an extension.

![Formats page](img/formats-en.png)

## 3D models: special cases

macOS puts its own 3D preview ahead of qLOOKS for `.glb` files (and sometimes `.blend`). To get the qLOOKS one, run this in Terminal:

```
pluginkit -e ignore -i com.apple.SceneKitQLPreviewExtension
```

This also turns off Apple's preview for other 3D formats. To restore it, replace `-e ignore` with `-e default`.

- `.glb`: no thumbnail.
- `.blend`: shapes, base colors and mirror modifier, with no textures or other modifiers.
- Cinema 4D: 3D model if Cinema 4D is installed, otherwise the file's preview image.
- 3ds Max: the preview image stored in the file.
- GBX (TrackMania): the DDS textures must sit next to the file.

## Updates

![Updates page](img/updates-en.png)

qLOOKS looks for a new version on GitHub once a day and installs it, unless you clear "Install updates automatically". The new version must carry the same developer signature.

## Troubleshooting

| Symptom | What to do |
| --- | --- |
| Generic icon in the Finder | enable thumbnails, then "Rebuild thumbnails" |
| The space bar shows nothing new | check that the preview extension is enabled |
| A PNG `.mov` or an MKV will not play | enable the media extensions in System Settings |
| Extension reads "Not registered" | quit qLOOKS, put it in Applications, reopen it, click "Enable" |

## Privacy and license

qLOOKS does not modify any file. It contacts GitHub for updates; a GPX map comes from Apple Maps, and a Markdown file may load its online images.

MIT License, © 2026 Starbudweiser, provided as is, without warranty. Not affiliated with Apple or Video Copilot. A reduced FFmpeg (LGPL v2.1 or later) and zstd (BSD) are included. Optional support: [GitHub Sponsors](https://github.com/sponsors/starbudweiser).
