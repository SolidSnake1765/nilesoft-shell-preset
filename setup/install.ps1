# Installer for the Nilesoft Shell context menu preset. Started by Install.cmd.
# Установщик пресета контекстного меню для Nilesoft Shell. Запускается из Install.cmd.
#
#   1. finds the Nilesoft Shell folder (or asks for it);
#   2. backs up the current menu to <Nilesoft Shell>/backup/;
#   3. copies the preset (config/ru or config/en) and turns on the chosen theme;
#   4. finds ffmpeg, Everything and LosslessCut and writes their paths to imports/paths.nss;
#   5. checks which graphics card can encode video;
#   6. registers Nilesoft Shell and restarts Explorer.
# Dry run: -Target <folder> -NoRegister -Yes -NoElevate [-Lang ru|en] [-Theme <name>]

[CmdletBinding(PositionalBinding = $false)]
param(
    [string]$Target = '',     # Nilesoft Shell folder (where shell.exe is)
    [ValidateSet('', 'ru', 'en')][string]$Lang = '',   # menu language; empty = ask (default from Windows)
    [string]$Theme = '',      # menu theme (file name in imports/themes without .nss); empty = ask
    [switch]$NoProbe,       # skip executable probes and GPU cache writes
    [switch]$Offline,       # skip application discovery and probes
    [string]$Choices = '',  # selections passed to the elevated copy
    [switch]$Worker,          # internal, non-interactive elevated phase
    [switch]$NoRegister,      # do not register / restart Explorer
    [switch]$Yes,             # no questions: take the first found option
    [switch]$NoElevate        # do not ask for administrator rights
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot

# Installer messages follow the Windows language; the menu language is chosen below
$script:ru = ((Get-UICulture).TwoLetterISOLanguageName -eq 'ru')
if ($Lang) { $script:ru = ($Lang -eq 'ru') }
function T([string]$ru, [string]$en) { if ($script:ru) { return $ru } else { return $en } }
function Say([string]$text, [string]$color = 'Gray') { Write-Host $text -ForegroundColor $color }
function Done([int]$code = 0) {
    if (-not $Yes) { Write-Host ''; Read-Host (T 'Нажми Enter, чтобы закрыть окно' 'Press Enter to close this window') | Out-Null }
    exit $code
}

trap {
    if ($Worker) { exit 1 }
    Say $_.Exception.Message Red
    Done 1
}

# ---------- Administrator rights ----------
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if ($Worker -and (!$isAdmin -or !$Yes -or !$Choices -or !$Theme -or !$Target -or !$Lang)) { throw 'Invalid elevated setup arguments' }
if ($Offline) { $NoProbe = $true }
if ($isAdmin -or $Yes) { $NoProbe = $true }

if (!$Worker) { $Host.UI.RawUI.WindowTitle = T 'Установка пресета Nilesoft Shell' 'Nilesoft Shell preset setup' }
Say ''
Say (T '  Пресет контекстного меню для Nilesoft Shell' '  Context menu preset for Nilesoft Shell') Cyan
Say '  -------------------------------------------' Cyan

# ---------- Menu language ----------
if (-not $Lang) {
    $Lang = $(if ($script:ru) { 'ru' } else { 'en' })
    if (-not $Yes) {
        Say ''
        Say (T 'Язык меню:  [1] Русский   [2] English' 'Menu language:  [1] Русский   [2] English') Cyan
        $def = $(if ($Lang -eq 'ru') { '1' } else { '2' })
        $a = (Read-Host (T "Enter — $def" "Enter = $def")).Trim()
        if ($a -eq '1') { $Lang = 'ru' } elseif ($a -eq '2') { $Lang = 'en' }
    }
}
$ConfigDir = Join-Path (Join-Path $Root 'config') $Lang
if (-not (Test-Path -LiteralPath (Join-Path $ConfigDir 'shell.nss'))) {
    Say (T "Не найдены файлы пресета: $ConfigDir. Распакуй архив целиком." "Preset files not found: $ConfigDir. Extract the whole archive.") Red
    Done 1
}

# ---------- Menu theme ----------
# id, Russian name, English name, Russian description, English description
$themes = @(
    @('acrylic', 'Акрил', 'Acrylic', 'плотный акрил, тень, цвет акцента Windows', 'dense acrylic, shadow, Windows accent color'),
    @('modern', 'Modern', 'Modern', 'почти прозрачное, с размытием', 'almost transparent, with blur'),
    @('light', 'Светлая', 'Light', 'как меню Windows 11 в светлом режиме', 'like the Windows 11 menu in light mode'),
    @('neon', 'Неон', 'Neon', 'чёрный фон, бирюзовое свечение, малиновая подсветка', 'black background, cyan glow, magenta highlight'),
    @('dracula', 'Dracula', 'Dracula', 'палитра Dracula: фиолетовый, розовый, зелёный', 'Dracula palette: purple, pink, green'),
    @('nord', 'Nord', 'Nord', 'палитра Nord: серо-синий фон, голубые акценты', 'Nord palette: blue-gray background, frosty blue accents'),
    @('codec', 'Кодек', 'Codec', 'зелёный экран рации из Metal Gear Solid', 'the green Codec screen from Metal Gear Solid'),
    @('sunset', 'Закат', 'Sunset', 'градиент от фиолетового к оранжевому', 'purple to orange gradient'),
    @('macos', 'macOS', 'macOS', 'скруглённое, без значков', 'rounded, no icons'),
    @('glass', 'Бирюзовое стекло', 'Turquoise glass', 'чёрное стекло, бирюзовый текст', 'black glass, turquoise text'),
    @('fluent', 'Fluent', 'Fluent', 'градиент из цвета акцента Windows', 'gradient made of the Windows accent color')
)
$template = [IO.File]::ReadAllText((Join-Path $ConfigDir 'shell.nss'))
$required = @('imports/ffmpeg-run.ps1','imports/tools-run.ps1','imports/gallery.ps1','imports/compare.ps1','imports/scenes.ps1','imports/montage.ps1','imports/pano.ps1','imports/paths.nss')
$required += @($themes | ForEach-Object { "imports/themes/$($_[0]).nss" })
$required += @([regex]::Matches($template,"(?m)^import\s+'(imports/[^']+)'") | ForEach-Object { $_.Groups[1].Value })
if ($template -notmatch "(?m)^import\s+'imports/themes/[^']+\.nss'") { throw 'Invalid theme import' }
foreach ($relative in $required) {
    if ($relative -notmatch '^imports/(themes/)?[a-zA-Z0-9._-]+\.(nss|ps1)$') { throw "Invalid import $relative" }
    $item = Get-Item -LiteralPath (Join-Path $ConfigDir $relative) -ErrorAction Stop
    if ($item.PSIsContainer -or !$item.Length) { throw "Invalid package file $relative" }
}
function Get-ThemeName([string]$id) {
    foreach ($th in $themes) { if ($th[0] -eq $id) { return $(if ($Lang -eq 'ru') { $th[1] } else { $th[2] }) } }
    return $id
}
if ($Theme -and -not ($themes | Where-Object { $_[0] -eq $Theme })) {
    Say ((T 'Нет такой темы: ' 'No such theme: ') + $Theme + (T '. Есть: ' '. Available: ') + (($themes | ForEach-Object { $_[0] }) -join ', ')) Red
    Done 1
}

# ---------- Helpers ----------
function Get-SubDirs([string]$path) {
    try { return [IO.Directory]::GetDirectories($path) } catch { return @() }
}

# Link (winget puts links to programs into WinGet/Links) -> the real file
function Resolve-Link([string]$path) {
    try {
        $item = Get-Item -LiteralPath $path -Force
        if ($item.LinkType -and $item.Target) {
            $t = @($item.Target)[0]
            if (-not [IO.Path]::IsPathRooted($t)) { $t = Join-Path (Split-Path $path) $t }
            if (Test-Path -LiteralPath $t -PathType Leaf) { return (Resolve-Path -LiteralPath $t).Path }
        }
    } catch { }
    return $path
}

function Get-UninstallEntries {
    $base = 'SOFTWARE', 'Microsoft', 'Windows', 'CurrentVersion', 'Uninstall'
    $keys = @()
    foreach ($hive in 'HKLM:', 'HKCU:') { $keys += ($hive + [char]92 + ($base -join [char]92) + [char]92 + '*') }
    $keys += ('HKLM:' + [char]92 + 'SOFTWARE' + [char]92 + 'WOW6432Node' + [char]92 + (($base | Select-Object -Skip 1) -join [char]92) + [char]92 + '*')
    return @(Get-ItemProperty -Path $keys -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName })
}

