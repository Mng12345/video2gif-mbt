///|
/// Dithering algorithm used by FFmpeg when mapping frames to the GIF palette.
pub(all) enum GifDither {
  NoDither
  Bayer
  FloydSteinberg
  Sierra2_4a
}

///|
/// Options controlling FFmpeg video-to-GIF conversion.
pub struct VideoToGifOptions {
  ffmpeg_path : String
  frame_rate : Int32
  width : Int32?
  palette_colors : Int32
  dither : GifDither
  start_time_seconds : Double?
  duration_seconds : Double?
  loop_gif : Bool
}

///|
/// Creates options with the default conversion settings.
pub fn VideoToGifOptions::new() -> VideoToGifOptions {
  {
    ffmpeg_path: "ffmpeg",
    frame_rate: 12,
    width: None,
    palette_colors: 256,
    dither: Sierra2_4a,
    start_time_seconds: None,
    duration_seconds: None,
    loop_gif: true,
  }
}

///|
pub fn VideoToGifOptions::with_ffmpeg_path(
  self : VideoToGifOptions,
  ffmpeg_path : String,
) -> VideoToGifOptions {
  {
    ffmpeg_path,
    frame_rate: self.frame_rate,
    width: self.width,
    palette_colors: self.palette_colors,
    dither: self.dither,
    start_time_seconds: self.start_time_seconds,
    duration_seconds: self.duration_seconds,
    loop_gif: self.loop_gif,
  }
}

///|
pub fn VideoToGifOptions::with_frame_rate(
  self : VideoToGifOptions,
  frame_rate : Int32,
) -> VideoToGifOptions {
  {
    ffmpeg_path: self.ffmpeg_path,
    frame_rate,
    width: self.width,
    palette_colors: self.palette_colors,
    dither: self.dither,
    start_time_seconds: self.start_time_seconds,
    duration_seconds: self.duration_seconds,
    loop_gif: self.loop_gif,
  }
}

///|
pub fn VideoToGifOptions::with_width(
  self : VideoToGifOptions,
  width : Int32,
) -> VideoToGifOptions {
  {
    ffmpeg_path: self.ffmpeg_path,
    frame_rate: self.frame_rate,
    width: Some(width),
    palette_colors: self.palette_colors,
    dither: self.dither,
    start_time_seconds: self.start_time_seconds,
    duration_seconds: self.duration_seconds,
    loop_gif: self.loop_gif,
  }
}

///|
pub fn VideoToGifOptions::with_palette_colors(
  self : VideoToGifOptions,
  palette_colors : Int32,
) -> VideoToGifOptions {
  {
    ffmpeg_path: self.ffmpeg_path,
    frame_rate: self.frame_rate,
    width: self.width,
    palette_colors,
    dither: self.dither,
    start_time_seconds: self.start_time_seconds,
    duration_seconds: self.duration_seconds,
    loop_gif: self.loop_gif,
  }
}

///|
pub fn VideoToGifOptions::with_dither(
  self : VideoToGifOptions,
  dither : GifDither,
) -> VideoToGifOptions {
  {
    ffmpeg_path: self.ffmpeg_path,
    frame_rate: self.frame_rate,
    width: self.width,
    palette_colors: self.palette_colors,
    dither,
    start_time_seconds: self.start_time_seconds,
    duration_seconds: self.duration_seconds,
    loop_gif: self.loop_gif,
  }
}

///|
pub fn VideoToGifOptions::with_start_time_seconds(
  self : VideoToGifOptions,
  start_time_seconds : Double,
) -> VideoToGifOptions {
  {
    ffmpeg_path: self.ffmpeg_path,
    frame_rate: self.frame_rate,
    width: self.width,
    palette_colors: self.palette_colors,
    dither: self.dither,
    start_time_seconds: Some(start_time_seconds),
    duration_seconds: self.duration_seconds,
    loop_gif: self.loop_gif,
  }
}

