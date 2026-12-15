# qLOOKS

Quick Look previews and thumbnails for the formats macOS does not handle, in one app: a central app manages the supported formats (first: `.mov` with alpha — ProRes 4444, PNG, Animation — then MKV).

## About

qLOOKS is a macOS app that hosts two Quick Look extensions (preview and thumbnails). PNG and Animation codecs, which macOS no longer decodes, are read by a built-in decoder; the checkerboard, dark or light background and looped playback are available in the preview bar.
qLOOKS is made by Starbudweiser & Claude Code (Anthropic). Part of the **DESKTOP MAC TOOLKIT**. MIT License, © 2026 Starbudweiser. Provided as is, without warranty. Not affiliated with Apple or Video Copilot.
"About qLOOKS" is in the app menu.

![The qLOOKS window showing the list of supported formats (video, vector images, 3D models, archives) by version.](docs/screenshot.png)

## Requirements and installation

- macOS 15 or later, Apple Silicon.
- Download `qLOOKS-<version>.zip` from the [Releases](https://github.com/starbudweiser/qLOOKS/releases) page, unzip, and move qLOOKS to Applications. The app is signed and notarized, and updates itself from GitHub releases (daily check, can be turned off in Settings).
- Languages: French, English, Spanish, Italian.

## How it works

- A MediaExtension video decoder (`Decoder.appex`, needs a provisioning profile in `Resources/Decoder.provisionprofile`, not versioned) lets macOS play PNG and Animation `.mov` files, so Quick Look's own player works with the space bar.
- A Quick Look thumbnail extension draws the most filled frame on a checkerboard.
- A Quick Look preview extension (checkerboard player) exists, but macOS keeps its built-in movie player for `.mov`.
- `.glb` 3D models: preview with textures and lighting, mouse wheel to zoom. macOS hands these files to its own 3D preview first; to use the qLOOKS one, run `pluginkit -e ignore -i com.apple.SceneKitQLPreviewExtension` (undo with `-e default`). This also turns off Apple's preview for other 3D formats. No `.glb` thumbnail.
- `.blend` files: rotating 3D model read straight from the file (shapes, base colors, mirror modifier; no textures or other modifiers).
- `.dds` textures: preview with dimensions, compression and mipmaps.
- Enable the decoder in System Settings > General > Login Items & Extensions > Media Extensions.

## Build

```
./build_app.sh      # builds in ~/Library/Caches/qLOOKS-build, signs, installs in ~/Applications/Applications Personnelles, registers the extensions
```

## Third-party software

qLOOKS statically links a reduced build of [FFmpeg](https://ffmpeg.org) 8.0 (LGPL v2.1+, no GPL or non-free components) to decode video formats macOS cannot read. See [ffmpeg/README.md](ffmpeg/README.md) for the exact configuration and source.

It also statically links the decompression part of [zstd](https://github.com/facebook/zstd) 1.5.7 (BSD license, © Meta Platforms, Inc.), built by `zstd/build_zstd.sh`; the license ships inside the app.

## Support / Soutenir

This app is free. If it is useful to you, you can support the project (optional, no reward expected): [GitHub Sponsors](https://github.com/sponsors/starbudweiser).

Cette appli est gratuite. Si elle vous est utile, vous pouvez soutenir le projet (facultatif, sans contrepartie) : [GitHub Sponsors](https://github.com/sponsors/starbudweiser).