# Looks for a program: PATH, running processes, installed programs, usual places and folders
# with a similar name on all drives (two levels deep). Returns paths to the exe.
function Find-Program([string[]]$Exe, [string]$Like, [string[]]$Known) {
    if ($Offline) { return @() }
    $hits = New-Object System.Collections.Generic.List[string]
    foreach ($e in $Exe) {
        foreach ($c in @(Get-Command $e -All -CommandType Application -ErrorAction SilentlyContinue)) { $hits.Add((Resolve-Link $c.Source)) }
    }
    foreach ($p in @(Get-Process -ErrorAction SilentlyContinue)) {
        try { if ($p.Path -and ($Exe -contains (Split-Path $p.Path -Leaf))) { $hits.Add($p.Path) } } catch { }
    }
    foreach ($u in (Get-UninstallEntries | Where-Object { $_.DisplayName -like $Like })) {
        if ($u.InstallLocation) { foreach ($e in $Exe) { $hits.Add((Join-Path $u.InstallLocation $e)) } }
        if ($u.DisplayIcon) {
            $icon = ($u.DisplayIcon -replace ',\s*-?\d+$', '').Trim('"', ' ')
            if ($Exe -contains (Split-Path $icon -Leaf)) { $hits.Add($icon) }
        }
    }
    foreach ($k in $Known) { $hits.Add($k) }

    # Drive scan: folders with a matching name on the first and second level
    $roots = @([IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq 'Fixed' -and $_.IsReady } | ForEach-Object { $_.RootDirectory.FullName })
    $roots += @('Downloads', 'Desktop', 'Documents' | ForEach-Object { Join-Path $env:USERPROFILE $_ })
    $skip = @('Windows', '$Recycle.Bin', 'System Volume Information')
    foreach ($r in $roots) {
        foreach ($d1 in (Get-SubDirs $r)) {
            if ($skip -contains (Split-Path $d1 -Leaf)) { continue }
            $dirs = @()
            if ((Split-Path $d1 -Leaf) -like $Like) { $dirs += $d1 }
            foreach ($d2 in (Get-SubDirs $d1)) { if ((Split-Path $d2 -Leaf) -like $Like) { $dirs += $d2 } }
            foreach ($d in $dirs) {
                # the folder, its subfolders and their subfolders (ffmpeg-x/bin/ffmpeg.exe)
                $level = @($d)
                for ($depth = 0; $depth -le 2; $depth++) {
                    $next = @()
                    foreach ($x in $level) {
                        foreach ($e in $Exe) { $hits.Add((Join-Path $x $e)) }
                        if ($depth -lt 2) { $next += Get-SubDirs $x }
                    }
                    $level = $next
                }
            }
        }
    }

    $seen = @{}
    $result = @()
    foreach ($h in $hits) {
        if (-not $h) { continue }
        try { if (-not (Test-Path -LiteralPath $h -PathType Leaf)) { continue } } catch { continue }
        try { $full = (Resolve-Path -LiteralPath $h).Path } catch { continue }
        if ($seen.ContainsKey($full.ToLowerInvariant())) { continue }
        $seen[$full.ToLowerInvariant()] = $true
        $result += $full
    }
    return $result
}

