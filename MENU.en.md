**English** | [Русский](MENU.md)

# What is in the menu

Items appear only where they make sense: the FFmpeg menu only on video, audio and images,
"Power" only on the desktop and the taskbar, and so on. Almost every item has a tooltip:
hover over it for a second.

How to make the menu yours: [README.en.md](README.en.md#make-it-yours).

[FFmpeg commands](#ffmpeg) · [Other commands](#other-context-menu-items)

---

## Files and folders

### FFmpeg
*(needs FFmpeg; on video, audio and images; works on several selected files at once)*

#### All FFmpeg menu items

**79 core FFmpeg operations · 301 command variants · 373 menu entries**

Each operation corresponds to one preset command. Variants count different parameter choices, including effect profiles, formats and quality settings. For example, changing speed is one operation with five options. Identical audio and video commands count once. The 373 menu entries also include repeated commands in different sections, settings, file info, playback and the FFmpeg version.

Expand a section to see the path from **FFmpeg** on the left and the commands in menu order on the right. Repeated entries show where to find the same effect for both preview and export. Notes in parentheses apply to a branch or an individual command.

The menu is called **Photo effects** for one image, **Video effects** for one video and **Effects** for multiple files. **RGBI dithering with flicker** uses rapid flashes. Avoid these profiles if you are sensitive to flashing images.

<details>
<summary><b>Processing mode and settings</b> (7)</summary>

| Menu path | Commands and options |
|---|---|
| Main FFmpeg menu | Mode: copy / Mode: replace |
| Settings | Save copies to the “FFmpeg” subfolder<br>Encode video on the graphics card *(supported GPU)*<br>Always wait for Enter at the end<br>Beep when done<br>Show the result in Explorer<br>Check graphics card |

</details>

<details>
<summary><b>Video · MP4, AV1, HDR to SDR, compression and size limits</b> (42)</summary>

**FFmpeg → AV1** offers MP4, MKV and WebM with three quality profiles. Check player compatibility with a ten-second MP4 sample.

**FFmpeg → HDR → SDR** adapts PQ and HLG video for SDR displays. Preview one of three profiles in PNG and save a separate BT.709 MP4.

| Menu path | Commands and options |
|---|---|
| To MP4 without quality loss | Automatic (for Telegram)<br>H.264 on the CPU<br>H.264 on the graphics card *(supported GPU)*<br>H.265 on the CPU<br>H.265 on the graphics card *(supported GPU)* |
| AV1 → MP4 sample · 10 seconds *(one file)* | Balanced quality and size<br>High quality<br>Compact file |
| AV1 → MP4 · AAC | Balanced quality and size<br>High quality<br>Compact file |
| AV1 → MKV · original audio | Balanced quality and size<br>High quality<br>Compact file |
| AV1 → WebM · Opus | Balanced quality and size<br>High quality<br>Compact file |
| HDR → SDR → Preview *(one file)* | Balanced · Mobius<br>Cinema · Hable<br>Bright · Reinhard |
| HDR → SDR | Balanced · Mobius<br>Cinema · Hable<br>Bright · Reinhard |
| Compress | H.264 (plays everywhere)<br>H.265 (even smaller, slower)<br>On the graphics card (H.265, fast) *(supported GPU)* |
| Fit into a size limit → Discord — 20 MB | Auto - balanced<br>Smooth - 60 fps<br>Sharp - 30 fps<br>Auto, H.265 - better quality |
| Fit into a size limit → Discord — 10 MB (old limit) | Auto - balanced<br>Smooth - 60 fps<br>Sharp - 30 fps<br>Auto, H.265 - better quality |
| Fit into a size limit → Catbox — 200 MB | Auto - balanced<br>Smooth - 60 fps<br>Sharp - 30 fps<br>Auto, H.265 - better quality |
| Fit into a size limit → Custom size… | Auto - balanced<br>Smooth - 60 fps<br>Sharp - 30 fps<br>Auto, H.265 - better quality |

</details>

<details>
<summary><b>Video · size, trimming, speed, rotation and enhancement</b> (26)</summary>

| Menu path | Commands and options |
|---|---|
| Downscale | To 1080p<br>To 720p<br>To 480p |
| Trim | Fast, without re-encoding…<br>Exact, with re-encoding… |
| Speed | 0.5×<br>0.75×<br>1.25×<br>1.5×<br>2× |
| Frame rate | 30 fps<br>60 fps |
| Rotate → Instantly, without re-encoding *(.mp4, .mov, .m4v)* | 90° clockwise<br>90° counterclockwise<br>180° |
| Rotate | 90° clockwise<br>90° counterclockwise<br>180°<br>Flip horizontally<br>Flip vertically |
| Enhance | Stabilize (remove shake)<br>Denoise<br>Sharpen<br>Remove black bars<br>Deinterlace (remove combing)<br>Smooth 60 fps (frame interpolation) |

</details>

<details>
<summary><b>Video · containers, panoramic video, montage, scenes and subtitles</b> (11)</summary>

**FFmpeg → Smart montage…** combines multiple videos. Arrange clips, choose transitions and review each cut before exporting.

**FFmpeg → Split by scene…** detects hard cuts in a single video. Review the frames before and after each cut, remove unwanted boundaries and save clips to a new folder.

**FFmpeg → Panoramic video…** lets you drag to frame a view and export a flat MP4 or PNG from 360° or 180° footage.

| Menu path | Commands and options |
|---|---|
| Remux without re-encoding | To MP4<br>To MKV |
| Main FFmpeg menu | Panoramic video… *(one file)*<br>Smart montage… *(multiple files)*<br>Join the selected into one file *(multiple files)*<br>Split by scene… *(one file)*<br>Split into parts…<br>Strip metadata (GPS, camera, dates) |
| Subtitles | Extract all to separate files<br>Add the file next to the video<br>Burn into the picture |

</details>

<details>
<summary><b>Video · audio extraction, tracks, volume and effects</b> (51)</summary>

| Menu path | Commands and options |
|---|---|
| Audio → Extract | MP3 (320 kbps)<br>M4A (AAC 256 kbps)<br>AAC (256 kbps)<br>OPUS (160 kbps)<br>OGG (Vorbis)<br>FLAC (lossless)<br>WAV<br>AIFF<br>As is, without re-encoding (MKA) |
| Audio | Remove audio<br>Pick audio tracks… |
| Audio → Effects → Audio preview… *(one file)* → Voice and speech | Podcast<br>Speech clarity<br>De-esser<br>Night mode |
| Audio → Effects → Audio preview… *(one file)* → Tone | Deep bass<br>Warm tone<br>Air<br>Punch |
| Audio → Effects → Audio preview… *(one file)* → Stereo and space | Wide stereo<br>Mono to stereo<br>Headphone crossfeed<br>8D panning |
| Audio → Effects → Audio preview… *(one file)* → Sound design | Telephone<br>Vintage radio<br>Robot<br>8-bit sound |
| Audio → Effects → Voice and speech | Podcast<br>Speech clarity<br>De-esser<br>Night mode |
| Audio → Effects → Tone | Deep bass<br>Warm tone<br>Air<br>Punch |
| Audio → Effects → Stereo and space | Wide stereo<br>Mono to stereo<br>Headphone crossfeed<br>8D panning |
| Audio → Effects → Sound design | Telephone<br>Vintage radio<br>Robot<br>8-bit sound |
| Audio | Clean up voice noise |
| Audio → Louder | +3 dB<br>+6 dB<br>+10 dB |
| Audio → Quieter | -3 dB<br>-6 dB<br>-10 dB |
| Audio | Normalize loudness |

</details>

<details>
<summary><b>Make from video · GIFs, frames, vertical video and other formats</b> (12)</summary>

| Menu path | Commands and options |
|---|---|
| Make from video → GIF | Small (320 px, 10 fps, 64 colors)<br>Medium (400 px, 12 fps)<br>High quality (480 px, 15 fps) |
| Make from video | Telegram sticker (WEBM)<br>Square 1:1 (Instagram, avatars)<br>Boomerang (forward and back)<br>Vertical 9:16 (Shorts, TikTok, Reels)<br>Frame from the middle (JPG)<br>Thumbnail grid 4×4 (JPG)<br>Reverse<br>Frames every N seconds to a folder…<br>Teaser (6 clips of 2 s) |

</details>

<details>
<summary><b>Audio files · conversion, volume and silence</b> (16)</summary>

| Menu path | Commands and options |
|---|---|
| Convert | To MP3 (320 kbps) *(except .mp3)*<br>To MP3 (VBR, about 190 kbps)<br>To M4A (AAC 256 kbps) *(except .m4a)*<br>To OPUS (160 kbps) *(except .opus)*<br>To OGG (Vorbis) *(except .ogg)*<br>To FLAC (lossless) *(except .flac)*<br>To WAV *(except .wav)*<br>To AIFF *(except .aiff)* |
| Louder | +3 dB<br>+6 dB<br>+10 dB |
| Quieter | -3 dB<br>-6 dB<br>-10 dB |
| Main FFmpeg menu | Normalize loudness<br>Trim silence at start and end |

</details>

<details>
<summary><b>Audio files · previews and effects</b> (36)</summary>

**FFmpeg → Effects** for audio and **FFmpeg → Audio → Effects** for video include 16 profiles from speech processing to 8D panning. Preview up to 12 seconds as WAV for a single file.

| Menu path | Commands and options |
|---|---|
| Effects → Audio preview… *(one file)* → Voice and speech | Podcast<br>Speech clarity<br>De-esser<br>Night mode |
| Effects → Audio preview… *(one file)* → Tone | Deep bass<br>Warm tone<br>Air<br>Punch |
| Effects → Audio preview… *(one file)* → Stereo and space | Wide stereo<br>Mono to stereo<br>Headphone crossfeed<br>8D panning |
| Effects → Audio preview… *(one file)* → Sound design | Telephone<br>Vintage radio<br>Robot<br>8-bit sound |
| Effects → Voice and speech | Podcast<br>Speech clarity<br>De-esser<br>Night mode |
| Effects → Tone | Deep bass<br>Warm tone<br>Air<br>Punch |
| Effects → Stereo and space | Wide stereo<br>Mono to stereo<br>Headphone crossfeed<br>8D panning |
| Effects → Sound design | Telephone<br>Vintage radio<br>Robot<br>8-bit sound |
| Effects | Fade in and out<br>Make mono<br>Slowed + reverb<br>Nightcore |

</details>

<details>
<summary><b>Audio files · ringtone, editing, noise, video and spectrogram</b> (13)</summary>

| Menu path | Commands and options |
|---|---|
| Main FFmpeg menu | iPhone ringtone (M4R, 30 s)<br>Trim… |
| Speed | 0.5×<br>0.75×<br>1.25×<br>1.5×<br>2× |
| Main FFmpeg menu | Join the selected into one file *(multiple files)*<br>Split into parts…<br>Clean up voice noise<br>Make a video (cover or waveform)<br>Spectrogram (PNG)<br>Strip metadata |

</details>

<details>
<summary><b>Images · GIFs, formats, resizing, collages and slideshows</b> (30)</summary>

| Menu path | Commands and options |
|---|---|
| Main FFmpeg menu | GIF → MP4 (like Telegram) *(.gif)*<br>GIF → Telegram sticker (WEBM) *(.gif)* |
| Convert | To JPG *(except .jpg)*<br>To PNG *(except .png)*<br>To WebP (quality 90) *(except .webp)*<br>To AVIF *(except .avif)*<br>To an ICO icon (256×256)<br>Compress for websites (WebP, up to 2560 px) |
| Upscale | ×2<br>×3<br>×4<br>×5<br>×6<br>×7<br>×8<br>×9<br>×10 |
| Downscale | 2 times smaller<br>3 times smaller<br>4 times smaller |
| Rotate | 90° clockwise<br>90° counterclockwise<br>180°<br>Flip horizontally<br>Flip vertically |
| Main FFmpeg menu | Crop to a square<br>Black and white |
| Collage of the selected *(multiple files)* | In a row<br>In a column |
| Main FFmpeg menu | Slideshow from the selected (MP4) *(multiple files)* |

</details>

<details>
<summary><b>Photo and video effects · gallery and PNG previews</b> (55)</summary>

Select one file. Open the gallery to compare effects or choose a profile under Preview to save a PNG frame.

| Menu path | Commands and options |
|---|---|
| Photo effects / Video effects | Effect gallery *(one file)* |
| Photo effects / Video effects → Preview *(one file)* → Color CRTs | CGA CRT ×2<br>EGA Hi CRT<br>PAL TV<br>VGA Hi CRT<br>VGA CRT ×2<br>Soft focus<br>Aperture grille<br>Arcade cabinet<br>MS-DOS monitor |
| Photo effects / Video effects → Preview *(one file)* → Monochrome CRTs | Green IBM 5151<br>Worn P7 phosphor<br>Green Apple II<br>Black and white TRS-80 TV<br>Amber CGA<br>Paper white EGA<br>White phosphor |
| Photo effects / Video effects → Preview *(one file)* → Flat panels | Inverted CGA LCD<br>Electroluminescent EGA<br>Wide blue LCD<br>Plasma 640×400<br>Light LCD<br>White backlit LCD<br>Game Boy |
| Photo effects / Video effects → Preview *(one file)* → RGBI dithering | 4x1a<br>4x2a<br>4x1b<br>4x2b<br>8x2<br>16x2 |
| Photo effects / Video effects → Preview *(one file)* → RGBI dithering with flicker *(video only)* | t4x1<br>t4x2<br>t8x2<br>t16x2 |
| Photo effects / Video effects → Preview *(one file)* → Cameras and styles | VHS tape<br>Vintage film<br>90s camcorder<br>Pixelation<br>Digital glitch |
| Photo effects / Video effects → Preview *(one file)* → Cinema | Teal and orange<br>Golden hour<br>Film noir<br>Cold thriller<br>Bleach bypass<br>Faded summer<br>Neon city<br>Soft bloom |
| Photo effects / Video effects → Preview *(one file)* → Art | Pencil sketch<br>Watercolor<br>Comic book<br>Screen print<br>Cyanotype<br>Neon edges<br>Engraving<br>Duotone |

</details>

<details>
<summary><b>Photo and video effects · all profiles and export settings</b> (67)</summary>

| Menu path | Commands and options |
|---|---|
| Photo effects / Video effects / Effects → Color CRTs | CGA CRT ×2<br>EGA Hi CRT<br>PAL TV<br>VGA Hi CRT<br>VGA CRT ×2<br>Soft focus<br>Aperture grille<br>Arcade cabinet<br>MS-DOS monitor |
| Photo effects / Video effects / Effects → Monochrome CRTs | Green IBM 5151<br>Worn P7 phosphor<br>Green Apple II<br>Black and white TRS-80 TV<br>Amber CGA<br>Paper white EGA<br>White phosphor |
| Photo effects / Video effects / Effects → Flat panels | Inverted CGA LCD<br>Electroluminescent EGA<br>Wide blue LCD<br>Plasma 640×400<br>Light LCD<br>White backlit LCD<br>Game Boy |
| Photo effects / Video effects / Effects → RGBI dithering | 4x1a<br>4x2a<br>4x1b<br>4x2b<br>8x2<br>16x2 |
| Photo effects / Video effects / Effects → RGBI dithering with flicker *(video only)* | t4x1<br>t4x2<br>t8x2<br>t16x2 |
| Photo effects / Video effects / Effects → Cameras and styles | VHS tape<br>Vintage film<br>90s camcorder<br>Pixelation<br>Digital glitch |
| Photo effects / Video effects / Effects → Cinema | Teal and orange<br>Golden hour<br>Film noir<br>Cold thriller<br>Bleach bypass<br>Faded summer<br>Neon city<br>Soft bloom |
| Photo effects / Video effects / Effects → Art | Pencil sketch<br>Watercolor<br>Comic book<br>Screen print<br>Cyanotype<br>Neon edges<br>Engraving<br>Duotone |
| Photo effects / Video effects / Effects → Intensity | 100%<br>75%<br>50%<br>25% |
| Photo effects / Video effects / Effects → Screen curvature | Profile default<br>Flat<br>Strong |
| Photo effects / Video effects / Effects → Aspect ratio | Match source<br>4:3<br>16:9 |
| Photo effects / Video effects / Effects → Video quality *(video only)* | Standard<br>High<br>Fast |

</details>

<details>
<summary><b>Comparison, music, validation, file info, playback and version</b> (7)</summary>

**FFmpeg → Split comparison** — select two images, two videos or one of each. Drag the divider and save a PNG frame or an MP4 video.

| Menu path | Commands and options |
|---|---|
| Main FFmpeg menu | Split comparison *(two photos, two videos or one of each)* |
| Video + music *(one video and one audio file)* | Replace the audio with music<br>Add background music |
| Main FFmpeg menu | Check for errors *(video or audio)*<br>File info<br>Play in ffplay *(one video or audio file, requires ffplay)*<br>FFmpeg version *(Shift)* |

</details>

#### Using the commands

Console processing opens in a window with a progress bar, time left and the load on the CPU,
memory and graphics card. **Esc** or **Q** cancels: the unfinished file is deleted, the source is untouched.

- **Mode: copy / replace** (the first item, click to switch).
  *Copy* saves the result next to the source under a new name. *Replace* gives the result the source name
  and moves the source to the Recycle Bin (it is not deleted for good). New files (GIF, audio from a video,
  frames) are always created separately.
- **Settings**: save copies to the "FFmpeg" subfolder; encode video on the graphics card (NVIDIA, AMD
  or Intel, shown only if your card can do it); always wait for Enter at the end; beep when done;
  show the result in Explorer; **check graphics card** (after changing the card or the driver).

When fitting a video to a size limit, select the audio tracks to keep. Enter keeps all tracks and their combined bitrate counts toward the limit. Converting multi-track audio produces one file per selected track. During batch trim, clips shorter than the start time are skipped.

**Video**
- **To MP4 without quality loss**: for files that Telegram and phones do not accept as video.
  "Automatic" copies a suitable video without re-encoding and re-encodes the rest almost losslessly.
  You can also choose H.264 / H.265 on the CPU or on the graphics card.

<details>
<summary><b>360° and 180° video</b></summary>

- **Panoramic video…** — select one SDR video. Convert HDR to SDR first. Choose the projection manually (360° or 180° equirectangular, Cubemap 3 × 2, EAC, Dual fisheye). For stereo, select one half of a side-by-side (SBS) or top-bottom (TB) frame. This uses standard FFmpeg v360 layouts without camera-specific calibration or stitching.
  - Drag to look around, scroll to zoom and adjust roll to level the horizon. Choose Rectilinear, Tiny planet or Fisheye. Try a square frame for Tiny planet.
  - Seek to preview a frame and save it as PNG. MP4 (H.264) exports the entire video with one fixed view and all audio tracks (AAC). Subtitles are omitted. Output is always a separate file.

</details>

<details>
<summary><b>AV1 formats, quality and hardware encoding</b></summary>

- **AV1** — choose a format and then balanced, high quality or compact. All modes re-encode video and save a separate copy. Output size depends on the source. For a single video, **MP4 sample · 10 seconds** saves and opens the beginning at the selected quality.
  - **MP4** uses AAC for all audio tracks and copies them when all are already AAC. **WebM** uses Opus for all tracks. Both omit subtitles. **MKV** copies audio tracks, subtitles and attachments, converting MP4 mov_text subtitles to SRT.
  - PQ and HLG videos use 10-bit output without SDR tone mapping. Dynamic HDR10+ and Dolby Vision metadata may be lost. For SDR, run **HDR → SDR** first.
  - With GPU encoding enabled, the runner tests NVENC, AMF and Quick Sync specifically for AV1. If no hardware encoder works or encoding fails, it falls back to CPU (SVT-AV1 or libaom). H.264 support alone does not imply AV1 support. Playback requires a compatible player.

</details>

<details>
<summary><b>HDR to SDR profiles and limitations</b></summary>

- **HDR → SDR** works with video tagged PQ (HDR10) or HLG. Start with **Balanced · Mobius**. **Cinema · Hable** gives deeper shadows and **Bright · Reinhard** lifts midtones. For a single file, **Preview** saves and opens a PNG at 30% of the duration, capped at 30 seconds. Choose a profile directly to convert one or more files.
  - Always creates a separate MP4 (H.264, 8-bit limited-range BT.709) with all audio tracks in AAC and no subtitles. Tone mapping runs on the CPU. Encoding respects the graphics card setting. Requires zscale and tonemap from a full FFmpeg build.
  - PQ uses MaxCLL or mastering display peak luminance when available, otherwise 1000 nits. HLG assumes 1000 nits. Missing primaries or matrix tags default to BT.2020. Dynamic HDR10+ and Dolby Vision metadata are ignored. Dolby Vision without a compatible base layer is unsupported. Files without a PQ or HLG tag are skipped and reported as unprocessed.

</details>

- **Compress**: H.264 (broad compatibility), H.265 (smaller but slower), on the graphics card (fast).
- **Fit into a size limit**: Discord 20 MB / 10 MB, Catbox 200 MB
  or a custom size. Resolution and frame rate are picked for the video length.
  Options: balanced, smooth (60 fps), sharp (30 fps), H.265.
- **Downscale** to 1080p / 720p / 480p.
- **Trim**: fast without re-encoding (at keyframes) or exact; asks for start and end.
- **Speed**, **frame rate**, **rotate / flip** (including instant rotation without re-encoding).
- **Enhance**: stabilization, denoise, sharpen, remove black bars, deinterlace,
  smooth 60 fps by frame interpolation.
- **Remux** to MP4 / MKV without re-encoding.

<details>
<summary><b>Scene splitting and smart montage with transitions</b></summary>

- **Split by scene…** — select one video. After scanning, select a scene to see the frames before and after its start. The first scene shows only the opening frame. Increase sensitivity to detect more cuts. Adjust minimum scene length from 0 to 20 seconds without rescanning. **Remove cut** merges the selected scene with the previous one. **Undo** restores the last removed cut. Flashes and abrupt motion can trigger false cuts, and gradual transitions may be missed.
  - **Save scenes** creates a folder ending in `(scenes)` in the configured copy location. Clips named `scene-0001.mp4`, `scene-0002.mp4` and so on are encoded as H.264 with all audio tracks in AAC, without subtitles. The original is always kept. Saving is disabled when no cuts are found. For fixed time intervals without re-encoding, use **Split into parts…**.
- **Smart montage…** — select at least two SDR videos. Clips start in filename order. Use ↑ and ↓ to move a clip with its outgoing transition. Select a clip to preview its transition to the next clip. The last clip shows the previous transition. Pause and scrub the muted preview.
  - Choose one of 11 transitions or a hard cut. Set a duration from 0.2 to 3 seconds, capped at half the shorter clip. **Apply to all** copies the type and duration to every cut. The total duration at the top accounts for overlaps.
  - **Auto** matches the first clip. Other sizes are 1920×1080, 1080×1920 and 1080×1080. Black bars preserve aspect ratios when needed. Use **HDR → SDR** first for HDR footage.
  - Saves a separate MP4 with the (montage) suffix, H.264 at 30 fps without subtitles. First audio tracks are crossfaded and encoded to stereo AAC. Clips missing audio get silence. You can mute the whole output. Use the regular join command for matching clips without transitions or re-encoding.

</details>

- **Join the selected**, **split into parts** of N minutes, **strip metadata** (GPS, camera, dates).
- **Subtitles**: extract, add the `.srt` file next to the video, or burn into the picture.
- **Audio**: extract to MP3 / M4A / AAC / OPUS / OGG / FLAC / WAV / AIFF or as is to MKA (with several tracks it asks which ones: for MP3 and others each goes to its own file, for MKA all picked ones go into one); remove audio;
  pick tracks (one or several, with their names, for example OBS tracks); clean up voice noise; louder / quieter; normalize loudness (with several tracks it asks which ones to change, the others stay as they are).
- **Make from video**: GIF (three sizes), vertical 9:16 for Shorts / TikTok / Reels,
  frame from the middle, 4×4 thumbnail grid, reverse, frames every N seconds, teaser,
  **Telegram sticker** (WEBM up to 3 seconds), **square 1:1** (Instagram, avatars), **boomerang** (forward and back).

**Audio**: convert to MP3 / M4A / OPUS / OGG / FLAC / WAV / AIFF, louder / quieter, normalize loudness,
trim silence at both ends, trim, speed, join, split, clean up noise, make a video
(with the cover or a waveform), spectrogram, strip metadata. Converting to MP3 / M4A / FLAC keeps the cover.

**Effects** is in the FFmpeg menu for audio files and under **Audio** for video. For a single file, choose **Audio preview… → group → effect** to save and open a separate WAV of up to 12 seconds from the first selected track. For full processing, select a group directly in Effects for one or more files.

<details>
<summary><b>16 audio effects and track selection</b></summary>

- **Voice and speech** — podcast, speech clarity, de-esser and night mode.
- **Tone** — deep bass, warm tone, air and punch.
- **Stereo and space** — wide stereo, mono to stereo, headphone crossfeed and 8D panning. These four profiles output stereo even for 5.1 sources.
- **Sound design** — telephone, vintage radio, robot and 8-bit sound.

All 16 profiles save a copy even in replace mode. Processing uses 48 kHz with peak limiting. For video and MKA files with multiple tracks, enter track numbers separated by spaces or press Enter for all. Video and unselected tracks are copied without re-encoding. APE, WV and DTS output FLAC. WMV, OGV, MPG, MPEG, VOB and 3GP output MKV.

</details>

Audio files also support fades, mono, Slowed + reverb and Nightcore.

**iPhone ringtone**: M4R, the first 30 seconds with a fade-out.

**Images**: convert to JPG / PNG / WebP / AVIF / ICO, compress for websites, upscale ×2–×10,
downscale, rotate / flip, black and white, slideshow from the selected images, **crop to a square**,
**collage** of the selected images (in a row or in a column). In JPG transparent areas are filled with white.
**GIF**: to MP4 the way Telegram does it (many times smaller and smoother), or to a Telegram sticker (WEBM).

#### Photo and video effects

For multiple files the menu is called **Effects**.

<details>
<summary><b>Compare two files with a moving divider</b></summary>

**Split comparison** opens for two files. A appears on the left or top, B on the right or bottom. Use ⇄ to swap them. Drag the divider on the frame or use the slider. Press ▶ for muted playback and seek with the bottom slider. **PNG frame** saves the current split. Click the MP4 movement button to cycle through back and forth, one way and fixed.

Two photos produce a 4, 6 or 10 second video. Videos start together and stop at the shorter duration. An image paired with a video stays still. GIFs and other images use the first frame. Choose the first audio track from A or B, or mute the output. The first input sets the canvas size rounded to even pixels. Black bars preserve aspect ratios when needed. Video previews run at 15 fps and MP4 at 30 fps. Both formats save a separate copy with the _compare suffix.

</details>

**Effect gallery** works with a single file. The right pane loads 50 image or 54 video thumbnails. Pick a category and profile. Intensity ranges from 0 to 100% for this window only. Use ↺ to reset to 100%. Click **Compare** and drag the divider, or hold Space to see the entire original frame.

**Save a copy** renders the original at full resolution using the current aspect ratio, curvature and encoding settings. Click **Stop** or press Esc to cancel.

> **Rapid flicker.** Avoid the t4x1, t4x2, t8x2 and t16x2 video profiles if you are sensitive to flashing images.

<details>
<summary><b>Video preview, looping and PNG snapshots</b></summary>

For video, move the **Start** slider and click **▶**. Choose 3, 5 or 10 seconds and a size of 480, 720 or 960 pixels on the longer side, without upscaling. Clips stop at the end of the video. Click **■** to cancel preparation, **Ⅱ** to pause or **↻** to toggle looping. Click **▶** again after switching effects. Check the warning before playing flashing profiles.

Drag the divider, hold Space or adjust intensity during playback without rendering again. The silent 24 fps preview may differ in fine details, flicker or trails. The last three clips are cached in a temporary folder until you close the gallery. Saving always renders the full video.

Select one file and choose **Preview → group → profile** to save and open a PNG. For video the sample is taken near 30% of the clip, up to 30 seconds in. A single frame cannot show flicker or the full motion trail. To process one or more files, choose the group directly in the effects menu.

</details>

<details>
<summary><b>All profiles, settings and export formats</b></summary>

- Color CRTs — CGA ×2, EGA Hi, PAL TV, VGA Hi, VGA ×2, soft focus, aperture grille, arcade and MS-DOS.
- Monochrome CRTs — IBM 5151, P7, Apple II, TRS-80 TV, amber CGA, paper white EGA and white phosphor.
- Flat panels — inverted CGA LCD, electroluminescent EGA, wide blue LCD, plasma, light LCD, white backlit LCD and Game Boy.
- RGBI dithering — 4x1a, 4x2a, 4x1b, 4x2b, 8x2 and 16x2. **Rapid flicker** in the video-only t4x1, t4x2, t8x2 and t16x2 profiles. Avoid these if sensitive to flashing images.
- Cinema — Teal and orange, Golden hour, Film noir, Cold thriller, Bleach bypass, Faded summer, Neon city, Soft bloom.
- Art — Pencil sketch, Watercolor, Comic book, Screen print, Cyanotype, Neon edges, Engraving, Duotone.
- Cameras and styles — VHS tape, vintage film, 90s camcorder, pixelation and digital glitch.

Intensity mixes the effect with the original. Curvature defaults to the profile. 4:3 and 16:9 add padding without stretching. Quality controls H.264 encoding. Filters run on the CPU and can be slow at high resolutions. The existing GPU option accelerates encoding.

Always saves a separate MP4 with all audio tracks (AAC), or an opaque PNG for images (first frame of animations). Subtitles are omitted. Use a full FFmpeg build. The retro display profiles were inspired by [VileR’s CRT simulations](https://github.com/viler-int10h/FFmpeg-CRT-transform). The original BAT and configuration files are not required.

</details>

**More**: "Video + music" (select one video and one audio file to replace the audio or add background music),
check a file for broken parts, file info, play in ffplay, FFmpeg version (hold Shift).

## Other context menu items

Expand a section for menu paths and commands. System labels depend on the language of Windows and Nilesoft Shell. **Shift + right-click** reveals additional commands.

<details>
<summary><b>Tools · hashes, renaming, sharing and disk images</b></summary>

Select files or folders. Copy the reference hash to the clipboard to verify a file. Review proposed names before confirming a rename. **Share as a link** uploads the file to an external service and copies the link to the clipboard. Anyone with the link can download it. Service limits may change.

| Menu path | Items and conditions |
|---|---|
| Tools → Hash (checksum) | Show MD5, SHA-1, SHA-256 *(files)* |
| Tools → Hash (checksum) → Copy | MD5 *(one file)*<br>SHA-1 *(one file)*<br>SHA-256 *(one file)* |
| Tools → Hash (checksum) | Verify against a known hash… *(one file)*<br>Compare two files *(two files)*<br>Create a checksum file (SHA-256)<br>Verify with a checksum file *(.md5, .sha1, .sha256, .sha384, .sha512)* |
| Tools → Rename | lowercase<br>UPPERCASE<br>Sentence case<br>Title Case<br>Remove extra spaces<br>Spaces → underscores<br>Underscores → spaces<br>Dots → spaces<br>Add prefix…<br>Add suffix…<br>Find and replace…<br>Number…<br>Change extension… *(files)*<br>Undo last rename |
| Tools → Share as a link | temp.sh — for 3 days, up to 4 GB *(one file)*<br>uguu.se — for 3 hours, up to 128 MB *(one file)* |
| Tools → Disk image | Mount and open *(one ISO or IMG)*<br>Unmount *(one ISO or IMG)* |

</details>

<details>
<summary><b>Find in Everything</b></summary>

Requires Everything. Select one file, folder or drive, or right-click empty space in a folder.

| Menu path | Items and conditions |
|---|---|
| Find in Everything | In this folder<br>On the whole drive |
| Find in Everything → In this folder, only | Video<br>Images<br>Music<br>Documents<br>Archives<br>Programs<br>Folders |
| Find in Everything → Large files | In this folder, over 100 MB<br>In this folder, over 1 GB<br>On all drives, over 1 GB |
| Find in Everything | Modified today<br>Modified this week<br>Same extension here *(on a file)*<br>Same extension everywhere *(on a file)*<br>Same name everywhere *(on a file)* |

</details>

<details>
<summary><b>File manage · paths, extensions and selection</b></summary>

The copy menu displays actual names and paths. Selection works in the current Explorer folder. Try the pattern `*2024*.jpg`.

| Menu path | Items and conditions |
|---|---|
| File manage → Copy path | Copy paths (N items) *(multiple items)*<br>Full path<br>Open file location *(.lnk shortcut)*<br>Parent folder *(outside the drive root)*<br>Name with extension<br>Name without extension<br>Extension |
| File manage | Change extension *(one file)* |
| File manage → Select | Select all<br>Invert selection<br>Select none |
| File manage → Select → By type | Video<br>Images<br>Music<br>Documents<br>Archives<br>Folders only<br>Files only |
| File manage → Select → By size | Over 100 MB<br>Over 1 GB<br>Empty files |
| File manage → Select → By date modified | Today<br>This week<br>Older than 6 months |
| File manage → Select | Same extension *(one file)*<br>By mask… |

</details>

<details>
<summary><b>File manage · ownership, attributes, DLLs and new files</b></summary>

Attributes apply to one item. Taking ownership changes access permissions and can affect nested files. Right-click empty space in a folder to create a folder or file.

| Menu path | Items and conditions |
|---|---|
| File manage | Take ownership *(administrator)* |
| File manage → Show/Hide | System files<br>File name extensions |
| File manage → Attributes | Hidden<br>System<br>Read-only<br>Archive<br>Created *(display only)*<br>Modified *(display only)*<br>Accessed *(display only)* |
| File manage → Register DLL | Register *(DLL or OCX, administrator)*<br>Unregister *(DLL or OCX, administrator)* |
| File manage → New folder | With date and time<br>With a random name (GUID) |
| File manage → New file | TXT<br>XML<br>JSON<br>HTML |
| File manage | Folder options *(except on the desktop)* |

</details>

<details>
<summary><b>Open in LosslessCut</b></summary>

Requires LosslessCut. Opens one or more media files in the external editor for cutting without re-encoding.

| Menu path | Items and conditions |
|---|---|
| Main menu | Open in LosslessCut *(.mp4, .mkv, .mov, .avi, .webm, .m4v, .ts, .mts, .m2ts, .flv, .wmv, .mpg, .mpeg, .3gp, .mp3, .m4a, .aac, .flac, .wav, .ogg, .opus)* |

</details>

<details>
<summary><b>WinRAR · extraction, compression, profiles and help</b></summary>

Requires WinRAR. Extraction depends on the extensions registered with WinRAR. File and folder names appear in the commands. Each saved profile gets its own entry, up to ten. **Caution!** “Turn the folder into” and “Move everything” remove the original files after archiving. Deleting the archive after extraction requires confirmation.

| Menu path | Items and conditions |
|---|---|
| WinRar | Extract to...<br>Extract to "[name]\\"<br>Extract to "[name]\\" and delete the archive *(Shift, one archive)*<br>Extract each archive to its own folder *(multiple archives)*<br>Extract here<br>Add to archive... |
| WinRar → Add with a profile | Available WinRAR profile names (up to 10) |
| WinRar | Add to "[name].rar" *(Shift for ZIP)*<br>Add to "[parent folder].rar" *(if names differ, Shift for ZIP)* |
| WinRar → More archiving options | Turn the folder into "[name].rar" *(non-empty folder, Shift for ZIP)*<br>Move everything to "[name].rar" *(folder background, Shift for ZIP)*<br>Create an SFX archive "[name].sfx.exe" |
| WinRar | Convert archives...<br>Test archives...<br>Repair archive... *(one archive)*<br>Open in WinRAR... *(one archive)*<br>Browse in WinRAR... *(folder, drive or desktop)* |
| WinRar → WinRAR help *(Shift)* | Documentation...<br>Online support...<br>Install the Popcol theme<br>Update WinRAR... |

</details>

<details>
<summary><b>Terminal and development</b></summary>

Hold **Shift** to run a terminal as administrator or reveal the development menu. VS Code needs the code command, dotnet needs the .NET SDK, and migrations need the EF Core tools.

| Menu path | Items and conditions |
|---|---|
| Terminal | Command Prompt<br>Windows PowerShell<br>Windows Terminal *(if installed)* |
| Develop → Editors | Visual Studio Code<br>Notepad *(one file)* |
| Develop → dotnet | run<br>watch<br>clean<br>build debug<br>build release |
| Develop → dotnet → publish | publish single file<br>framework-dependent deployment<br>framework-dependent executable<br>self-contained deployment<br>single-file<br>single-file-trimmed |
| Develop → dotnet | ef migrations add InitialCreate<br>ef database update<br>help<br>version |

</details>

<details>
<summary><b>Go to · folders, Control Panel and Windows settings</b></summary>

Available on a selected item and on the taskbar. Settings pages vary by Windows version.

| Menu path | Items and conditions |
|---|---|
| Go to → Folders | Windows<br>System32<br>Program Files<br>Program Files x86<br>ProgramData<br>Apps<br>Users<br>Desktop<br>Downloads<br>Pictures<br>Documents<br>Start menu<br>Profile<br>AppData<br>Temp |
| Go to | Control Panel<br>All Control Panel Items<br>Run… |
| Go to → Settings | System<br>About<br>Your info<br>System info<br>Search<br>USB<br>Windows Update<br>Windows Security |
| Go to → Settings → Apps | Installed apps<br>Default apps<br>Optional features<br>Startup apps |
| Go to → Settings → Personalization | Personalization<br>Lock screen<br>Background<br>Colors<br>Themes<br>Start<br>Taskbar |
| Go to → Settings → Network | Status<br>Ethernet<br>Network connections |

</details>

<details>
<summary><b>Drives and mounted images</b></summary>

Right-click a drive in Explorer. To mount an ISO or IMG, use the disk image submenu in Tools.

| Menu path | Items and conditions |
|---|---|
| Drive maintenance | Disk Cleanup<br>Optimize (defragment / TRIM)<br>Check for errors *(administrator required)*<br>Disk Management |
| Main menu | Eject mounted image *(virtual drive)* |

</details>

<details>
<summary><b>Power and shutdown timer</b></summary>

Available on the desktop and taskbar. Shutdown and restart require confirmation.

| Menu path | Items and conditions |
|---|---|
| Power | Lock<br>Sleep<br>Hibernate *(if enabled in Windows)*<br>Restart<br>Shut down |
| Power → Shut down on a timer | In 15 minutes<br>In 30 minutes<br>In 1 hour<br>In 1.5 hours<br>In 2 hours<br>In 3 hours<br>Cancel the timer |
| Power | Restart to BIOS/UEFI<br>Advanced startup<br>Sign out |

</details>

<details>
<summary><b>Taskbar · apps, windows and system commands</b></summary>

Right-click empty space on the taskbar. Window arrangement commands and system labels vary by Windows version.

| Menu path | Items and conditions |
|---|---|
| Apps | Paint<br>Edge<br>Calculator<br>Registry Editor |
| Windows | Cascade windows<br>Show windows stacked<br>Show windows side by side<br>Minimize all windows<br>Restore all windows |
| Main menu | Desktop<br>Settings<br>Task Manager<br>Taskbar settings<br>Exit Explorer *(Shift, restarts Explorer)* |

</details>

<details>
<summary><b>Nilesoft Shell · configuration and 11 themes</b></summary>

Hold **Shift** and right-click the taskbar. You can switch themes without restarting Explorer.

| Menu path | Items and conditions |
|---|---|
| Nilesoft Shell | Configuration<br>Manager<br>Program folder<br>Version *(display only)* |
| Nilesoft Shell → Theme | Acrylic<br>Modern<br>Light<br>Neon<br>Dracula<br>Nord<br>Codec<br>Sunset<br>macOS<br>Turquoise glass<br>Fluent (Windows accent color) |
| Nilesoft Shell | Documentation<br>Donate |

[See all themes](README.en.md#themes)

</details>

<details>
<summary><b>Windows and third-party menu entries</b></summary>

The preset groups existing commands from Windows and installed apps. Labels depend on the system language, selection and app version. Empty submenus may be hidden.

| Menu path | Items and conditions |
|---|---|
| Pin/Unpin | Pin to or unpin from taskbar<br>Pin to or unpin from Start |
| More options | Send to<br>Share<br>Create shortcut<br>Set as desktop background<br>Rotate left<br>Rotate right<br>Map network drive<br>Disconnect network drive<br>Format<br>Eject<br>Give access to<br>Include in library<br>Print |
| File manage | Copy as path<br>Customize this folder *(folder or drive background)* |
| Terminal | Open Linux shell here<br>Open PowerShell window here |
| Programs | Git *(Open Git)*<br>Open with Code<br>Compress Folder<br>Adobe Acrobat |
| Programs · folders only | VLC<br>MPC-HC<br>AIMP |
| Access · Win 10 Tweaker | Take ownership<br>Internet access controls |
| Desktop Recycle Bin | Empty Recycle Bin |
| Bottom of main menu | NVIDIA App<br>NVIDIA Control Panel |
| Hidden by preset rules | Restore previous versions<br>Cast to device<br>Scan with Microsoft Defender<br>Open in Terminal<br>Default WinRAR menu *(replaced by the preset)* |

</details>
