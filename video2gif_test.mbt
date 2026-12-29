///|
async test "converts a video to a GIF using FFmpeg" {
  let directory = @fs.tmpdir(prefix="video2gif-test-")
  defer @fs.remove(directory, recursive=true, allow_missing=true)

  let input_path = "\{directory}/input.mp4"
  let output_path = "\{directory}/out/result.gif"

  let generated = @process.run(
    "ffmpeg",
    [
      "-hide_banner", "-loglevel", "error", "-y", "-f", "lavfi", "-i", "testsrc=duration=1.2:size=160x120:rate=15",
      "-pix_fmt", "yuv420p", "-c:v", "libx264", input_path,
    ],
    stdout=@process.Discard,
    stderr=@process.Collect,
  )
  assert_eq(
    generated.exit_code,
    0,
    msg="sample video generation should succeed",
  )

  let options = @video2gif.VideoToGifOptions::new()
    .with_frame_rate(10)
    .with_width(120)
    .with_palette_colors(64)
  let converter = @video2gif.VideoToGifConverter::new()
  let result = converter.convert_async(input_path, output_path, options~)
  assert_true(@fs.exists(result.output_path))
  assert_true(result.file_size_bytes > 0L)
  assert_eq(result.input_path, input_path)
  assert_eq(result.output_path, output_path)
  let bytes = @fs.read_binary(result.output_path)
  assert_true(bytes.length() >= 6)
  let header = bytes[:6]
  assert_true(header == b"GIF89a" || header == b"GIF87a")
}

///|
async test "rejects a missing input file" {
  let directory = @fs.tmpdir(prefix="video2gif-missing-")
  defer @fs.remove(directory, recursive=true, allow_missing=true)
  let mut missing = false
  ignore(
    @video2gif.convert_async("\{directory}/missing.mp4", "\{directory}/out.gif"),
  ) catch {
    @video2gif.MissingInput(_) => missing = true
    _ => ()
  }
  assert_true(missing)
}

///|
async test "rejects an invalid frame rate" {
  let directory = @fs.tmpdir(prefix="video2gif-invalid-")
  defer @fs.remove(directory, recursive=true, allow_missing=true)
  let input_path = "\{directory}/dummy.mp4"
  @fs.write_text(input_path, "not a real video")
  let mut invalid = false
  ignore(
    @video2gif.convert_with_options_async(
      input_path,
      "\{directory}/out.gif",
      @video2gif.VideoToGifOptions::new().with_frame_rate(0),
    ),
  ) catch {
    @video2gif.InvalidOption(_) => invalid = true
    _ => ()
  }
  assert_true(invalid)
}