# Shows what was found and asks which one to use. Returns a path or ''.
function Select-Program([string]$Name, [string]$Why, [string[]]$Found, [scriptblock]$Check, [string]$HowToGet, [scriptblock]$Label = { param($p) $p }) {
    Say ''
    Say "== $Name — $Why" Cyan
    if ($Found.Count -eq 0) {
        Say (T '   Не найден. Укажи путь вручную или оставь автопоиск.' '   Not found. Enter a path or keep automatic detection.') Yellow
        Say "   $HowToGet" DarkGray
    } else {
        for ($i = 0; $i -lt $Found.Count; $i++) { Say ("   [{0}] {1}" -f ($i + 1), (& $Label $Found[$i])) White }
    }
    if ($Yes) { if ($Found.Count) { return $Found[0] } else { return '' } }
    while ($true) {
        if ($Found.Count) { $q = T '   Enter — вариант 1; номер — другой; свой путь; минус (-) — не использовать' '   Enter = option 1; a number = another one; or your own path; minus (-) = do not use' }
        else { $q = T '   Свой путь, если программа стоит в необычном месте; Enter — пропустить' '   Your own path if it is installed somewhere unusual; Enter = skip' }
        $a = (Read-Host $q).Trim().Trim('"')
        if ($a -eq '-') { if ($Name -eq 'Nilesoft Shell') { Done 1 }; return '-' }
        if ($a -eq '') { if ($Found.Count) { return $Found[0] } else { return '' } }
        $n = 0
        if ([int]::TryParse($a, [ref]$n) -and $n -ge 1 -and $n -le $Found.Count) { return $Found[$n - 1] }
        $ok = & $Check $a
        if ($ok) { return $ok }
        Say (T '   Не нашёл там программу, попробуй ещё раз.' '   The program is not there, try again.') Yellow
    }
}

# ---------- 1. Nilesoft Shell folder ----------
function Test-Nilesoft([string]$dir) { return ($dir -and (Test-Path -LiteralPath (Join-Path $dir 'shell.exe') -PathType Leaf)) }