///|
pub fn VideoToGifOptions::with_duration_seconds(
  self : VideoToGifOptions,
  duration_seconds : Double,
) -> VideoToGifOptions {
  {
    ffmpeg_path: self.ffmpeg_path,
    frame_rate: self.frame_rate,
    width: self.width,
    palette_colors: self.palette_colors,
    dither: self.dither,
    start_time_seconds: self.start_time_seconds,
    duration_seconds: Some(duration_seconds),
    loop_gif: self.loop_gif,
  }
}

///|
pub fn VideoToGifOptions::with_loop(
  self : VideoToGifOptions,
  loop_gif : Bool,
) -> VideoToGifOptions {
  {
    ffmpeg_path: self.ffmpeg_path,
    frame_rate: self.frame_rate,
    width: self.width,
    palette_colors: self.palette_colors,
    dither: self.dither,
    start_time_seconds: self.start_time_seconds,
    duration_seconds: self.duration_seconds,
    loop_gif,
  }
}

///|
/// Result of a completed video-to-GIF conversion.
pub struct VideoToGifResult {
  input_path : String
  output_path : String
  file_size_bytes : Int64
}

///|
/// Exception-like error raised when conversion cannot be completed.
pub suberror VideoToGifError {
  InvalidArgument(String)
  MissingInput(String)
  InvalidOption(String)
  FfmpegStartFailed(String)
  FfmpegFailed(Int32, String)
  OutputMissing(String)
}

///|
/// Stateful convenience wrapper around the conversion functions.
pub struct VideoToGifConverter {
  options : VideoToGifOptions
}

///|
pub fn VideoToGifConverter::new() -> VideoToGifConverter {
  { options: VideoToGifOptions::new(), }
}

///|
pub fn VideoToGifConverter::with_options(
  options : VideoToGifOptions,
) -> VideoToGifConverter {
  { options, }
}

///|
pub async fn VideoToGifConverter::convert_async(
  self : VideoToGifConverter,
  input_path : String,
  output_path : String,
  options? : VideoToGifOptions,
) -> VideoToGifResult {
  let chosen = match options {
    Some(value) => value
    None => self.options
  }
  convert_with_options_async(input_path, output_path, chosen)
}

///|
/// Converts a video to GIF using the default options.
pub async fn convert_async(
  input_path : String,
  output_path : String,
  options? : VideoToGifOptions,
) -> VideoToGifResult {
  let chosen = match options {
    Some(value) => value
    None => VideoToGifOptions::new()
  }
  convert_with_options_async(input_path, output_path, chosen)
}

///|
/// Converts a video to GIF using the supplied options.
pub async fn convert_with_options_async(
  input_path : String,
  output_path : String,
  options : VideoToGifOptions,
) -> VideoToGifResult {
  validate_input_path(input_path)
  validate_output_path(output_path)
  validate_same_path(input_path, output_path)
  validate_options(options)

  if !@fs.exists(input_path) {
    raise MissingInput(input_path)
  }

  ensure_output_directory(output_path)

  let args = build_arguments(input_path, output_path, options)
  let ffmpeg_path = if options.ffmpeg_path.trim().is_empty() {
    "ffmpeg"
  } else {
    options.ffmpeg_path
  }

  let process_result = try
    @process.run(
      ffmpeg_path,
      args,
      stdout=@process.Discard,
      stderr=@process.Collect,
      no_console_window=true,
    )
  catch {
    err =>
      raise FfmpegStartFailed(
        "Unable to start FFmpeg ('\{ffmpeg_path}'): \{err}",
      )
  } noraise {
    result => result
  }

  let standard_error = try process_result.stderr_text() catch {
    _ => ""
  } noraise {
    text => text
  }

  if process_result.exit_code != 0 {
    let detail = truncate(standard_error, 4000)
    let suffix = if detail.is_empty() {
      ""
    } else {
      "\nFFmpeg output:\n\{detail}"
    }
    raise FfmpegFailed(
      process_result.exit_code,
      "FFmpeg exited with code \{process_result.exit_code}.\{suffix}",
    )
  }

  if !@fs.exists(output_path) {
    raise OutputMissing(output_path)
  }

  let size = @fs.file_size(output_path)
  { input_path, output_path, file_size_bytes: size, }
}

