**English** | [Русский](README.md)

# Nilesoft Shell preset: FFmpeg in the right-click menu

A Windows File Explorer preset in English and Russian. Select files, right-click and choose **FFmpeg** to compress video, trim a recording, extract audio or edit images. The preset also includes 11 themes, Everything search, batch renaming and file hashes.

**[Download the latest release](https://github.com/SolidSnake1765/nilesoft-shell-preset/releases/latest)** · [Setup](#install-nilesoft-shell) · [All commands](MENU.en.md) · [Changelog](CHANGELOG.en.md)

Extract the entire `nilesoft-shell-preset-*.zip` archive and run **Install.cmd**. Requires **Nilesoft Shell 1.9.18+**. Install **FFmpeg 9.0+** with **ffprobe** separately for media tools. Tested on Windows 11.

## FFmpeg highlights

The **effect gallery** offers 50 photo profiles and 54 video profiles. Select one file, open **Photo effects** or **Video effects** and choose **Effect gallery**. Loop a video clip, drag the divider to compare it with the original and adjust intensity during playback.

![Split preview in the effect gallery with a test video, Russian interface](docs/screenshots/10-gallery.png)

<details>
<summary><b>Montage, scene splitting and two-file comparison</b></summary>

**FFmpeg → Smart montage…** combines multiple videos. Arrange clips, choose transitions and review each cut before exporting.

**FFmpeg → Split by scene…** detects hard cuts in a single video. Review the frames before and after each cut, remove unwanted boundaries and save clips to a new folder.

**FFmpeg → Split comparison** — select two images, two videos or one of each. Drag the divider and save a PNG frame or an MP4 video.

</details>

<details>
<summary><b>360° and 180° video, HDR to SDR, AV1 and 16 audio effects</b></summary>

**FFmpeg → Panoramic video…** lets you drag to frame a view and export a flat MP4 or PNG from 360° or 180° footage.

**FFmpeg → AV1** offers MP4, MKV and WebM with three quality profiles. Check player compatibility with a ten-second MP4 sample.

**FFmpeg → HDR → SDR** adapts PQ and HLG video for SDR displays. Preview one of three profiles in PNG and save a separate BT.709 MP4.

**FFmpeg → Effects** for audio and **FFmpeg → Audio → Effects** for video include 16 profiles from speech processing to 8D panning. Preview up to 12 seconds as WAV for a single file.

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
3. Approve the Windows prompt to back up the old menu and copy the new files. Confirm the source of an unrecognized Nilesoft build only if you trust it.
4. Choose whether to register Nilesoft and restart Explorer. First-time setup requires registration.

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

- **FFmpeg 9.0 or newer** is recommended for all features. Preset 1.2.0 was tested with FFmpeg 9.0.2. Setup warns about older versions but still allows installation.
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