# Read the effective COM registration in Explorer's registry view, including
# per-user overrides. A localized "(default)" property name is not required.
function Get-RegisteredShells {
    $view = if ([Environment]::Is64BitOperatingSystem) { 'Registry64' } else { 'Registry32' }
    $rootKey = [Microsoft.Win32.RegistryKey]::OpenBaseKey('ClassesRoot',$view)
    try {
        foreach ($n in 1..3) {
            $key = $rootKey.OpenSubKey("CLSID\{BAE3934B-8A6A-4BFB-81BD-3FC599A1BAF$n}\InprocServer32")
            if ($key) {
                try { $key.GetValue('') } finally { $key.Dispose() }
            }
        }
    } finally { $rootKey.Dispose() }
}
function Test-RegisteredShell {
    $expected = Join-Path $Target 'shell.dll'
    $entries = @(Get-RegisteredShells)
    if ($entries.Count -ne 3) { return $false }
    foreach ($dll in $entries) {
        if (!$dll -or $dll.Trim().Trim('"').Replace('/','\') -ne $expected) { return $false }
    }
    return $true
}
function Test-NewRegistrationLog([string]$path,[long]$offset) {
    # Never accept a success left over from an earlier install.
    if ($offset -lt 0) { return $false }
    try {
        $log = [IO.File]::Open($path,'Open','Read','ReadWrite,Delete')
        try {
            if ($log.Length -le $offset) { return $false }
            $log.Position = $offset
            $reader = [IO.StreamReader]::new($log,[Text.Encoding]::Unicode)
            try { $tail = $reader.ReadToEnd() } finally { $reader.Dispose() }
            return ($tail -match '(?im)\[info\] Register completed successfully\.\s*$' -and $tail -notmatch '(?i)\[(error|fatal)\]')
        } finally { $log.Dispose() }
    } catch { return $false }
}
function Invoke-Registration {
    foreach ($name in $fingerprints.Keys) {
        if ((Get-FileHash -LiteralPath (Join-Path $Target $name) -Algorithm SHA256).Hash -ne $fingerprints[$name]) { throw "Nilesoft file changed $name" }
    }
    $logPath = Join-Path $Target 'shell.log'
    $offset = 0L
    try {
        if (Test-Path -LiteralPath $logPath) { $offset = (Get-Item -LiteralPath $logPath).Length }
    } catch { $offset = -1L }
    $registration = [Diagnostics.Process]::Start($shellExe, '-register -treat -restart')
    $registration.WaitForExit()
    $code = $registration.ExitCode
    $registration.Dispose()
    for ($retry=0; $retry -lt 12; $retry++) {
        $matched = Test-RegisteredShell
        if ($matched -and ($code -eq 0 -or (Test-NewRegistrationLog $logPath $offset))) { return 0 }
        if ($retry -lt 11) { Start-Sleep -Milliseconds 250 }
    }
    if (!$matched) { return 21 }
    return 22
}


# Every Nilesoft Shell folder on this PC, installed and portable alike; the most reliable places go first
function Find-NilesoftDirs {
    $cands = @()
    # A registered Nilesoft (installed or portable) leaves the full path of its shell.dll in the registry
    try {
        foreach ($dll in Get-RegisteredShells) {
            if ($dll) { $cands += [IO.Path]::GetDirectoryName($dll.Trim().Trim('"')) }
        }
    } catch { }
    # The shell.dll Explorer has loaded right now
    try {
        foreach ($m in @((Get-Process explorer -ErrorAction SilentlyContinue).Modules)) {
            if ($m.ModuleName -eq 'shell.dll') { $cands += Split-Path $m.FileName }
        }
    } catch { }
    foreach ($u in (Get-UninstallEntries | Where-Object { $_.DisplayName -like 'Nilesoft Shell*' })) {
        if ($u.InstallLocation) { $cands += $u.InstallLocation }
        if ($u.DisplayIcon) { $cands += Split-Path (($u.DisplayIcon -replace ',\s*-?\d+$', '').Trim('"', ' ')) }
    }
    $cands += Join-Path $env:ProgramFiles 'Nilesoft Shell'
    $cands += Join-Path $env:USERPROFILE 'scoop/apps/nilesoft-shell/current'   # scoop install nilesoft-shell
    # A portable copy that is not registered yet: folders named like Nilesoft on all drives
    $cands += @(Find-Program -Exe 'shell.exe' -Like '*nilesoft*' -Known @() | ForEach-Object { Split-Path $_ })

    $seen = @{}
    $found = @()
    foreach ($c in $cands) {
        if (-not (Test-Nilesoft $c) -or -not (Test-Path -LiteralPath (Join-Path $c 'shell.dll'))) { continue }
        $full = (Resolve-Path -LiteralPath $c).Path.TrimEnd([char]92)
        if ($seen.ContainsKey($full.ToLowerInvariant())) { continue }
        $seen[$full.ToLowerInvariant()] = $true
        $found += $full
    }
    return $found
}

if ($Offline -and !$Target) { throw "Offline setup requires -Target" }
if (-not $Target) {
    $found = @(Find-NilesoftDirs)
    if ($found.Count -eq 1) { $Target = $found[0] }
    elseif ($found.Count -gt 1) {
        $Target = Select-Program 'Nilesoft Shell' (T 'куда поставить меню' 'where to put the menu') $found `
            { param($p) if (Test-Nilesoft $p) { return (Resolve-Path -LiteralPath $p).Path }; return '' } ''
    }
}
if (-not (Test-Nilesoft $Target)) {
    Say ''
    Say (T 'Не нашёл Nilesoft Shell.' 'Nilesoft Shell was not found.') Yellow
    Say (T 'Сначала поставь его: https://nilesoft.org/download — установщик, winget install Nilesoft.Shell' `
           'Get it first: https://nilesoft.org/download - the installer, winget install Nilesoft.Shell')
    Say (T 'или портативную версию (архив): распакуй в любую папку, регистрацию сделает этот установщик.' `
           'or the portable version (archive): extract it to any folder, this setup will register it.')
    Say (T 'Потом запусти Install.cmd ещё раз.' 'Then run Install.cmd again.')
    if (-not $Yes) {
        $a = (Read-Host (T 'Или вставь путь к папке, где лежит shell.exe (Enter — выйти)' 'Or paste the folder that contains shell.exe (Enter = exit)')).Trim().Trim('"')
        if (Test-Nilesoft $a) { $Target = $a }
    }
    if (-not (Test-Nilesoft $Target)) { Done 1 }
}
$Target = (Resolve-Path -LiteralPath $Target).Path
$shellExe = Join-Path $Target 'shell.exe'
$ver = (Get-Item -LiteralPath $shellExe).VersionInfo.FileVersion
Say ''
Say ("Nilesoft Shell: $Target (" + (T 'версия' 'version') + " $ver)") Green
try {
    if ([version]($ver -replace '[^0-9.].*$', '') -lt [version]'1.9.18') {
        Say (T 'Пресет сделан для версии 1.9.18. На более старой что-то может не работать — лучше обновить Nilesoft Shell.' `
               'The preset is made for version 1.9.18. Older versions may not support everything; please update Nilesoft Shell.') Yellow
    }
} catch { }

# ---------- Theme question ----------
if (-not $Theme) {
    $Theme = 'acrylic'
    $oldShell = Join-Path $Target 'shell.nss'
    if ((Test-Path -LiteralPath $oldShell) -and ((Get-Content -LiteralPath $oldShell -Raw) -match "(?m)^import\s+'imports/themes/([A-Za-z0-9_-]+)\.nss'") -and
        ($themes | Where-Object { $_[0] -eq $matches[1] })) {
        $Theme = $matches[1]   # reinstall: keep the theme picked before
    }
    if (-not $Yes) {
        Say ''
        Say (T 'Тема меню (картинки всех тем — в README):' 'Menu theme (pictures of every theme are in the README):') Cyan
        for ($i = 0; $i -lt $themes.Count; $i++) {
            $th = $themes[$i]
            $name = $(if ($Lang -eq 'ru') { $th[1] } else { $th[2] })
            $desc = $(if ($script:ru) { $th[3] } else { $th[4] })
            Say ('  [{0,2}] {1,-17} {2}' -f ($i + 1), $name, $desc)
        }
        Say (T '  Сменить тему можно и потом: Shift + правый клик по панели задач → Nilesoft Shell → Тема' `
               '  You can change it later too: Shift + right-click the taskbar > Nilesoft Shell > Theme') DarkGray
        $def = 1 + [array]::IndexOf(@($themes | ForEach-Object { $_[0] }), $Theme)
        $a = (Read-Host (T "Enter — $def ($(Get-ThemeName $Theme))" "Enter = $def ($(Get-ThemeName $Theme))")).Trim()
        $n = 0
        if ([int]::TryParse($a, [ref]$n) -and $n -ge 1 -and $n -le $themes.Count) { $Theme = $themes[$n - 1][0] }
    }
}

if (!$Choices) {
    # ---------- Program selection before elevation ----------
    $local = Join-Path $env:USERPROFILE 'AppData/Local'
    $progX86 = ${env:ProgramFiles(x86)}

    # ffmpeg needs a folder where ffmpeg.exe and ffprobe.exe are next to each other
    $ffFound = @(Find-Program -Exe 'ffmpeg.exe' -Like '*ffmpeg*' -Known @(
            (Join-Path $env:ProgramFiles 'ffmpeg/bin/ffmpeg.exe'), 'C:/ffmpeg/bin/ffmpeg.exe') |
        Where-Object { Test-Path -LiteralPath (Join-Path (Split-Path $_) 'ffprobe.exe') -PathType Leaf } | ForEach-Object { Split-Path $_ })
    # Probe only the selected build in the unelevated process.
    function Get-FFmpegVersion([string]$dir) {
        try {
            $line = "$(& (Join-Path $dir 'ffmpeg.exe') -hide_banner -version 2>$null | Select-Object -First 1)"
            if ($line -match 'version\s+n?(\d+(\.\d+)*)') { return [version]($matches[1] + $(if ($matches[1] -notmatch '\.') { '.0' })) }
        } catch { }
        return [version]'0.0'
    }
    $ffCheck = {
        param($p)
        foreach ($d in @($p, (Split-Path $p), (Join-Path $p 'bin'))) {
            if ($d -and (Test-Path -LiteralPath (Join-Path $d 'ffmpeg.exe') -PathType Leaf) -and (Test-Path -LiteralPath (Join-Path $d 'ffprobe.exe') -PathType Leaf)) { return (Resolve-Path -LiteralPath $d).Path }
        }
        return ''
    }
    $ff = Select-Program 'FFmpeg' (T 'меню FFmpeg (видео, звук, картинки)' 'FFmpeg menu (video, audio, images)') $ffFound $ffCheck `
        (T 'Скачать: https://www.gyan.dev/ffmpeg/builds/ или: winget install Gyan.FFmpeg' 'Get it: https://www.gyan.dev/ffmpeg/builds/ or: winget install Gyan.FFmpeg')
    if ($ff -and $ff -ne '-' -and !$NoProbe) {
        # Version 9.0+ and a GPL build (with x264/x265) are needed
        $v = Get-FFmpegVersion $ff
        if ($v -gt [version]'0.0' -and $v -lt [version]'9.0') {
            Say (T "   Внимание: FFmpeg $v старый. Для всех функций рекомендуется 9.0 или новее." `
                   "   Warning: FFmpeg $v is old. Version 9.0 or newer is recommended for all features.") Yellow
        }
        $encoders = "$(& (Join-Path $ff 'ffmpeg.exe') -hide_banner -encoders 2>$null)"
        if ($encoders -notmatch 'libx264' -or $encoders -notmatch 'libx265') {
            Say (T '   Внимание: в этой сборке нет x264/x265 (сборка LGPL). Возьми сборку с gyan.dev (essentials или full).' `
                   '   Warning: this build has no x264/x265 (an LGPL build). Use a build from gyan.dev (essentials or full).') Yellow
        }
    }

    $evFound = @(Find-Program -Exe 'Everything.exe', 'Everything64.exe' -Like '*everything*' -Known @(
        (Join-Path $env:ProgramFiles 'Everything/Everything.exe'),
        (Join-Path $env:ProgramFiles 'Everything 1.5a/Everything64.exe'),
        $(if ($progX86) { Join-Path $progX86 'Everything/Everything.exe' })))
    $exeCheck = { param($p) if ($p -and (Test-Path -LiteralPath $p -PathType Leaf) -and $p -like '*.exe') { return (Resolve-Path -LiteralPath $p).Path }; return '' }
    $ev = Select-Program 'Everything' (T 'меню «Найти в Everything»' '"Find in Everything" menu') $evFound $exeCheck `
        (T 'Скачать: https://www.voidtools.com/ или: winget install voidtools.Everything' 'Get it: https://www.voidtools.com/ or: winget install voidtools.Everything')

    $lcFound = @(Find-Program -Exe 'LosslessCut.exe' -Like '*losslesscut*' -Known @(
        (Join-Path $env:ProgramFiles 'LosslessCut/LosslessCut.exe'),
        (Join-Path $local 'Programs/LosslessCut/LosslessCut.exe')))
    $lc = Select-Program 'LosslessCut' (T 'пункт «Открыть в LosslessCut»' '"Open in LosslessCut" item') $lcFound $exeCheck `
        (T 'Скачать: https://github.com/mifi/lossless-cut/releases (архив для Windows, распаковать куда угодно)' 'Get it: https://github.com/mifi/lossless-cut/releases (Windows archive, extract anywhere)')

    foreach ($selected in @($ff,$ev,$lc)) {
        if ($selected -match "['\r\n]") { throw (T 'Недопустимый путь к программе' 'Invalid program path') }
    }
    # ---------- 5. Graphics card for video encoding ----------
    $gpu = ''
    if ($ff -and $ff -ne '-' -and !$NoProbe) {
        Say ''
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $ConfigDir 'imports/ffmpeg-run.ps1') -FFmpeg (Join-Path $ff 'ffmpeg.exe') -Preset gpu-detect -NoPause
        if ($LASTEXITCODE -ne 0) { throw 'GPU probe failed' }
        $gpu = (Get-ItemProperty -Path 'HKCU:/Software/Nilesoft-FFmpeg-menu' -ErrorAction SilentlyContinue).GpuEnc

    }

} else {
    $settings = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($Choices)) | ConvertFrom-Json
    $ff = $settings.ff
    $ev = $settings.ev
    $lc = $settings.lc
    $gpu = $settings.gpu
}
foreach ($selected in @($ff,$ev,$lc)) {
    if ($selected -match "['\r\n]") { throw 'Invalid path' }
}
function Install-Menu {
    $imports = Join-Path $Target 'imports'
    $oldCfg = Join-Path $Target 'shell.nss'
    if ((Test-Path -LiteralPath $oldCfg) -or (Test-Path -LiteralPath $imports)) {
        New-Item -ItemType Directory -Path $bk | Out-Null
        if (Test-Path -LiteralPath $oldCfg) { Copy-Item -LiteralPath $oldCfg -Destination $bk -Force }
        if (Test-Path -LiteralPath $imports) { Copy-Item -LiteralPath $imports -Destination $bk -Recurse -Force }
    }
    $changed = @()
    try {
        foreach ($relative in @($required | Sort-Object -Unique) + @('shell.nss')) {
            $dst = Join-Path $Target $relative
            [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dst))
            if ([IO.Directory]::Exists($dst)) { throw "Directory in place of file $dst" }
            $changed += $relative
            Copy-Item -LiteralPath (Join-Path $ConfigDir $relative) -Destination $dst -Force
            Unblock-File -LiteralPath $dst -ErrorAction SilentlyContinue
        }
        $changed += 'imports/theme.nss'
        $legacy = Join-Path $imports 'theme.nss'
        if ([IO.File]::Exists($legacy)) { Remove-Item -LiteralPath $legacy -Force }
        $text = [regex]::Replace($template, "(?m)^import\s+'imports/themes/[^']+\.nss'", "import 'imports/themes/$Theme.nss'")
        [IO.File]::WriteAllText($oldCfg,$text,(New-Object Text.UTF8Encoding($false)))
        # Write the paths to imports/paths.nss
        $pathsFile = Join-Path $imports 'paths.nss'
        $text = [IO.File]::ReadAllText($pathsFile)
        foreach ($pair in @(@('ff_bin_user', $ff), @('ev_exe_user', $ev), @('lc_exe_user', $lc))) {
            $name, $value = $pair
            $text = [regex]::Replace($text, '(?m)^(\$' + $name + " = )'[^']*'", { param($m) $m.Groups[1].Value + "'" + $value + "'" })
        }
        [IO.File]::WriteAllText($pathsFile, $text, (New-Object Text.UTF8Encoding $false))

    } catch {
        $failure = $_
        foreach ($relative in $changed) {
            $dst = Join-Path $Target $relative
            $old = Join-Path $bk $relative
            if ([IO.File]::Exists($old)) { Copy-Item -LiteralPath $old -Destination $dst -Force -ErrorAction Continue }
            elseif ([IO.File]::Exists($dst)) { Remove-Item -LiteralPath $dst -Force -ErrorAction Continue }
        }
        throw $failure
    }
}

