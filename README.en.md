**English** | [Русский](README.md)

# Nilesoft Shell preset: FFmpeg in the right-click menu

A Windows File Explorer preset in English and Russian. Select files, right-click and choose **FFmpeg** to compress video, trim a recording, extract audio or edit images. The preset also includes 11 themes, Everything search, batch renaming and file hashes.

**[Download the latest release](https://github.com/SolidSnake1765/nilesoft-shell-preset/releases/latest)** · [Setup](#install-nilesoft-shell) · [FFmpeg commands](#all-ffmpeg-menu-items) · [Other commands](#other-context-menu-items) · [Guide](MENU.en.md) · [Changelog](CHANGELOG.en.md)

Extract the entire `nilesoft-shell-preset-*.zip` archive and run **Install.cmd**. Requires **Nilesoft Shell 1.9.18+**. Install **FFmpeg 9.0+** with **ffprobe** separately for media tools. Tested on Windows 11.

## FFmpeg highlights

The **effect gallery** offers 50 photo profiles and 54 video profiles. Select one file, open **Photo effects** or **Video effects** and choose **Effect gallery**. Loop a video clip, drag the divider to compare it with the original and adjust intensity during playback.

![Split preview in the effect gallery with a test video, Russian interface](docs/screenshots/10-gallery.png)

### All FFmpeg menu items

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

See the [FFmpeg guide](MENU.en.md#ffmpeg) for examples, limitations and output formats.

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

## What it looks like

<p align="center">
  <img src="docs/screenshots/03-ffmpeg-size-limit.png" width="560" alt="FFmpeg menu: fit a video into the Discord size limit">
</p>
<p align="center">
  <img src="docs/screenshots/09-ffmpeg-progress.png" width="700" alt="FFmpeg window: progress bar and computer load">
</p>

Screenshots show the Russian menu; the English one has the same items.

<details>
<summary><b>More screenshots</b> (click to open)</summary>

| | |
|---|---|
| Main menu on a video<br><img src="docs/screenshots/01-main.png" width="200"> | FFmpeg<br><img src="docs/screenshots/02-ffmpeg.png" width="360"> |
| FFmpeg settings (graphics card)<br><img src="docs/screenshots/04-ffmpeg-settings.png" width="420"> | Make from video: GIF, 9:16, frames<br><img src="docs/screenshots/05-ffmpeg-make-from-video.png" width="420"> |
| Batch rename<br><img src="docs/screenshots/06-tools-rename.png" width="420"> | Everything search<br><img src="docs/screenshots/07-everything.png" width="300"> |
| Smart select<br><img src="docs/screenshots/08-smart-select.png" width="420"> | |

</details>

## Themes

11 themes: pick one during setup and switch any time right from the menu.

| | | | |
|---|---|---|---|
| Acrylic (default)<br><img src="docs/screenshots/themes/acrylic.png" width="170" alt="Acrylic (default)"> | Modern<br><img src="docs/screenshots/themes/modern.png" width="170" alt="Modern"> | Light<br><img src="docs/screenshots/themes/light.png" width="170" alt="Light"> | Neon<br><img src="docs/screenshots/themes/neon.png" width="170" alt="Neon"> |
| Dracula<br><img src="docs/screenshots/themes/dracula.png" width="170" alt="Dracula"> | Nord<br><img src="docs/screenshots/themes/nord.png" width="170" alt="Nord"> | Codec<br><img src="docs/screenshots/themes/codec.png" width="170" alt="Codec"> | Sunset<br><img src="docs/screenshots/themes/sunset.png" width="170" alt="Sunset"> |
| macOS<br><img src="docs/screenshots/themes/macos.png" width="170" alt="macOS"> | Turquoise glass<br><img src="docs/screenshots/themes/glass.png" width="170" alt="Turquoise glass"> | Fluent<br><img src="docs/screenshots/themes/fluent.png" width="170" alt="Fluent"> |  |

**How to switch the theme:**

- **From the menu**: Shift + right-click the taskbar → **Nilesoft Shell → Theme** → pick a theme.
  The next menu already opens in it; the current theme has a check mark.
- **During setup**: `Install.cmd` asks which theme to turn on. On a reinstall it offers the one you have now.
- **By hand**: the themes are in `imports/themes/`, one file per theme. Open `shell.nss` in Notepad and change
  the file name in the line `import 'imports/themes/acrylic.nss'`, for example to `neon.nss`. Save it and
  **Ctrl + right-click** the desktop: that makes Nilesoft reread the settings (no need to restart Explorer).

File names: `acrylic`, `modern`, `light`, `neon`, `dracula`, `nord`, `codec`, `sunset`, `macos`,
`glass` (Turquoise glass), `fluent`. Fluent takes the Windows accent color (Settings → Personalization → Colors),
so yours may be another color than the red one in the picture.
The easiest way to make your own theme is to copy any of these: the settings are in the [Nilesoft docs](https://nilesoft.org/docs/configuration/themes).

---

<details>
<summary><b>What is inside</b></summary>

| What | Why |
|---|---|
| `Install.cmd` | Automatic setup: run it and it does everything |
| `config/en`, `config/ru` | The menu itself (`shell.nss` and the `imports` folder) in English and Russian |
| `setup/install.ps1` | The setup script that `Install.cmd` starts |
| `MENU.en.md`, `MENU.md` | Description of every menu item |
| `CHANGELOG.en.md`, `CHANGELOG.md` | Changelog by version |
| `docs/screenshots` | Screenshots for this page (`themes/` has every theme) |
| `dev/` | For those who want to change the menu: file generators, the translation dictionary and a checker |
| `tests/` | Automated checks for menus, media processing and setup |

</details>

## Install Nilesoft Shell

There is no menu without it. <https://nilesoft.org/download> has two options, both work:

- **Portable version** (`portable.zip`): just extract it to any folder, for example `D:/APPS/Nilesoft Shell`.
  Nothing gets installed; the preset setup registers it in Windows. More in [Portability](#portability).
- **Regular install**: `setup-x64.msi`, or `winget install Nilesoft.Shell`, or `scoop install nilesoft-shell`.

Then install the programs you want from the [list below](#required-programs). This is optional:
without a program you simply do not get its items. If you install one later, run the preset setup again.

## Install or update the preset

1. Run **Install.cmd**. Choose the menu language, Nilesoft folder and [theme](#themes).
2. Review the paths to FFmpeg, Everything and LosslessCut. Enter accepts the first match. A dash disables the integration. The setup checks only the chosen FFmpeg build before requesting administrator rights.
3. In the same window, choose whether to register Nilesoft and restart Explorer after installation. Registration is required for first use. Only approve an unrecognized build if you trust its source.
4. Approve the Windows administrator prompt if it appears. Wait for the result in the original window. Setup backs up the old menu before copying the files.

Keep `ffprobe.exe` next to `ffmpeg.exe`. Only the **Play in ffplay** command requires `ffplay.exe`. Gallery playback works without it.

<details>
<summary><b>Installer checks and command-line options</b></summary>

Running setup as administrator or with `-Yes` skips FFmpeg and GPU probes. Use **FFmpeg → Settings → Check graphics card** afterwards.
For isolated tests, use `-Offline -Target <folder> -NoRegister -NoElevate -Yes` with a disposable Nilesoft folder. This still copies files. `-NoProbe` alone keeps program discovery enabled.

</details>

<details>
<summary><b>Manual setup and registration</b></summary>

1. Open the Nilesoft Shell folder (the one with `shell.exe`: usually `C:/Program Files/Nilesoft Shell`, for the portable one wherever you extracted it). Save its `shell.nss`
   file and `imports` folder somewhere: that is your current menu.
2. Copy the contents of **`config/en`** (or `config/ru` for the Russian menu) into the Nilesoft Shell folder:
   the `shell.nss` file and the `imports` folder, replacing the files. Windows asks for administrator rights, allow it.
   The Acrylic theme is on; to pick another one right away, see [Themes](#themes).
3. If your programs are installed in unusual places, open `imports/paths.nss` in Notepad
   and put the paths in (see [Does it matter where programs are installed](#does-it-matter-where-programs-are-installed)).
   If they are installed the usual way, do nothing: the menu finds them itself.
4. Open a **terminal as administrator** in the Nilesoft Shell folder and run:
   ```
   .\shell.exe -register -treat -restart
   ```
   (`-treat` turns off the short Windows 11 menu, `-restart` restarts Explorer).
5. If you have Intel graphics (or GPU encoding did not show up), right-click any video →
   **FFmpeg → Settings → Check graphics card**.

</details>

## Required programs

| Program | For | Required? | Where to get it |
|---|---|---|---|
| **Nilesoft Shell** 1.9.18 or newer | The menu itself | **Yes** | <https://nilesoft.org/download> · `winget install Nilesoft.Shell` |
| **FFmpeg** 9.0 or newer | The "FFmpeg" menu: video, audio, images | No | <https://www.gyan.dev/ffmpeg/builds/> · `winget install Gyan.FFmpeg` |
| **Everything** | The "Find in Everything" menu | No | <https://www.voidtools.com/> · `winget install voidtools.Everything` |
| **LosslessCut** | The "Open in LosslessCut" item | No | <https://github.com/mifi/lossless-cut/releases> (Windows archive) |
| **WinRAR** | The "WinRar" menu (extract and archive) | No | <https://www.win-rar.com/> · `winget install RARLab.WinRAR` |
| **NVIDIA, AMD or Intel** graphics with a driver | Fast video encoding on the graphics card | No | Your normal graphics driver |
| VS Code, .NET SDK | The hidden "Develop" menu (Shift + right-click) | No | For programmers only |

Already part of Windows, nothing to install: PowerShell 5.1, curl, disk check, ISO mounting.

### Which FFmpeg version

- **FFmpeg 9.0 or newer** is recommended for all features. Preset 1.2.1 was tested with FFmpeg 9.0.2. Setup warns about older versions but still allows installation.
- Use a full GPL build with `libx264`, `libx265` and either `libsvtav1` or `libaom-av1`. HDR to SDR requires `zscale` and `tonemap`. Panoramic video uses `v360`. Filters vary by build.
- Manual way: download `ffmpeg-release-full.7z` and extract it anywhere
  (for example `C:/ffmpeg`). Inside there is a `bin` folder with `ffmpeg.exe`, `ffprobe.exe` and `ffplay.exe`.

### Encoding on the graphics card

The menu tests NVIDIA NVENC, AMD AMF and Intel Quick Sync by encoding a sample. H.264 support does not guarantee AV1 support. If hardware AV1 encoding is unavailable or fails, the menu retries on the CPU. The GPU accelerates encoding while gallery filters run on the CPU.

Turn it on in the menu: **FFmpeg → Settings → Encode video on the graphics card**.
After changing the card or the driver: **FFmpeg → Settings → Check graphics card**.

> H.264 NVENC was tested on NVIDIA hardware. For AMD and Intel the settings were checked
> against the documentation and ffmpeg itself, but the preset has not been run on real AMD or Intel graphics yet.
> If something is wrong, turn GPU encoding off and report it in Issues.

**About Everything.** The regular installer version is best: it installs a service and sees all drives.
The portable version needs administrator rights to index drives (turn on "Run as administrator"
in its settings or install the Everything service).

**About WinRAR.** If you use 7-Zip or another archiver, no problem: the WinRar menu just does not
appear, and your archiver keeps its own items.

---

## Does it matter where programs are installed?

**No.** Programs are found automatically:

1. The setup looks everywhere: in PATH, among installed and running programs and in folders
   with a similar name on all drives (for example `D:/Soft/ffmpeg-9.0/bin`). The paths it finds are
   written to `imports/paths.nss` in the Nilesoft Shell folder.
2. Even without the setup the menu checks the usual places itself: `Program Files`, winget, scoop
   and chocolatey folders, `C:/ffmpeg/bin`.

If you **moved a program** to another folder, run `Install.cmd` again or open
`imports/paths.nss` in the Nilesoft Shell folder and put the path into the top lines:

```
$ff_bin_user = 'D:\Soft\FFmpeg\bin'                    // folder that contains ffmpeg.exe
$ev_exe_user = 'C:\Program Files\Everything\Everything.exe'
$lc_exe_user = 'D:\Soft\LosslessCut\LosslessCut.exe'
```

Use `-` to disable a program. Empty quotes `''` mean "find it yourself". The only limitation: the path must not contain an apostrophe `'`.

## Do I need to add anything to PATH?

**No.** The menu starts programs by their full path and does not need PATH.
Add FFmpeg to PATH only if you want to type `ffmpeg` in a terminal yourself:
Settings → System → About → Advanced system settings → Environment Variables →
`Path` → New → the path to the `bin` folder. Installing with winget adds it to PATH for you.
For the "Develop" menu the `code` command must work in a terminal; the VS Code installer sets that up.

## Portability

The preset is built with portable programs in mind: **nothing has to be installed into the system**.

- **Nilesoft Shell** can be portable (`portable.zip` from <https://nilesoft.org/download>), in any folder
  on any drive. The preset setup finds it itself:
  - if it is already registered, by its registry entry (it holds the full path to its `shell.dll`);
  - if not yet, by a folder with "Nilesoft" in its name, up to two levels from a drive root
    (for example `D:/APPS/Nilesoft Shell`), or in Downloads, Desktop or Documents;
  - if nothing is found, it asks you to paste the folder that contains `shell.exe`.

  The setup registers it in Windows itself.
- **FFmpeg, Everything, LosslessCut** can be portable too: their folders are found the same way
  (the name contains the program name, up to two levels from a drive root plus two levels inside, for example `D:/Soft/ffmpeg-9.0/bin`).
  Portable Everything needs administrator rights to index drives (see above).
- **Moved the Nilesoft Shell folder?** Run `Install.cmd` again (or register it by hand:
  `.\shell.exe -register -treat -restart` from the new folder as administrator). The menu scripts take their path
  from the Nilesoft folder, so nothing inside needs editing.
- **Moved FFmpeg, Everything or LosslessCut?** Run `Install.cmd` again or put the new path into `imports/paths.nss`.
- **What the preset leaves outside its folder**: the Nilesoft registration in Windows (`.\shell.exe -unregister` removes it),
  its settings in the registry key `HKEY_CURRENT_USER/Software/Nilesoft-FFmpeg-menu` and the rename undo file
  in `%LOCALAPPDATA%`. Nothing else.

---

## What happens if a program is missing

Nothing breaks: that program's items are simply **not shown**.

| Missing | In the menu |
|---|---|
| FFmpeg | No "FFmpeg" menu. Everything else works |
| Everything | No "Find in Everything" menu |
| LosslessCut | No "Open in LosslessCut" item |
| WinRAR | No "WinRar" menu |
| A graphics card that can encode video | No "on the graphics card" items and no GPU setting in the FFmpeg menu. The CPU encodes everything |
| VS Code / .NET | Items in the hidden "Develop" menu will not work (the menu itself only shows with Shift) |
| Hibernation turned off in Windows | No "Hibernate" item in the "Power" menu |

Rules for other programs (Win 10 Tweaker, VLC, MPC-HC, AIMP, Git, VS Code, Adobe Acrobat, NVIDIA)
gather their items into the "Programs" and "Access" submenus. Without those programs the rules find nothing,
and empty submenus are not shown.

---

## Troubleshooting

- **A theme or a `.nss` edit did not apply.** Ctrl + right-click an empty area of the taskbar. Repeat if needed.
- **The menu did not change.** Restart Explorer or the computer. If that does not help, open a terminal
  as administrator in the Nilesoft Shell folder and run `.\shell.exe -register -treat -restart`.
- **All items are gone or the menu looks odd.** Nilesoft writes errors to `shell.log` in its folder.
  Usually it is a typo after editing a `.nss` file by hand. Restore the file from `backup` or run the setup again.
- **The FFmpeg window closed with an error.** FFmpeg → Settings → turn on "Always wait for Enter at the end",
  repeat and read the error message.
- **Processing suddenly slows down near the end and the window shows "CPU 0%".** The disk may be struggling to keep up with writes (happens with nearly full SSDs and with HDDs on big files). Free up space or save results to another drive.
- **An error when encoding on the graphics card.** Turn off "FFmpeg → Settings → Encode video on the graphics card"
  and update the graphics driver. Then "Check graphics card" again.
- **The antivirus complains about scripts.** Menu items start the PowerShell scripts `ffmpeg-run.ps1` and
  `tools-run.ps1` from the `imports` folder. They are plain text files you can open and read.
- **Windows in another language.** Everything works, but a couple of system items may stay where they are:
  the rules that move them know the English and Russian names of system items.
- **Windows 10.** It should work, but the preset was only tested on Windows 11. Windows 10 does not have
  the theme font (Segoe UI Variable), so the menu uses the standard font.

## Uninstall

- Get your old menu back: copy `shell.nss` and `imports` from `Nilesoft Shell/backup/before-preset-<date>`
  back into the Nilesoft Shell folder and restart Explorer.
- Remove Nilesoft Shell completely: uninstall it in Settings → Apps (or in a terminal as
  administrator: `.\shell.exe -unregister -restart`, then delete the folder).
- FFmpeg menu settings live in the registry: `HKEY_CURRENT_USER/Software/Nilesoft-FFmpeg-menu`
  (you can delete that key). The rename undo file: `%LOCALAPPDATA%/Nilesoft-tools-rename-undo.json`.

---

## Make it yours

The menu is described by `.nss` text files (open them in Notepad or VS Code). Everything about the
configuration language, themes and icons is in the Nilesoft Shell documentation:

- Documentation: <https://nilesoft.org/docs>
- Icons (glyphs) for menu items: <https://nilesoft.org/glyphs>
- Nilesoft Shell source code: <https://github.com/moudey/Shell>
- Nilesoft Shell community on Discord (themes and ready-made snippets): <https://discord.gg/Mg3tum2sd8>
- A large library of ready-made snippets: <https://github.com/RubicBG/Nilesoft-Shell-Snippets>

A few quick tips:

- **Transparency and colors**: the file of your theme in `imports/themes/` (`opacity`: lower = more transparent).
- **Program paths**: `imports/paths.nss`.
- **Remove a whole menu**: in `shell.nss` put `//` in front of its `import 'imports/...'` line.
- After an edit, save the file and Ctrl + right-click the desktop: Nilesoft rereads the settings
  (if that does not help, restart Explorer). Make a copy of the file before editing.
  If the menu disappears, look at `shell.log` in the Nilesoft Shell folder: it says which line is wrong.

## Credits and licenses

- This preset: MIT license, see [LICENSE](LICENSE).
- Nilesoft Shell and its default menu files (`images.nss`, the base of `goto`, `terminal`, `file-manage`, `taskbar`, `develop`, `modify`): © Moudey, MIT license.
- The WinRAR menu is based on a RubicBG snippet (CC0); the tools are rewritten after his library.
- The macOS, Turquoise glass and Fluent themes come from the Nilesoft community, adapted to the preset. The Dracula
  and Nord palettes belong to their authors ([draculatheme.com](https://draculatheme.com), [nordtheme.com](https://www.nordtheme.com), MIT).

---

## My other projects

- **[Local VOT](https://github.com/SolidSnake1765/local-vot)**: Russian voice-over for your own videos with Yandex voices
  (via Yandex Disk or Google Drive), a Windows app.
- **[RTSS Overlay Preset](https://github.com/SolidSnake1765/rtss-overlay-preset)**: an in-game monitoring overlay for RivaTuner
  in the i2HARD style: no HWiNFO, live RAM frequency and timings; the setup adapts it to your hardware.
- **Snake VPN**: my personal VPN service for users in Russia:
  - [Telegram bot](https://t.me/SnakeVPNServiceBot).
  - [snakeservice.tech](https://snakeservice.tech): the service website. Use it instead of the bot or together with it:
    subscription, devices, payment, support. You can sign up with Google or Discord, Telegram is not required.
  - [free.snakeservice.tech](https://free.snakeservice.tech): free proxies for Telegram. They used to be inside the bot,
    now they have their own site. No subscription needed, so save the link and share it with friends:
    it helps when Telegram does not open.
