**English** | [Русский](MENU.md)

# What is in the menu

Items appear only where they make sense: the FFmpeg menu only on video, audio and images,
"Power" only on the desktop and the taskbar, and so on. Almost every item has a tooltip:
hover over it for a second.

How to make the menu yours: [README.en.md](README.en.md#make-it-yours).

---

## Files and folders

### FFmpeg
*(needs FFmpeg; on video, audio and images; works on several selected files at once)*

Processing opens in a window with a progress bar, time left and the load on the CPU,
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
- **Compress**: H.264 (plays everywhere), H.265 (smaller but slower), on the graphics card (fast).
- **Fit into a size limit**: guaranteed to fit: Discord 20 MB / 10 MB, Catbox 200 MB
  or a custom size. Resolution and frame rate are picked for the video length.
  Options: balanced, smooth (60 fps), sharp (30 fps), H.265.
- **Downscale** to 1080p / 720p / 480p.
- **Trim**: fast without re-encoding (at keyframes) or exact; asks for start and end.
- **Speed**, **frame rate**, **rotate / flip** (including instant rotation without re-encoding).
- **Enhance**: stabilization, denoise, sharpen, remove black bars, deinterlace,
  smooth 60 fps by frame interpolation.
- **Remux** to MP4 / MKV without re-encoding.
- **Split by scene…** — select one video. After scanning, select a scene to see the frames before and after its start. The first scene shows only the opening frame. Increase sensitivity to detect more cuts. Adjust minimum scene length from 0 to 20 seconds without rescanning. **Remove cut** merges the selected scene with the previous one. **Undo** restores the last removed cut. Flashes and abrupt motion can trigger false cuts, and gradual transitions may be missed.
  - **Save scenes** creates a folder ending in `(scenes)` in the configured copy location. Clips named `scene-0001.mp4`, `scene-0002.mp4` and so on are encoded as H.264 with all audio tracks in AAC, without subtitles. The original is always kept. Saving is disabled when no cuts are found. For fixed time intervals without re-encoding, use **Split into parts…**.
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
**Effects**: fade in and out, make mono, Slowed + reverb, Nightcore.
**iPhone ringtone**: M4R, the first 30 seconds with a fade-out.

**Images**: convert to JPG / PNG / WebP / AVIF / ICO, compress for websites, upscale ×2–×10,
downscale, rotate / flip, black and white, slideshow from the selected images, **crop to a square**,
**collage** of the selected images (in a row or in a column). In JPG transparent areas are filled with white.
**GIF**: to MP4 the way Telegram does it (many times smaller and smoother), or to a Telegram sticker (WEBM).

#### Photo and video effects

For multiple files the menu is called **Effects**.

**Split comparison** opens for two files. A appears on the left or top, B on the right or bottom. Use ⇄ to swap them. Drag the divider on the frame or use the slider. Press ▶ for muted playback and seek with the bottom slider. **PNG frame** saves the current split. Click the MP4 movement button to cycle through back and forth, one way and fixed.

Two photos produce a 4, 6 or 10 second video. Videos start together and stop at the shorter duration. An image paired with a video stays still. GIFs and other images use the first frame. Choose the first audio track from A or B, or mute the output. The first input sets the canvas size rounded to even pixels. Black bars preserve aspect ratios when needed. Video previews run at 15 fps and MP4 at 30 fps. Both formats save a separate copy with the _compare suffix.

**Effect gallery** works with a single file. The right pane loads 50 image or 54 video thumbnails. Pick a category and profile. Intensity ranges from 0 to 100% for this window only. Use ↺ to reset to 100%. Click **Compare** and drag the divider, or hold Space to see the entire original frame.

**Save a copy** renders the original at full resolution using the current aspect ratio, curvature and encoding settings. Click **Stop** or press Esc to cancel. The gallery uses a scaled still frame. Fine grids, motion and phosphor trails may look different in the exported video. Closing the window removes temporary images.

Select one file and choose **Preview → group → profile** to save and open a PNG. For video the sample is taken near 30% of the clip, up to 30 seconds in. A single frame cannot show flicker or the full motion trail. To process one or more files, choose the group directly in the effects menu.

- Color CRTs — CGA ×2, EGA Hi, PAL TV, VGA Hi, VGA ×2, soft focus, aperture grille, arcade and MS-DOS.
- Monochrome CRTs — IBM 5151, P7, Apple II, TRS-80 TV, amber CGA, paper white EGA and white phosphor.
- Flat panels — inverted CGA LCD, electroluminescent EGA, wide blue LCD, plasma, light LCD, white backlit LCD and Game Boy.
- RGBI dithering — 4x1a, 4x2a, 4x1b, 4x2b, 8x2 and 16x2. **Rapid flicker** in the video-only t4x1, t4x2, t8x2 and t16x2 profiles. Avoid these if sensitive to flashing images.
- Cinema — Teal and orange, Golden hour, Film noir, Cold thriller, Bleach bypass, Faded summer, Neon city, Soft bloom.
- Art — Pencil sketch, Watercolor, Comic book, Screen print, Cyanotype, Neon edges, Engraving, Duotone.
- Cameras and styles — VHS tape, vintage film, 90s camcorder, pixelation and digital glitch.

Intensity mixes the effect with the original. Curvature defaults to the profile. 4:3 and 16:9 add padding without stretching. Quality controls H.264 encoding. Filters run on the CPU and can be slow at high resolutions. The existing GPU option accelerates encoding.

Always saves a separate MP4 with all audio tracks (AAC), or an opaque PNG for images (first frame of animations). Subtitles are omitted. Use a full FFmpeg build. The retro display profiles were inspired by [VileR’s CRT simulations](https://github.com/viler-int10h/FFmpeg-CRT-transform). The original BAT and configuration files are not required.

**More**: "Video + music" (select one video and one audio file to replace the audio or add background music),
check a file for broken parts, file info, play in ffplay, FFmpeg version (hold Shift).

### Tools
- **Hash (checksum)**: show MD5 / SHA-1 / SHA-256, copy, verify against a hash from the clipboard,
  compare two files, create and verify a checksum file.
- **Rename** (many files at once): letter case, spaces and underscores, dots → spaces,
  add a prefix / suffix, find and replace, number, change extension.
  It shows a preview first and asks for confirmation. There is **undo last rename**.
- **Share as a link**: upload a file to temp.sh (up to 4 GB, 3 days) or uguu.se (up to 128 MB, 3 hours),
  the link is copied to the clipboard. **Warning:** anyone with the link can download the file.
  Do not upload anything private.
- **Disk image** (on `.iso` and `.img`): mount and open / unmount.

### Find in Everything
*(needs Everything)*: instant search in this folder, on the whole drive, only video / images / music /
documents / archives / programs / folders, large files, modified today or this week,
files with the same extension or the same name (finding copies).

### File manage
- **Copy path**: full path, folder, name, name without extension, extension; paths of several files at once.
- **Change extension**.
- **Select**: all, invert, none; **smart select** in the current folder: by type (video, images,
  music, documents, archives, folders only, files only), by size, by date, same extension,
  by mask (for example `*2024*.jpg`).
- **Take ownership**, **show / hide** system files and extensions,
  **attributes** (hidden, system, read-only), **register DLL**.
- **New folder** with the date or a random name, **new file** (TXT, XML, JSON, HTML).

### Open in LosslessCut
*(needs LosslessCut; on video and audio)*: fast trimming without re-encoding in a separate program.

### WinRar
*(needs WinRAR)*: extract here / to a folder / each archive to its own folder (with Shift, also delete the archive),
add to an archive, convert, test, repair archives.

### Terminal
Command Prompt, PowerShell or Windows Terminal in the current folder.
Hold **Shift** to run as administrator.

### Go to
Quick access to system folders (Windows, Program Files, AppData, Downloads, Temp…), Control Panel
and Settings pages.

### Submenus that collect other items
- **Pin/Unpin**: the "Pin to Start / taskbar" items.
- **More options** (a standard Nilesoft submenu, its name follows the Windows language): rarely used system
  items like Send to, Share, Create shortcut, Print.
- **Programs**: items of Git, VS Code, Compress Folder, Adobe Acrobat and media players (on folders).
- **Access**: Win 10 Tweaker items about ownership and internet access.

Without those programs these submenus simply do not appear.

### Develop
*(only with Shift held)*: open in VS Code or Notepad, `dotnet` commands (run, build, publish…).

---

## Drives
- **Drive maintenance**: Disk Cleanup, optimize (defragment / TRIM), check for errors,
  Disk Management.
- **Eject mounted image**: on a virtual drive with an ISO.

## Desktop and taskbar
- **Power**: lock, sleep, hibernate (if enabled in Windows), restart, shut down,
  shut down on a timer (15 minutes to 3 hours, can be cancelled), restart to BIOS/UEFI,
  advanced startup, sign out. Everything that turns the computer off
  asks for confirmation first ("No" is the default).
- **Taskbar**: apps (Paint, Edge, Calculator, Registry Editor), window arrangement,
  desktop, settings, Task Manager.
  With Shift: the Nilesoft Shell menu itself: configuration, program folder, documentation and **Theme**:
  switches the menu theme (pictures of every theme are in the [README](README.en.md#themes)).