# Ask once in the original console. The elevated worker cannot read stdin.
$elevate = !$isAdmin -and !$NoElevate
$skipByChoice = $false
if (!$NoRegister -and !$Yes) {
    Say ''
    do {
        $answer = (Read-Host (T 'Зарегистрировать Nilesoft Shell и перезапустить Проводник после установки? [Д/н]' 'Register Nilesoft Shell and restart Explorer after setup? [Y/n]')).Trim()
    } until ($answer -match '^(|д|да|y|yes|н|нет|n|no)$')
    if ($answer -match '^(н|нет|n|no)$') { $NoRegister = $true; $skipByChoice = $true }
}

if (!$NoRegister) {
    # Fingerprints of the portable 1.9.18 pair used to test this preset.
    $knownFiles = @{
        'shell.exe' = '548FB2007054B9CF5E90D407C366F048E041F606A023F552D0C99D20FF3FA7A6'
        'shell.dll' = '6DF6D0B9EE39F941EF064AB4054AB7E5BB2C279BFF79C7486322F8E682B06F4D'
    }
    $confirmBuild = $false
    $fingerprints = @{}
    foreach ($name in 'shell.exe','shell.dll') {
        $binary = Get-Item -LiteralPath (Join-Path $Target $name)
        if ($binary.VersionInfo.CompanyName -ne 'Nilesoft' -or $binary.VersionInfo.OriginalFilename -ne $name) { throw "Unexpected Nilesoft file $name" }
        $fingerprints[$name] = (Get-FileHash -LiteralPath $binary.FullName -Algorithm SHA256).Hash
        if ($fingerprints[$name] -eq $knownFiles[$name]) { continue }
        $signature = Get-AuthenticodeSignature -LiteralPath $binary.FullName
        if ($signature.Status -notin @('Valid','NotSigned')) { throw "Invalid signature $name" }
        if ($signature.Status -eq 'NotSigned' -or $signature.SignerCertificate.Subject -notmatch 'Nilesoft') { $confirmBuild = $true }
    }
    if ($Worker) {
        foreach ($name in $fingerprints.Keys) {
            if ($fingerprints[$name] -ne $settings.hashes.$name) { throw "Nilesoft file changed $name" }
        }
    } elseif ($confirmBuild) {
        Say (T "Проверь источник файлов Nilesoft в $Target. Эта сборка не распознана." "Check the source of the Nilesoft files in $Target. This build is unrecognized.") Yellow
        if ($Yes -or (Read-Host (T 'Доверяешь этой сборке? [д/Н]' 'Trust this build? [y/N]')) -notmatch '^(д|да|y|yes)$') { Done 1 }
    }
}