///|
fn validate_input_path(input_path : String) -> Unit raise {
  if input_path.trim().is_empty() {
    raise InvalidArgument("Input path is required.")
  }
}

///|
fn validate_output_path(output_path : String) -> Unit raise {
  if output_path.trim().is_empty() {
    raise InvalidArgument("Output path is required.")
  }
}

///|
fn validate_same_path(input_path : String, output_path : String) -> Unit raise {
  let normalized_input = @path.Path(input_path).normalize().to_string()
  let normalized_output = @path.Path(output_path).normalize().to_string()
  if normalized_input == normalized_output {
    raise InvalidArgument("Input and output paths must be different.")
  }
}

///|
fn validate_options(options : VideoToGifOptions) -> Unit raise {
  if options.frame_rate < 1 || options.frame_rate > 60 {
    raise InvalidOption("FrameRate must be between 1 and 60.")
  }
  match options.width {
    Some(width) if width < 1 =>
      raise InvalidOption("Width must be positive when specified.")
    _ => ()
  }
  if options.palette_colors < 2 || options.palette_colors > 256 {
    raise InvalidOption("PaletteColors must be between 2 and 256.")
  }
  match options.start_time_seconds {
    Some(start) if !start.is_finite() || start < 0.0 =>
      raise InvalidOption(
        "StartTimeSeconds must be a non-negative finite number.",
      )
    _ => ()
  }
  match options.duration_seconds {
    Some(duration) if !duration.is_finite() || duration <= 0.0 =>
      raise InvalidOption("DurationSeconds must be a positive finite number.")
    _ => ()
  }
}

///|
async fn ensure_output_directory(output_path : String) -> Unit {
  let output_dir = @path.Path(output_path).dirname().to_string()
  if output_dir != "" && output_dir != "." {
    @fs.mkdir(output_dir, recursive=true, allow_existing=true)
  }
}

///|
fn build_arguments(
  input_path : String,
  output_path : String,
  options : VideoToGifOptions,
) -> Array[String] {
  let args : Array[String] = []
  args.push("-hide_banner")
  args.push("-nostdin")
  args.push("-y")
  match options.start_time_seconds {
    Some(start) => {
      args.push("-ss")
      args.push(start.to_string())
    }
    None => ()
  }
  args.push("-i")
  args.push(input_path)
  match options.duration_seconds {
    Some(duration) => {
      args.push("-t")
      args.push(duration.to_string())
    }
    None => ()
  }
  args.push("-vf")
  args.push(build_filter_graph(options))
  args.push("-an")
  args.push("-loop")
  args.push(if options.loop_gif { "0" } else { "-1" })
  args.push(output_path)
  args
}

///|
fn build_filter_graph(options : VideoToGifOptions) -> String {
  let mut graph = "fps=\{options.frame_rate}"
  match options.width {
    Some(width) => graph = graph + ",scale=\{width}:-1:flags=lanczos"
    None => ()
  }
  graph +
  ",split[s0][s1];[s0]palettegen=max_colors=\{options.palette_colors}:stats_mode=diff[p];[s1][p]paletteuse=dither=\{dither_name(options.dither)}"
}

///|
fn dither_name(dither : GifDither) -> String {
  match dither {
    NoDither => "none"
    Bayer => "bayer"
    FloydSteinberg => "floyd_steinberg"
    Sierra2_4a => "sierra2_4a"
  }
}

///|
fn truncate(text : String, max_len : Int32) -> String {
  let trimmed = text.trim().to_owned()
  if trimmed.length() <= max_len {
    trimmed
  } else {
    trimmed[:max_len].to_owned() + "\n..."
  }
}
