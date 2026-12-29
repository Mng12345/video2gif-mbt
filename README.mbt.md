# Video2Gif

A small MoonBit library that converts video files to optimized animated GIFs using FFmpeg.

The package invokes the local `ffmpeg` executable and generates a palette for the video before encoding the GIF, which produces much better results than FFmpeg's default GIF output.

## Requirements

- MoonBit toolchain with the native target
- FFmpeg available on `PATH`, or set the FFmpeg path in `VideoToGifOptions`
- FFmpeg built with the `palettegen` and `paletteuse` filters (standard in official builds)

The package does **not** bundle the FFmpeg binary. Users install FFmpeg separately.

## Don't want to install FFmpeg?

If you do not want to install FFmpeg, you can use GIF Master's browser-based Video to GIF tool directly. No installation is required to start converting:

[GIF Master — Video to GIF](https://gif-master.com/en/tools/video-to-gif)

## Install

```bash
moon add Mng12345/video2gif
```

## Usage

```moonbit nocheck
///|
async fn main {
  let converter = @video2gif.VideoToGifConverter::new()
  let options = @video2gif.VideoToGifOptions::new()
    .with_frame_rate(10)
    .with_width(480)
    .with_palette_colors(256)
  let result = converter.convert_async("input.mp4", "output.gif", options~)
  println(result.output_path)
  println(result.file_size_bytes)
}
```

Or call the module-level helpers directly:

```moonbit nocheck
///|
let result = @video2gif.convert_async("input.mp4", "output.gif")
```

## Options

`VideoToGifOptions::new()` provides these defaults:

| Option | Method | Default | Description |
| --- | --- | --- | --- |
| FFmpeg path | `with_ffmpeg_path(String)` | `"ffmpeg"` | FFmpeg executable path or command name |
| Frame rate | `with_frame_rate(Int)` | `12` | Output frame rate (1-60) |
| Width | `with_width(Int)` | unset | Optional output width in pixels; height is calculated proportionally |
| Palette colors | `with_palette_colors(Int)` | `256` | Maximum palette colors (2-256) |
| Dither | `with_dither(GifDither)` | `Sierra2_4a` | `NoDither`, `Bayer`, `FloydSteinberg`, or `Sierra2_4a` |
| Start time | `with_start_time_seconds(Double)` | unset | Optional start time in seconds |
| Duration | `with_duration_seconds(Double)` | unset | Optional converted duration in seconds |
| Loop | `with_loop(Bool)` | `true` | `true` produces an infinitely looping GIF |

## Behavior

- Validates input and output paths and option ranges before starting FFmpeg.
- Creates the output directory when it does not exist.
- Uses `palettegen` and `paletteuse` in one FFmpeg filter graph.
- Raises `VideoToGifError` for invalid input, invalid options, or FFmpeg failures.
- Runs as a MoonBit async function, so cancellation of the surrounding task cancels the FFmpeg process.

## Build and test

```bash
moon build
moon test
```

The tests need `ffmpeg` on `PATH` or set the `FFMPEG_PATH` environment variable.