$backupName = 'before-preset-' + (Get-Date -Format 'yyyy-MM-dd_HH-mm-ss') + '-' + [guid]::NewGuid().ToString('N').Substring(0,8)
if ($Worker) {
    if ($settings.backup -notmatch '^before-preset-\d{4}-\d\d-\d\d_\d\d-\d\d-\d\d-[a-f0-9]{8}$') { throw 'Invalid backup name' }
    $backupName = $settings.backup
}
$bk = Join-Path (Join-Path $Target 'backup') $backupName
$result = 0
if ($elevate) {
    $payload = @{ff=$ff;ev=$ev;lc=$lc;gpu=$gpu;backup=$backupName;hashes=$fingerprints} | ConvertTo-Json -Compress
    $encoded = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($payload))
    $argLine = '-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' + $PSCommandPath + '" -Target "' + ($Target.TrimEnd([char]92) + '\.') + '" -Lang ' + $Lang + ' -Theme ' + $Theme + ' -Choices ' + $encoded + ' -Worker -Yes'
    if ($NoRegister) { $argLine += ' -NoRegister' }
    if ($Offline) { $argLine += ' -Offline' }
    Say (T 'Подтверди запрос Windows. Дождись результата в этом окне.' 'Approve the Windows prompt and wait for the result in this window.') Cyan
    try {
        $launch = New-Object Diagnostics.ProcessStartInfo
        $launch.FileName = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
        $launch.Arguments = $argLine
        $launch.UseShellExecute = $true
        $launch.Verb = 'runas'
        $launch.WindowStyle = 'Hidden'
        $child = [Diagnostics.Process]::Start($launch)
        # Keep the original process handle and wait only for the worker.
        $child.WaitForExit()
        $result = $child.ExitCode
        $child.Dispose()
    } catch {
        Say ((T 'Не удалось получить права администратора. ' 'Could not obtain administrator rights. ') + $_.Exception.Message) Red
        Done 1
    }
    if ($result -notin 0,21,22,23) {
        Say (T 'Не удалось завершить установку. Проверь доступ к папке и целостность файлов. Для подробностей запусти Install.cmd от имени администратора.' 'Setup failed. Check folder permissions and package files. Run Install.cmd as administrator for details.') Red
        Done 1
    }
} else {
    Install-Menu
    if (!$NoRegister) {
        try { $result = Invoke-Registration }
        catch {
            if (!$Worker) { Say $_.Exception.Message Red }
            $result = 23
        }
    }
    if ($Worker) { exit $result }
}
if (Test-Path -LiteralPath $bk) { Say ((T 'Старое меню сохранено в: ' 'Your old menu is saved to: ') + $bk) Green }

Say ((T 'Тема: ' 'Theme: ') + (Get-ThemeName $Theme)) Green
if (!$ff -or !$lc -or !$ev) {
    Say (T 'Пустые пути включают автопоиск при открытии меню.' 'Empty paths enable automatic detection when the menu opens.') DarkGray
}

# ---------- Summary ----------
$appPaths = 'HKLM:' + [char]92 + 'SOFTWARE' + [char]92 + 'Microsoft' + [char]92 + 'Windows' + [char]92 + 'CurrentVersion' + [char]92 + 'App Paths' + [char]92 + 'WinRAR.exe'
$rar = (Get-ItemProperty -LiteralPath $appPaths -ErrorAction SilentlyContinue).'(default)'
if (-not $rar) { $rar = Join-Path (Join-Path $env:ProgramFiles 'WinRAR') 'WinRAR.exe' }
$hasRar = Test-Path -LiteralPath $rar -PathType Leaf
$gpuNames = @{ 'nvenc' = 'NVIDIA NVENC'; 'amf' = 'AMD AMF'; 'qsv' = 'Intel Quick Sync' }

Say ''
Say (T 'Что будет в меню:' 'What the menu will have:') Cyan
function Line([string]$what, [bool]$on, [string]$off) {
    if ($on) { Say "   + $what" Green } else { Say "   - $what — $off" DarkYellow }
}
foreach ($entry in @(@('FFmpeg',$ff),@('Everything',$ev),@('LosslessCut',$lc))) {
    $label,$path = $entry
    if ($path -eq '-') { Say "   - $label" DarkYellow }
    elseif (!$path) { Say ("   $label — " + (T 'автопоиск' 'automatic detection')) DarkGray }
    else { Say "   + $label — $path" Green }
}
Line 'WinRAR' $hasRar (T 'скрыто: WinRAR не установлен' 'hidden: WinRAR is not installed')
if ($ff -and $ff -ne '-' -and $gpu) {
    if ($gpu -eq 'none') { $gpu = '' }
    Line ((T 'Кодирование на видеокарте' 'Encoding on the graphics card') + $(if ($gpu) { ' (' + $gpuNames[$gpu] + ')' })) ([bool]$gpu) `
        (T 'скрыто: видеокарта не умеет кодировать видео, всё делает процессор' 'hidden: no graphics card that can encode video, the CPU does everything')
    if ($gpu) { Say (T '     Включается в меню: FFmpeg → Настройки → Кодировать видео на видеокарте' '     Turn it on in the menu: FFmpeg > Settings > Encode video on the graphics card') DarkGray }
}
Say (T '   + Инструменты, Управление файлами, Терминал, Перейти, Питание, Диски — работают без других программ' `
       '   + Tools, File manage, Terminal, Go to, Power, Drives — work without other programs') Green
Say (T '   Пути к программам можно поменять потом в файле imports/paths.nss' '   Program paths can be changed later in imports/paths.nss') DarkGray

Say ''
if ($NoRegister) {
    if ($skipByChoice) {
        Say (T 'Файлы установлены. Регистрация пропущена. При первой установке зарегистрируй Nilesoft Shell вручную.' 'Files installed. Registration skipped. A first installation requires manual registration.') Yellow
    } else { Say (T 'Регистрация пропущена (-NoRegister).' 'Registration skipped (-NoRegister).') DarkGray }
} elseif ($result) {
    $reason = switch ($result) {
        21 { T 'Записи Windows не подтверждают регистрацию выбранной shell.dll.' 'Windows registration does not match the selected shell.dll.' }
        22 { T 'Путь к shell.dll совпадает, но Nilesoft вернул ошибку без нового подтверждения в журнале.' 'The shell.dll path matches, but Nilesoft returned an error without a new success entry in the log.' }
        default { T 'При регистрации произошла ошибка.' 'An error occurred during registration.' }
    }
    Say ((T 'Файлы установлены. ' 'Files installed. ') + $reason) Yellow
    Say ((T 'Проверь журнал: ' 'Check the log: ') + (Join-Path $Target 'shell.log')) Yellow
    Done 1
} else {
    Say (T 'Готово! Кликни правой кнопкой по любому файлу.' 'Done! Right-click any file.') Green
}
Done 0
