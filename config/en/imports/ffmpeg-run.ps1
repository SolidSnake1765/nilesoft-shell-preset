# Runs ffmpeg for the FFmpeg menu items in Nilesoft Shell (imports/ffmpeg.nss).
#
# Settings live in the registry (menu items toggle them):
#   Mode    = copy | replace — copy next to the source / replace (the source goes to the Recycle Bin)
#   OutDir  = here | sub     — copies go next to the source or into the ‹FFmpeg› subfolder
#   Encoder = cpu  | gpu     — video is encoded by the CPU (x264) or the graphics card (NVIDIA, AMD or Intel)
#   GpuEnc  = nvenc | amf | qsv | none — which graphics card encoder works (detected automatically)
#   Window  = auto | wait    — close the window after success or always wait for Enter
# The source is touched only after a successful run. Operations that make something new
# from a file (GIF, audio, frames, 9:16, joining) always create a new file.
#
# Example: powershell -File ffmpeg-run.ps1 -FFmpeg <path to ffmpeg.exe> -Preset louder -Value 6 <files...>

# PositionalBinding off: otherwise the first file would land in -Value when it is omitted
[CmdletBinding(PositionalBinding = $false)]
param(
    [Parameter(Mandatory = $true)][string]$FFmpeg,
    [Parameter(Mandatory = $true)][string]$Preset,
    [string]$Value = '',
    [string]$TracksChoice = '',
    [switch]$NoPause,   # for tests: do not wait at the end
    [double]$TestCancelAfter = 0,   # for tests: act as if Esc was pressed after N seconds
    [Parameter(ValueFromRemainingArguments = $true)][string[]]$Files
)

$runId = [guid]::NewGuid().ToString('N')
$script:owned = @{}
function New-Output([string]$dest) {
    $dir = [IO.Path]::GetDirectoryName($dest)
    $tmp = Join-Path $dir ('.nss-' + [guid]::NewGuid().ToString('N') + [IO.Path]::GetExtension($dest))
    $script:owned[$tmp] = $dest
    return $tmp
}
function Publish-Output([string]$tmp) {
    $dest = $script:owned[$tmp]
    [IO.File]::Move($tmp,$dest)
    $script:owned.Remove($tmp)
    $script:lastOutput = $dest
}
function Test-Output([string]$file, [string]$kind = '') {
    if (-not [IO.File]::Exists($file) -or ([IO.FileInfo]$file).Length -eq 0) { return $false }
    $options = @()
    if ($kind) { $options = @('-select_streams',$kind) }
    $packets = & $FFprobe -v error @options -read_intervals '%+#128' -show_entries packet=size -of csv=p=0 $file 2>$null
    if ($kind -and !($packets | Where-Object { $_ -match '^[1-9]' })) {
        $packets = & $FFprobe -v error @options -show_entries packet=size -of csv=p=0 $file 2>$null | Select-Object -First 1
        return [bool]($packets -match '^[1-9]')
    }
    return ($LASTEXITCODE -eq 0 -and [bool]($packets | Where-Object { $_ -match '^[1-9]' }))
}
$RegKey = 'HKCU:\Software\Nilesoft-FFmpeg-menu'
$cfg = Get-ItemProperty -Path $RegKey -ErrorAction SilentlyContinue
$replaceMode = ($cfg.Mode -eq 'replace' -and $Preset -notin @('av1','av1sample','afx','afxpreview','fx','fxpreview','sdr','sdrpreview','gallery','compare','scenes','montage','pano'))
$toSubfolder = ($cfg.OutDir -eq 'sub')
$alwaysWait = ($cfg.Window -eq 'wait')
$beepAtEnd = ($cfg.Beep -eq 'on')
$revealAtEnd = ($cfg.Reveal -eq 'on')
$script:cancelled = $false   # Esc / Q / Ctrl+C was pressed
$script:pickedTracks = $null   # track numbers for ‹Pick audio tracks› - asked once
$Host.UI.RawUI.WindowTitle = "FFmpeg: $Preset $Value"
[Console]::OutputEncoding = [Text.Encoding]::UTF8   # ffmpeg writes file names in UTF-8

$FFprobe = Join-Path (Split-Path $FFmpeg) 'ffprobe.exe'
# Working folder is TEMP: temporary filter files (stabilization, subtitles) use relative paths,
# because the colon in ‹C:› breaks filter options
# Set-Location is required: PowerShell starts programs from its own location, not from CurrentDirectory
Set-Location -LiteralPath $env:TEMP
[Environment]::CurrentDirectory = $env:TEMP
$inv = [Globalization.CultureInfo]::InvariantCulture
function Format-Num([double]$x) { return $x.ToString('0.######', $inv) }

# File duration in seconds (via ffprobe)
function Get-Duration([string]$path) {
    $s = & $FFprobe -v error -show_entries format=duration -of csv=p=0 $path 2>$null
    $d = 0.0
    if (-not [double]::TryParse("$s".Trim(), [Globalization.NumberStyles]::Float, $inv, [ref]$d)) { throw "Could not get the duration: $path" }
    return $d
}

# What is inside the file: video codec, pixel format and size, codec of the first audio track
function Get-StreamInfo([string]$path) {
    $mainIndex = Get-MainVideoIndex $path
    $info = @{ VCodec = ''; PixFmt = ''; W = 0; H = 0; ACodec = '' }
    foreach ($l in (& $FFprobe -v error -select_streams "$mainIndex" -show_entries stream=codec_name,pix_fmt,width,height -of default=nw=1 $path 2>$null)) {
        $k, $val = "$l".Split('=', 2)
        switch ($k) { 'codec_name' { $info.VCodec = $val } 'pix_fmt' { $info.PixFmt = $val } 'width' { $info.W = [int]$val } 'height' { $info.H = [int]$val } }
    }
    $info.ACodec = "$(& $FFprobe -v error -select_streams a:0 -show_entries stream=codec_name -of csv=p=0 $path 2>$null)".Trim()
    return $info
}

# ---------- Graphics card ----------
# Graphics card encoder: nvenc (NVIDIA), amf (AMD), qsv (Intel, including integrated graphics).
# Checked by encoding half a second of a test picture and remembered in the registry
# together with the ffmpeg path. ‹Settings > Check graphics card› checks again.
$gpuNames = @{ 'nvenc' = 'NVIDIA NVENC'; 'amf' = 'AMD AMF'; 'qsv' = 'Intel Quick Sync' }
function Test-Encoder([string]$enc) {
    & $FFmpeg -hide_banner -loglevel error -f lavfi -i 'testsrc2=s=640x360:d=0.3' -c:v $enc -f null - 2>$null | Out-Null
    return ($LASTEXITCODE -eq 0)
}
function Find-GpuEncoder([switch]$Force) {
    $c = Get-ItemProperty -Path $RegKey -ErrorAction SilentlyContinue
    if (-not $Force -and $c.GpuEnc -and $c.GpuFor -eq $FFmpeg) {
        return @{ Vendor = $(if ($c.GpuEnc -eq 'none') { '' } else { $c.GpuEnc }); Hevc = ($c.GpuHevc -eq '1') }
    }
    $found = @{ Vendor = ''; Hevc = $false }
    foreach ($v in 'nvenc', 'amf', 'qsv') {
        if (Test-Encoder "h264_$v") { $found = @{ Vendor = $v; Hevc = (Test-Encoder "hevc_$v") }; break }
    }
    if (-not (Test-Path $RegKey)) { New-Item -Path $RegKey -Force | Out-Null }
    Set-ItemProperty -Path $RegKey -Name GpuEnc -Value $(if ($found.Vendor) { $found.Vendor } else { 'none' })
    Set-ItemProperty -Path $RegKey -Name GpuHevc -Value $(if ($found.Hevc) { '1' } else { '0' })
    Set-ItemProperty -Path $RegKey -Name GpuFor -Value $FFmpeg
    return $found
}
$script:gpu = $null
function Get-Gpu { if ($null -eq $script:gpu) { $script:gpu = Find-GpuEncoder }; return $script:gpu }
# ‹On the graphics card› items without a suitable card: a clear message instead of an ffmpeg error
function Assert-Gpu([string]$codec) {
    $g = Get-Gpu
    if (-not $g.Vendor) { throw 'No graphics card that can encode video was found. Choose the ‹on the CPU› option.' }
    if ($codec -eq 'h265' -and -not $g.Hevc) { throw "$($gpuNames[$g.Vendor]) cannot encode H.265 on this graphics card. Choose H.264 or the CPU." }
}

# Graphics card encoder arguments. -Quality is on the NVENC CQ scale (lower = better),
# -Kbps — target bitrate (for ‹Fit into a size limit›), -Best = slowest, highest quality settings
function Get-GpuArgs([string]$codec, [int]$Quality = 0, [int]$Kbps = 0, [switch]$Best) {
    $g = Get-Gpu
    $enc = $(if ($codec -eq 'h265') { 'hevc_' } else { 'h264_' }) + $g.Vendor
    $pix = 'yuv420p'
    switch ($g.Vendor) {
        'nvenc' {
            $a = @('-c:v', $enc, '-preset', $(if ($Best -or $Kbps) { 'p7' } else { 'p5' }), '-tune', 'hq')
            if ($Kbps) { $a += @('-multipass', 'fullres', '-rc', 'vbr', '-b:v', "${Kbps}k", '-maxrate', "$($Kbps * 2)k", '-bufsize', "$($Kbps * 2)k") }
            else { $a += @('-rc', 'vbr', '-cq', "$Quality", '-b:v', '0') }
            if ($Best -or $Kbps) { $a += @('-spatial-aq', '1', '-temporal-aq', '1') }
            if ($Best -and $codec -eq 'h264') { $a += @('-profile:v', 'high') }
        }
        'amf' {
            $a = @('-c:v', $enc, '-quality', 'quality')
            if ($Kbps) { $a += @('-rc', 'vbr_peak', '-b:v', "${Kbps}k", '-maxrate', "$($Kbps * 2)k", '-bufsize', "$($Kbps * 2)k") }
            else {
                $q = $Quality - 1
                $a += @('-rc', 'cqp', '-qp_i', "$q", '-qp_p', "$($q + 2)")
                if ($codec -eq 'h264') { $a += @('-qp_b', "$($q + 4)") }
            }
        }
        'qsv' {
            $a = @('-c:v', $enc, '-preset', $(if ($Best) { 'veryslow' } else { 'slow' }))
            if ($Kbps) { $a += @('-b:v', "${Kbps}k", '-maxrate', "$($Kbps * 2)k", '-bufsize', "$($Kbps * 2)k") }
            else { $a += @('-global_quality', "$Quality") }
            $pix = 'nv12'   # Quick Sync accepts only nv12
        }
    }
    if ($codec -eq 'h265') { $a += @('-tag:v', 'hvc1') }
    return $a + @('-pix_fmt', $pix)
}
# The graphics card is enabled in the settings and found. H.265 also needs support for it, otherwise the CPU is used
function Use-Gpu([string]$codec = 'h264') {
    if ($cfg.Encoder -ne 'gpu') { return $false }
    $g = Get-Gpu
    return ([bool]$g.Vendor -and ($codec -ne 'h265' -or $g.Hevc))
}

# ‹Visually lossless› re-encoding: the difference from the original is invisible, the file is bigger than usual.
# The size is made even - H.264 in yuv420p cannot be encoded otherwise
$evenSize = 'scale=trunc(iw/2)*2:trunc(ih/2)*2'
$hqVideo = @{
    'h264'    = @('-vf', $evenSize, '-c:v', 'libx264', '-preset', 'slow', '-crf', '17', '-profile:v', 'high', '-pix_fmt', 'yuv420p')
    'h265'    = @('-vf', $evenSize, '-c:v', 'libx265', '-preset', 'slow', '-crf', '18', '-tag:v', 'hvc1', '-pix_fmt', 'yuv420p')
}
$hqName = @{ 'h264' = 'H.264'; 'h264gpu' = 'H.264 GPU'; 'h265' = 'H.265'; 'h265gpu' = 'H.265 GPU' }

# MP4 without quality loss. auto: H.264 video is copied as is, only incompatible streams are re-encoded
function Get-HqJob($j, [string]$src) {
    $info = Get-StreamInfo $src
    $notes = @()
    $kind = $Value
    if ($Value -eq 'auto') {
        $ok264 = ($info.VCodec -eq 'h264') -and ($info.PixFmt -in @('yuv420p', 'yuvj420p')) -and ($info.W % 2 -eq 0) -and ($info.H % 2 -eq 0)
        if ($ok264) { $kind = 'copy' } elseif (Use-Gpu) { $kind = 'h264gpu' } else { $kind = 'h264' }
        $j.Suffix = '(MP4)'
    } else {
        $j.Suffix = "($($hqName[$Value]) HQ)"
    }
    if ($kind -eq 'copy') {
        $v = @('-c:v', 'copy')
        $notes += 'video is already H.264 - copied without re-encoding'
    } elseif ($kind -like '*gpu') {
        $codec = $kind.Substring(0, 4)
        Assert-Gpu $codec
        $v = @('-vf', $evenSize) + (Get-GpuArgs $codec -Quality $(if ($codec -eq 'h265') { 21 } else { 19 }) -Best)
        $notes += "video: $($info.VCodec) -> $($hqName[$kind]) ($($gpuNames[(Get-Gpu).Vendor])), visually lossless"
    } else {
        $v = $hqVideo[$kind]
        $notes += "video: $($info.VCodec) -> $($hqName[$kind]), visually lossless"
    }
    $a = @()
    $idx = 0
    foreach ($track in @(Get-Streams $src 'a')) {
        if ($track.codec_name -eq 'aac') { $a += @("-c:a:$idx",'copy') }
        else { $a += @("-c:a:$idx",'aac',"-b:a:$idx",'256k') }
        $idx++
    }
    $j.Args = @('-map', "0:$(Get-MainVideoIndex $src)", '-map', '0:a?') + $v + $a + @('-movflags', '+faststart')
    $j.Ext = 'mp4'
    $j.Note = $notes -join ' · '
    return $j
}

# Video encoding: quality on the x264 CRF scale (lower = better)
function Get-VideoArgs([int]$crf, [string]$speed = 'medium') {
    if (Use-Gpu) { return Get-GpuArgs 'h264' -Quality ($crf + 3) }
    return @('-c:v', 'libx264', '-preset', $speed, '-crf', "$crf", '-pix_fmt', 'yuv420p')
}
$mp4Audio = @('-c:a', 'aac', '-b:a', '192k', '-movflags', '+faststart')

# Audio codec for the file extension: so the format stays the same when audio is processed
function Get-AudioArgs([string]$ext) {
    switch ($ext) {
        'mp3'  { return @('-c:a', 'libmp3lame', '-q:a', '0') }
        'opus' { return @('-c:a', 'libopus', '-b:a', '160k') }
        'ogg'  { return @('-c:a', 'libvorbis', '-q:a', '6') }
        'oga'  { return @('-c:a', 'libvorbis', '-q:a', '6') }
        'webm' { return @('-c:a', 'libopus', '-b:a', '160k') }
        'flac' { return @('-c:a', 'flac') }
        'wav'  { return @('-c:a', 'pcm_s16le') }
        'aiff' { return @('-c:a', 'pcm_s16be') }
        'aif'  { return @('-c:a', 'pcm_s16be') }
        'wma'  { return @('-c:a', 'wmav2', '-b:a', '192k') }
        'avi'  { return @('-c:a', 'libmp3lame', '-b:a', '192k') }
        'ac3'  { return @('-c:a', 'ac3', '-b:a', '448k') }
        default { return @('-c:a', 'aac', '-b:a', '256k') }
    }
}

$videoExt = @('mp4', 'mkv', 'mov', 'avi', 'webm', 'm4v', 'ts', 'mts', 'm2ts', 'flv', 'wmv', 'mpg', 'mpeg', '3gp', 'vob', 'ogv')
$coverExt = @('mp3', 'm4a', 'flac')

# Arguments for audio changes: video picture is copied, music keeps its cover
# -Src: for a video with several audio tracks asks which ones to change; the others are copied as is.
# -Extra — audio encoding options (for example -ar 48000). For the result name: $script:soundNote (‹, tracks 1, 3›)
function Get-SoundJobArgs([string]$ext, [string[]]$filter, [string]$Src = '', [string[]]$Extra = @()) {
    $script:soundNote = ''
    if ($videoExt -contains $ext -or ($Preset -eq 'afx' -and $ext -eq 'mka')) {
        $tracks = @()
        if ($Src) {
            $tracks = @(Get-Streams $Src 'a')
            if ($tracks.Count -eq 0) { throw 'The video has no audio - nothing to change' }
        }
        if ($Src -and $tracks.Count -le 1 -and $script:pickedTracks.Count) { [void](Request-Tracks $Src $tracks '' '') }
        if ($tracks.Count -gt 1) {
            $keep = @(Request-Tracks $Src $tracks 'Only the picked tracks change, the others stay as they are. You can type ‹1 3› or ‹2-4›, Enter = all.' 'Which tracks to change (numbers)')
            foreach ($k in $keep) { if ($k -gt $tracks.Count) { throw "There is no track number $k" } }
            if ($keep.Count -lt $tracks.Count) {
                $a = @('-map', '0', '-c', 'copy')
                foreach ($k in $keep) {
                    $i = $k - 1
                    # audio options for this track only: -c:a -> -c:a:N, -ar -> -ar:a:N
                    $opts = @(Get-AudioArgs $ext) + $Extra
                    for ($o = 0; $o -lt $opts.Count - 1; $o += 2) {
                        $name = $opts[$o]
                        if ($name -like '*:a') { $name += ":$i" } else { $name += ":a:$i" }
                        $a += @($name, $opts[$o + 1])
                    }
                    $a += @("-filter:a:$i", ($filter -join ','))
                }
                if ($keep.Count -eq 1) { $script:soundNote = ", track $($keep[0])" } else { $script:soundNote = ", tracks $($keep -join ', ')" }
                return $a
            }
        }
        return @('-map', '0', '-c', 'copy') + (Get-AudioArgs $ext) + $Extra + @('-af') + $filter
    }
    if ($coverExt -contains $ext) {
        return @('-map', '0:a', '-map', '0:v?', '-c:v', 'copy') + (Get-AudioArgs $ext) + $Extra + @('-af') + $filter
    }
    return @('-map', '0:a') + (Get-AudioArgs $ext) + $Extra + @('-af') + $filter
}

# Quality settings for images
function Get-ImageArgs([string]$ext) {
    $a = @()
    if ($ext -ne 'gif') { $a += @('-frames:v', '1', '-update', '1') }
    switch ($ext) {
        'jpg'  { $a += @('-q:v', '2') }
        'jpeg' { $a += @('-q:v', '2') }
        'webp' { $a += @('-c:v', 'libwebp', '-quality', '90') }
        'avif' { $a += @('-c:v', 'libaom-av1', '-still-picture', '1', '-crf', '28', '-cpu-used', '6') }
    }
    return $a
}

$rotate = @{ 'right' = 'transpose=1'; 'left' = 'transpose=2'; '180' = 'transpose=1,transpose=1'; 'hflip' = 'hflip'; 'vflip' = 'vflip' }
$rotateName = @{ 'right' = 'rotated right'; 'left' = 'rotated left'; '180' = 'rotated 180'; 'hflip' = 'flipped horizontally'; 'vflip' = 'flipped vertically' }

$gif = @{
    '1' = @('small', 'fps=10,scale=320:-1:flags=lanczos,split[s0][s1];[s0]palettegen=max_colors=64:stats_mode=diff[p];[s1][p]paletteuse=dither=bayer:bayer_scale=3')
    '2' = @('medium', 'fps=12,scale=400:-1:flags=lanczos,split[s0][s1];[s0]palettegen=stats_mode=full[p];[s1][p]paletteuse=dither=bayer:bayer_scale=4')
    '3' = @('high quality', 'fps=15,scale=480:-1:flags=lanczos,split[s0][s1];[s0]palettegen=stats_mode=full:reserve_transparent=0[p];[s1][p]paletteuse=dither=floyd_steinberg')
}

# Audio to a separate file: format -> (extension, arguments)
$audioFormats = @{
    'mp3'    = @('mp3', @('-c:a', 'libmp3lame', '-b:a', '320k'))
    'mp3vbr' = @('mp3', @('-c:a', 'libmp3lame', '-q:a', '2'))
    'm4a'    = @('m4a', @('-c:a', 'aac', '-b:a', '256k'))
    'aac'    = @('aac', @('-c:a', 'aac', '-b:a', '256k'))
    'opus'   = @('opus', @('-c:a', 'libopus', '-b:a', '160k'))
    'ogg'    = @('ogg', @('-c:a', 'libvorbis', '-q:a', '6'))
    'flac'   = @('flac', @('-c:a', 'flac', '-compression_level', '8'))
    'wav'    = @('wav', @('-c:a', 'pcm_s16le'))
    'aiff'   = @('aiff', @('-c:a', 'pcm_s16be'))
    'mka'    = @('mka', @('-c:a', 'copy'))
}

# 9:16 for Shorts/TikTok: the video centered over a blurred, stretched copy
$vertical = '[0:v]split=2[bg][fg];[bg]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,boxblur=20:2[b];[fg]scale=1080:1920:force_original_aspect_ratio=decrease[f];[b][f]overlay=(W-w)/2:(H-h)/2,setsar=1[v]'

# 1:1 for Instagram and avatars: the video centered over a blurred copy
$square = $vertical.Replace('1080:1920', '1080:1080')

# Sample rate of the first audio track (for effects that change the pitch)
function Get-SampleRate([string]$src) {
    $sr = 0
    $s = @(Get-Streams $src 'a') | Select-Object -First 1
    if ($s -and "$($s.sample_rate)" -match '^[0-9]+$') { $sr = [int]$s.sample_rate }
    if ($sr -le 0) { $sr = 44100 }
    return $sr
}

$silence = 'silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.1,areverse,silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.1,areverse'

# ‹Settings > Check graphics card› and the installer: check again and show the result
# AV1 support is independent of H.264 and HEVC. Probe the actual encoder
# and pixel format once per batch, without changing the existing GPU cache.
$script:av1Cache = @{}
function Get-Av1Options([string]$encoder,[string]$profile,[bool]$tenBit) {
    $q = @{quality=24; balanced=30; compact=37}[$profile]
    $pix = if ($tenBit) { 'yuv420p10le' } else { 'yuv420p' }
    $options = @('-c:v',$encoder)
    switch ($encoder) {
        'libsvtav1' {
            $speed = @{quality=5; balanced=7; compact=6}[$profile]
            $options += @('-preset',"$speed",'-crf',"$q")
        }
        'libaom-av1' { $options += @('-cpu-used','6','-row-mt','1','-crf',"$q",'-b:v','0') }
        'av1_nvenc' { $options += @('-preset','p5','-rc','vbr','-cq',"$q",'-b:v','0') }
        'av1_amf' { $options += @('-quality','balanced','-rc','qvbr','-qvbr_quality_level',"$q") }
        'av1_qsv' { $options += @('-preset','medium','-global_quality',"$q") }
    }
    if ($encoder -like 'av1_*') { $pix = if ($tenBit) { 'p010le' } else { 'nv12' } }
    return $options + @('-pix_fmt',$pix)
}

function Find-Av1Encoder([string]$profile,[bool]$tenBit,[bool]$gpu) {
    $key = "$profile-$tenBit-$gpu"
    if ($script:av1Cache.ContainsKey($key)) { return $script:av1Cache[$key] }
    $candidates = if ($gpu) { 'av1_nvenc','av1_amf','av1_qsv' } else { 'libsvtav1','libaom-av1' }
    foreach ($encoder in $candidates) {
        $opts = Get-Av1Options $encoder $profile $tenBit
        & $FFmpeg -v error -nostdin -f lavfi -i 'testsrc2=s=640x360:r=10:d=0.2' @opts -f null - 2>$null | Out-Null
        if ($LASTEXITCODE -eq 0) {
            $script:av1Cache[$key]=$encoder
            return $encoder
        }
    }
    $script:av1Cache[$key]=''
    return ''
}

function Get-Av1Job($j,[string]$src,[switch]$CpuOnly) {
    if ($Value -notmatch '^(mp4|mkv|webm):(quality|balanced|compact)$') { throw 'Unknown AV1 profile' }
    $ext,$profile = $Matches[1],$Matches[2]
    $main = Get-MainVideoIndex $src
    if ($null -eq $main) { throw 'No video stream or image' }
    $info = Get-HdrInfo $src $main
    $s = $info.Stream
    if ($info.Side | Where-Object { $_.dv_profile -eq 5 }) { throw 'This Dolby Vision profile needs a compatible HDR10 or HLG base layer' }
    $hdr = $s.color_transfer -in 'smpte2084','arib-std-b67'
    $ten = $hdr -or $s.pix_fmt -match '(p|gray|gbr|xyz)(9|10|12|14|16)(le|be)$|^(p0|p2|p4)(10|12|16)'
    $encoder = ''
    if (!$CpuOnly -and $cfg.Encoder -eq 'gpu') { $encoder = Find-Av1Encoder $profile $ten $true }
    if (!$encoder) { $encoder = Find-Av1Encoder $profile $ten $false }
    if (!$encoder) { throw 'No AV1 encoder found. Install a full FFmpeg build with libsvtav1 or libaom-av1.' }
    $j.Av1Gpu = $encoder -like 'av1_*'
    $j.Av1Ten = $ten
    $j.Av1Transfer = if ($hdr) { $s.color_transfer } else { '' }
    $j.Replace = $false
    $j.Ext = $ext
    $j.Suffix = "(AV1 $profile)"
    $bits = if ($ten) { 10 } else { 8 }
    $j.Note = "$encoder / $bits bit / $profile"
    if (!$j.Av1Gpu -and $cfg.Encoder -eq 'gpu') { $j.Note += ' / CPU' }
    $j.InArgs = @('-xerror')
    $j.Args = @('-map',"0:$main",'-map','0:a?','-vf',$evenSize,'-fps_mode','passthrough') + (Get-Av1Options $encoder $profile $ten)
    if ($hdr) {
        $j.Args += @('-color_trc',$s.color_transfer)
        if ($s.color_primaries -and $s.color_primaries -ne 'unknown') { $j.Args += @('-color_primaries',$s.color_primaries) }
        if ($s.color_space -and $s.color_space -ne 'unknown') { $j.Args += @('-colorspace',$s.color_space) }
    }
    switch ($ext) {
        'mp4' { $j.Args += @('-tag:v','av01') + (Get-KeepAudioArgs $src) }
        'webm' { $j.Args += @('-c:a','libopus','-b:a','160k') }
        'mkv' {
            $j.Args += @('-map','0:s?','-map','0:t?','-c:a','copy','-c:s','copy','-c:t','copy')
            $subs = @(Get-Streams $src 's')
            for ($k=0; $k -lt $subs.Count; $k++) {
                if ($subs[$k].codec_name -eq 'mov_text') { $j.Args += @("-c:s:$k",'srt') }
            }
        }
    }
    if ($Preset -eq 'av1sample') {
        $j.Suffix = "(AV1 sample $profile)"
        $j.Args += @('-t','10')
    }
    return $j
}

function Assert-Av1Output($job,[string]$path,[string]$src) {
    $data = ((& $FFprobe -v error -select_streams 'V:0' -show_entries stream=codec_name,pix_fmt,color_transfer -of json $path 2>$null) -join '') | ConvertFrom-Json
    $v = $data.streams[0]
    if ($v.codec_name -ne 'av1' -or ($job.Av1Ten -and $v.pix_fmt -ne 'yuv420p10le') -or
        ($job.Av1Transfer -and $v.color_transfer -ne $job.Av1Transfer)) { throw 'Could not verify AV1 video properties' }
    if (@(Get-Streams $src 'a').Count -ne @(Get-Streams $path 'a').Count) { throw 'Some audio tracks are missing' }
    if ($job.Ext -eq 'mkv' -and @(Get-Streams $src 's').Count -ne @(Get-Streams $path 's').Count) { throw 'Some subtitle tracks are missing' }
}


if ($Preset -eq 'gpu-detect') {
    Write-Host 'Checking whether the graphics card can encode video...' -ForegroundColor Cyan
    $g = Find-GpuEncoder -Force
    $av1 = Find-Av1Encoder 'balanced' $false $true
    if ($av1) { Write-Host "AV1 (8 bit): $av1" -ForegroundColor Green }
    else { Write-Host 'AV1 hardware encoding is unavailable' -ForegroundColor Yellow }
    if ($g.Vendor) {
        Write-Host ("Found: {0} (H.264{1})" -f $gpuNames[$g.Vendor], $(if ($g.Hevc) { ' and H.265' } else { '' })) -ForegroundColor Green
        if ($cfg.Encoder -ne 'gpu') { Write-Host 'To encode on it, turn on ‹Settings > Encode video on the graphics card›.' }
    } else {
        Write-Host 'No graphics card for encoding was found - the CPU will encode everything.' -ForegroundColor Yellow
        Write-Host 'If you do have a graphics card, update its driver and check again.'
    }
    if (-not $NoPause) { Write-Host ''; Read-Host 'Press Enter to close' | Out-Null }
    exit 0
}

if ($Preset -notin @('gallery','compare','scenes','montage','pano')) {
    $encName = 'CPU'
    if ($Preset -in @('av1','av1sample')) { $encName = 'AV1' }
    elseif ($cfg.Encoder -eq 'gpu') {
        if (Use-Gpu) { $encName = 'graphics card (' + $gpuNames[(Get-Gpu).Vendor] + ')' }
        else { $encName = 'CPU (no graphics card for encoding found)' }
    }
    if ($replaceMode) { Write-Host "Mode: replace (sources go to the Recycle Bin) · video: $encName" -ForegroundColor Yellow }
    else { Write-Host "Mode: copy (sources stay untouched) · video: $encName" -ForegroundColor Cyan }
    if (-not [Console]::IsOutputRedirected -and $Preset -notin @('image', 'ico', 'gray', 'upscale', 'downscale', 'irotate', 'frame', 'sheet', 'spectrum', 'web', 'squarecrop', 'collage')) {
        Write-Host 'Esc or Q = cancel' -ForegroundColor DarkGray
    }
}

# Trim: the time is asked once for all files (or comes in -Value as ‹start~end›)

# ‹45›, ‹1:30›, ‹1:02:30›, ‹1:30.5› or ‹1:30,5› -> seconds; $null if written wrong
function ConvertTo-Seconds([string]$text) {
    $parts = $text.Trim().Replace(',', '.').Split(':')
    if ($parts.Count -gt 3) { return $null }
    $total = 0.0
    foreach ($p in $parts) {
        $x = 0.0
        if (-not [double]::TryParse($p, [Globalization.NumberStyles]::Float, $inv, [ref]$x) -or $x -lt 0) { return $null }
        $total = $total * 60 + $x
    }
    return $total
}

# Seconds -> ‹1:02:30.5› / ‹2:30›
function Format-Time([double]$s) {
    $t = [TimeSpan]::FromSeconds($s)
    $frac = ''
    if ($t.Milliseconds) { $frac = '.' + ([string]$t.Milliseconds).PadLeft(3, '0').TrimEnd('0') }
    if ($t.Hours -or $t.Days) { return ('{0}:{1:00}:{2:00}' -f [int][math]::Floor($t.TotalHours), $t.Minutes, $t.Seconds) + $frac }
    return ('{0}:{1:00}' -f $t.Minutes, $t.Seconds) + $frac
}

# Asks for a time until it is entered correctly. Empty = $null (from the start / to the end)
function Read-Time([string]$label, [double]$min, [double]$max, [bool]$maxAllowed) {
    while ($true) {
        $answer = Read-Host $label
        if (-not $answer.Trim()) { return $null }
        $s = ConvertTo-Seconds $answer
        if ($null -eq $s) { Write-Host '  Could not read the time. Write it like the examples: 45, 1:30 or 1:02:30' -ForegroundColor Red; continue }
        if ($s -le $min) { Write-Host "  Must be after $(Format-Time $min)" -ForegroundColor Red; continue }
        if ($s -gt $max -or ($s -eq $max -and -not $maxAllowed)) { Write-Host "  Must be before $(Format-Time $max) - that is the end of the file" -ForegroundColor Red; continue }
        return $s
    }
}

$trimIn = @()
if ($Preset -like 'trim*') {
    if ($Value -like '*~*') {
        $a, $b = $Value.Split('~')
        $trimStart = if ($a) { ConvertTo-Seconds $a } else { $null }
        $trimEnd = if ($b) { ConvertTo-Seconds $b } else { $null }
    } else {
        $dur = Get-Duration $Files[0]
        if ($Preset -eq 'trim') { Write-Host 'Trimming without re-encoding: instant, but the start moves to the nearest keyframe (usually 1-5 seconds earlier).' }
        else { Write-Host 'Exact trimming: cuts exactly at the given time, the video is re-encoded.' }
        Write-Host ''
        $durText = "File length: $(Format-Time $dur)"
        if ($Files.Count -gt 1) { $durText += "  (of the first of $($Files.Count); the time applies to all)" }
        Write-Host $durText -ForegroundColor Cyan
        Write-Host ''
        Write-Host 'How to write the time:'
        Write-Host '  45        — 45th second'
        Write-Host '  1:30      — 1 minute 30 seconds'
        Write-Host '  1:02:30   — 1 hour 2 minutes 30 seconds'
        Write-Host '  1:30.5    — fractions of a second are fine'
        Write-Host '  (empty)   - just press Enter: from the very start / to the very end'
        Write-Host ''
        $trimStart = Read-Time 'Keep from' -1 $dur $false
        $from = 0.0
        if ($null -ne $trimStart) { $from = $trimStart }
        $trimEnd = Read-Time 'Keep until' $from $dur $true
        $to = $dur
        if ($null -ne $trimEnd) { $to = $trimEnd }
        if ($null -eq $trimStart -and $null -eq $trimEnd) {
            Write-Host 'Nothing entered - nothing to trim.' -ForegroundColor Yellow
            if (-not $NoPause) { Read-Host 'Press Enter to close' }
            return
        }
        Write-Host ''
        Write-Host "Keeping $(Format-Time $from) to $(Format-Time $to) (length $(Format-Time ($to - $from)))" -ForegroundColor Green
    }
    if ($null -ne $trimStart) { $trimIn += @('-ss', (Format-Num $trimStart)) }
    if ($null -ne $trimEnd) { $trimIn += @('-to', (Format-Num $trimEnd)) }
}

# Operation description: InArgs = before -i, Args = after; Ext = result extension (empty = same as
# the source); Suffix = name suffix in copy mode; Replace = whether the source may be replaced;
# Pass1 — first pass arguments (for compressing to a size)
# Monochrome dot screens. Quantize RGB into a shared intensity bit and three color
# bits, then compare the shade with a spatial or animated threshold lattice.
function Get-DotScreen([string]$id) {
    $phase = '0'
    $row = '0'
    if ($id.EndsWith('2') -or $id -match '2[ab]$') { $row = 'mod(Y,2)' }
    $levels = 4
    if ($id -match '^t?8') { $levels = 8 }
    if ($id -match '^t?16') { $levels = 16 }
    # Fit the low (0/170) and high (85/255) RGB cubes by squared error.
    # Brown replaces dark yellow in the original IBM palette.
    $low = '4*gt(g(X,Y),85)+2*gt(r(X,Y),85)+gt(b(X,Y),85)'
    $high = '4*gt(g(X,Y),170)+2*gt(r(X,Y),170)+gt(b(X,Y),170)'
    $errorTerms = foreach ($c in 'r','g','b') {
        $v = "$c(X,Y)"
        "min($v^2,($v-170)^2)-min(($v-85)^2,($v-255)^2)"
    }
    $bright = 'gt(' + ($errorTerms -join '+') + ',0)'
    $brown = 'lt((r(X,Y)-170)^2+(g(X,Y)-85)^2+b(X,Y)^2,1024)'
    $code = "if($brown,6,if($bright,$high,$low))"
    if ($levels -eq 16) { $code = "if($brown,12,if($bright,2*($high)+1,2*($low)))" }
    if ($levels -eq 4) {
        $code = "floor(($code)/2)"
        if ($id.StartsWith('t')) {
            $test = 'gt(ld(0),mod(N+X+' + $row + ',3))'
        } elseif ($id.EndsWith('a')) {
            $test = 'if(eq(ld(0),3),1,if(eq(ld(0),0),0,mod(X+ld(0)+' + $row + ',2)))'
        } else {
            $test = 'gt(if(eq(ld(0),3),4,ld(0)),mod(3*X+2*' + $row + ',4))'
        }
    } else {
        if ($id.StartsWith('t')) { $phase = "mod(N,2)*$($levels/2)" }
        $stride = if ($levels -eq 16) { 7 } else { 5 }
        $test = "gt(ld(0),mod($stride*X+3*$row+$phase,$($levels-1)))"
    }
    return "format=gbrp,geq=g='st(0,$code);255*$test':r=0:b=0:i=nearest,extractplanes=g"
}

function Get-EffectJob($j, [string]$src, [string]$srcExt, [string]$id, $sample = $null, [int]$strength = -1) {
    $movie = $videoExt -contains $srcExt
    $preview = $Preset -eq 'fxpreview'
    $main = if ($sample) { 0 } else { Get-MainVideoIndex $src }
    if ($null -eq $main) { throw 'No video stream or image' }
    $temporal = $id -in @('t4x1','t4x2','t8x2','t16x2')
    if ($id -notmatch '^[a-z0-9]+$') { throw 'Unknown video effect' }
    if ($temporal -and !$movie) { throw 'Flickering dot screens require video' }
    $dots = $temporal -or $id -in @('4x1a','4x2a','4x1b','4x2b','8x2','16x2')
    # Nominal columns, scan spacing, beam width, saturation, phosphor decay.
    $color = @{
        cga    = @(320,6,0.55,1.35,0.75)
        ega    = @(640,4,0.44,1.20,0)
        pal    = @(576,4,1.05,1.08,0.75)
        vga    = @(1024,3,0.35,1.03,0)
        vga2   = @(640,5,0.60,1.16,0)
        fuzzy  = @(384,5,1.60,0.87,0)
        grille = @(960,3,0.38,1.13,0)
        arcade = @(384,5,0.65,1.60,0.7)
        dos    = @(320,4,0.33,1.27,0)
    }
    # Shadow / highlight endpoints in sRGB, scan or cell height, persistence.
    $mono = @{
        ibm   = @('03170c','64ff83',4,0.965)
        p7    = @('151811','d5ecff',3,0.98)
        apple = @('081a09','b3ff4a',6,0.75)
        trs   = @('101010','e5e5e5',5,0.7)
        amber = @('210b03','ffb638',5,0.5)
        paper = @('181817','fffce6',3,0.7)
        white = @('030509','edf6ff',4,0)
    }
    $panel = @{
        lcd     = @('252b45','b5c391',5,8)
        eld     = @('291609','ffca49',3,0)
        blue    = @('0c2885','c8f6ff',4,9)
        plasma  = @('270809','ff6034',4,0)
        lite    = @('394138','dbe3ba',4,5)
        backlit = @('232841','effaff',4,4)
        gameboy = @('0f380f','9bbc0f',6,3)
    }
    $crt = $color.ContainsKey($id) -or $mono.ContainsKey($id)
    $flat = $panel.ContainsKey($id)
    $f = @()
    $decay = 0
    $step = 4
    $mask = 'triad'
    if ($color.ContainsKey($id)) {
        $cols,$step,$sigma,$sat,$decay = $color[$id]
        if ($id -in @('pal','arcade')) { $mask = 'slot' }
        if ($id -eq 'grille') { $mask = 'grille' }
        $f += "scale='min(iw,$cols)':-2:flags=area"
        if ($id -in @('dos','cga','ega')) {
            $q = if ($id -eq 'ega') { 51 } else { 85 }
            $expr = "round(val/$q)*$q"
            $f += "format=gbrp,lutrgb=r='$expr':g='$expr':b='$expr'"
        }
        $f += "eq=saturation=$(Format-Num $sat):contrast=1.09:brightness=0.025"
        if ($id -eq 'pal') { $f += 'chromashift=cbh=3:crh=-2' }
    } elseif ($crt -or $flat) {
        if ($flat) {
            $lo,$hi,$step,$latency = $panel[$id]
            $cell = if ($id -eq 'blue') { 6 } else { $step }
            $gridWidth = if ($id -eq 'plasma') { 'min(640,iw/4)' } elseif ($id -eq 'gameboy') { 'min(160,iw/6)' } else { "iw/$cell" }
            $gridHeight = if ($id -eq 'plasma') { 'min(400,ih/4)' } elseif ($id -eq 'gameboy') { 'min(144,ih/6)' } else { "ih/$step" }
            $f += "scale='max(2,trunc($gridWidth))':'max(2,trunc($gridHeight))':flags=area"
            if ($id -eq 'lcd') { $f += 'negate' }
            if ($id -eq 'gameboy') { $f += "format=gray,lut=y='round(val/85)*85'" }
            if ($movie -and $latency) { $f += "tmix=frames=$latency" }
            if ($id -eq 'eld') { $decay = 0.93 }
            if ($id -eq 'plasma') { $decay = 0.5 }
        } else {
            $lo,$hi,$step,$decay = $mono[$id]
            $sigma = if ($id -eq 'trs') { 1.4 } else { 0.55 }
            $f += "scale='min(iw,640)':-2:flags=area"
        }
        if (!$flat) { $f += 'format=gray,format=gbrp' }
        $lut = foreach ($k in 0..2) {
            $low = [Convert]::ToInt32($lo.Substring(2*$k,2),16)
            $high = [Convert]::ToInt32($hi.Substring(2*$k,2),16)
            'rgb'[$k].ToString() + "='$low+val*($high-$low)/255'"
        }
        $tint = 'format=gray,format=gbrp,lutrgb=' + ($lut -join ':')
        if ($flat) { $f += $tint }
    } elseif ($dots) {
        $f += "scale='min(iw,640)':-2:flags=area"
        $f += Get-DotScreen $id
    } else {
        switch ($id) {
            # Cinema
            'teal' { $f += "eq=contrast=1.09:saturation=1.12,curves=r='0/0 0.24/0.13 0.68/0.76 1/1':g='0/0.055 0.4/0.43 1/0.99':b='0/0.11 0.32/0.39 0.72/0.59 1/0.92'" }
            'golden' { $f += "curves=r='0/0.04 0.45/0.59 1/1':g='0/0.01 0.5/0.54 1/0.98':b='0/0.06 0.5/0.38 1/0.82',vignette=PI/7" }
            'noir' { $f += "format=gray,curves=all='0/0 0.25/0.08 0.6/0.72 0.88/0.98 1/1',vignette=PI/4.5,noise=alls=5:allf=t+u" }
            'arctic' { $f += "eq=saturation=0.48:contrast=1.14,curves=r='0/0 0.5/0.39 1/0.91':g='0/0.025 0.5/0.51 1/0.98':b='0/0.09 0.5/0.59 1/1'" }
            'bleach' { $f += "format=gbrp,split[stock][silver];[silver]format=gray,format=gbrp[metal];[stock][metal]blend=all_mode=overlay:all_opacity=0.78,eq=saturation=0.53" }
            'matte' { $f += "eq=saturation=0.83,curves=r='0/0.16 0.5/0.58 1/0.98':g='0/0.12 0.5/0.53 1/0.95':b='0/0.2 0.5/0.46 1/0.88',noise=alls=5:allf=u+t" }
            'nightcity' { $f += "eq=contrast=1.14:saturation=1.32,colorbalance=rs=0.06:gs=-0.12:bs=0.21:rm=0.13:gm=-0.09:bm=0.13:rh=-0.16:gh=0.11:bh=0.13" }
            'bloom' { $f += "format=gbrp,split[scene][bright];[bright]curves=all='0/0 0.4/0.03 0.8/0.77 1/1',gblur=sigma=12,format=gbrp[glow];[scene][glow]blend=all_mode=screen:all_opacity=0.65" }
            # Art
            'pencil' { $f += "format=gray,split[lead][blur];[blur]gblur=sigma=4[soft];[lead][soft]blend=all_expr='clip(255*A/(B+1)-0.16*(255-A),0,255)',format=gbrp,lutrgb=b=val*0.93:g=val*0.98" }
            'water' { $f += "format=gbrp,bilateral=sigmaS=6:sigmaR=0.16:planes=7,eq=saturation=1.24:contrast=0.86:brightness=0.085,noise=alls=6:allf=u" }
            'comic' { $f += "format=gbrp,bilateral=sigmaS=3:sigmaR=0.1:planes=7,split[paint][outline];[paint]lutrgb=r='round(val/51)*51':g='round(val/51)*51':b='round(val/51)*51'[colors];[outline]format=gray,sobel=scale=1.8,negate,format=gbrp[ink];[colors][ink]blend=all_mode=multiply" }
            'poster' { $f += "format=gray,lut=y='round(val/51)*51',format=gbrp,curves=r='0/0.06 0.4/0.19 0.6/0.97 1/1':g='0/0.12 0.4/0.55 0.6/0.27 1/0.95':b='0/0.2 0.4/0.61 0.6/0.18 1/0.76'" }
            'cyanotype' { $f += "format=gray,curves=r='0/0.015 0.5/0.09 1/0.94':g='0/0.06 0.5/0.38 1/0.98':b='0/0.18 0.5/0.61 1/1'" }
            'neonink' { $f += "format=gbrp,sobel=planes=7:scale=1.7,split[edge][shine];[shine]gblur=sigma=3[lightmap];[edge][lightmap]blend=all_mode=screen,lutrgb=r=val*0.86:b=val*1.6" }
            'etch' { $f += "format=gray,geq=lum='if(gt(lum(X,Y),126+78*sin((X+Y)*1.12)+47*sin((X-Y)*1.08)),240,24)':i=nearest,format=gbrp,lutrgb=b=val*0.82:g=val*0.94" }
            'duo' { $f += "format=gray,format=gbrp,lutrgb=r='33+val*0.87':g='12+val*0.64':b='81+val*0.08'" }
            'pixel' { $f += "scale='max(2,iw/10)':'max(2,ih/10)':flags=area" }
            'film'  { $f += "hue=s=0.15,eq=contrast=1.13:brightness='0.022*sin(n*3)':eval=frame,colorbalance=rs=0.07:bs=-0.08:rm=0.09:bm=-0.12,noise=alls=15:allf=t+u,vignette=PI/4" }
            'cam90' { $f += "scale='min(iw,640)':-2:flags=area,eq=contrast=1.16:saturation=1.32,colorbalance=rm=0.055:bm=-0.06,unsharp=5:5:1.1,noise=alls=8:allf=t" }
            'vhs'   { $f += "scale='min(iw,480)':-2:flags=area,format=yuv444p,geq=lum='lum(X+1.6*sin(Y*0.17+N)+8*gt(Y,H*0.94)*sin(Y+N),Y)':cb='cb(X+4,Y)':cr='cr(X-3,Y)',gblur=sigma=1.1:sigmaV=0.3,noise=alls=18:allf=t+u" }
            'glitch'{ $f += "format=gbrp,rgbashift=rh=6:bh=-5,shufflepixels=mode=horizontal:w=19:h=8:seed=73:enable='lt(mod(n,17),2)',noise=alls=7:allf=t" }
            default { throw 'Unknown video effect' }
        }
    }
    if ($movie -and $decay) {
        if ($id -eq 'p7') {
            # Yellow-green long persistence under the fresh blue-white beam.
            $f += 'format=gbrp,lagfun=decay=0.98:planes=5,tmix=frames=5:planes=5'
        } else { $f += "format=gbrp,lagfun=decay=$(Format-Num $decay)" }
    }

    # Resolve display geometry once, including anamorphic and rotated sources.
    if ($sample) { $s = $sample } else {
        $meta = ((& $FFprobe -v error -select_streams $main -show_entries 'stream=width,height,sample_aspect_ratio:stream_side_data=rotation' -of json $src 2>$null) -join '') | ConvertFrom-Json
        $s = $meta.streams[0]
    }
    $w = [double]$s.width
    $h = [double]$s.height
    if ($w -lt 1 -or $h -lt 1) { throw 'No video stream or image' }
    if ($s.sample_aspect_ratio -match '^([1-9]\d*):([1-9]\d*)$') { $w *= [double]$Matches[1] / [double]$Matches[2] }
    if (@($s.side_data_list | Where-Object { [int]$_.rotation % 180 }).Count) { $w,$h = $h,$w }
    if ($movie) {
        $w = [int](2 * [math]::Max(1.0,[math]::Round($w/2)))
        $h = [int](2 * [math]::Max(1.0,[math]::Round($h/2)))
    } else {
        $w = [int][math]::Max(1.0,[math]::Round($w))
        $h = [int]$h
    }
    $ratio = switch ($cfg.FxAspect) { '43' { 4/3 } '169' { 16/9 } default { 0 } }
    $cw,$ch = $w,$h
    if ($ratio) {
        $unit = if ($cfg.FxAspect -eq '43') { 6 } else { 18 }
        $ch = [int]($unit * [math]::Ceiling([math]::Max([double]$h,$w/$ratio)/$unit))
        $cw = [int]($ch*$ratio)
    }
    if ([double]$cw*$ch -gt 67108864) { throw 'Frame too large for this effect' }
    $scale = "scale=$($w):$($h):flags="
    if (!$movie) { $f += 'format=gbrp' }
    $f += $scale + $(if ($flat -or $dots -or $id -in @('pixel','dos')) { 'neighbor' } else { 'bicubic' }) + ',setsar=1'
    if ($flat) {
        $f += "drawgrid=w=$($cell):h=$($step):t=1:c=black@0.31"
        if ($latency) { $f += 'noise=alls=6:allf=u' }
    }
    if ($crt) {
        $f += "gblur=sigma=$(Format-Num $sigma)"
        if ($color.ContainsKey($id)) {
            # Three procedural phosphor layouts. No external textures.
            $shift = switch ($mask) {
                'triad' { 'mod(floor(Y/2),2)' }
                'slot'  { 'mod(floor(Y/5),2)' }
                default { '0' }
            }
            $channels = foreach ($k in 0..2) {
                $c = 'rgb'[$k]
                "$c='$c(X,Y)*(0.86+0.4*eq(mod(X+$shift,3),$k))'"
            }
            $f += 'format=gbrp,geq=i=nearest:' + ($channels -join ':')
            if ($mask -eq 'slot') { $f += 'drawgrid=w=3:h=5:t=1:c=black@0.15' }
        }
        # The blurred bright layer spills over scan lines and adds halation.
        $f += "format=gbrp,split[beam][light];[light]gblur=sigma=3.4[halo];[beam]drawgrid=w=0:h=$($step):t=1:c=black@0.39,format=gbrp[lines];[lines][halo]blend=all_mode=screen:all_opacity=0.25,format=gbrp"
        $f += 'vignette=PI/6'
        if ($mono.ContainsKey($id)) {
            if ($id -eq 'p7' -and $movie) { $f += 'format=gbrp,lutrgb=r=val*0.86:g=val*0.96:b=val' }
            else { $f += $tint }
        }
    }
    if ($cfg.FxCurve -eq 'high' -or ($crt -and $cfg.FxCurve -ne 'off')) {
        $bend = if ($cfg.FxCurve -eq 'high') { '0.19' } else { '0.065' }
        $f += "lenscorrection=k1=$($bend):i=bilinear"
        if ($crt) {
            # A second curved aperture and a dark lip around the glass.
            $f += "drawbox=x=0:y=0:w=iw:h=ih:c=black@0.8:t=2,lenscorrection=k1=0.018:i=bilinear"
        }
    }
    $graph = $f -join ','
    if ($strength -lt 0) {
        $strength = if ($cfg.FxStrength -in @('25','50','75')) { [int]$cfg.FxStrength } else { 100 }
    }
    if ($strength -eq 0) {
        $graph = "$($scale)bicubic,setsar=1"
    } elseif ($strength -lt 100) {
        $mix = Format-Num ($strength / 100)
        $graph = "split[raw][work];[raw]$($scale)bicubic,setsar=1,format=gbrp[base];[work]$graph,format=gbrp[fx];[fx][base]blend=all_opacity=$mix"
    }
    if ($ratio) { $graph += ",format=gbrp,pad=$($cw):$($ch):(ow-iw)/2:(oh-ih)/2:black" }
    if ($sample) {
        $j.Graph = $graph
        $j.Base = "$($scale)bicubic,setsar=1,format=gbrp,pad=$($cw):$($ch):(ow-iw)/2:(oh-ih)/2:black"
        return $j
    }
    $j.Replace = $false
    $j.Suffix = "(FX $id)"
    $j.Args = @('-map',"0:$main",'-vf',$graph)
    if ($movie -and !$preview) {
        $quality = switch ($cfg.FxQuality) { 'fine' { 15 } 'fast' { 23 } default { 18 } }
        $speed = if ($cfg.FxQuality -eq 'fast') { 'veryfast' } else { 'medium' }
        $j.Ext = 'mp4'
        $j.Args += @('-map','0:a?') + (Get-VideoArgs $quality $speed) + (Get-KeepAudioArgs $src)
    } else {
        $j.Ext = 'png'
        if ($preview) {
            $j.Suffix = "(FX preview $id)"
            if ($movie) {
                $seek = [math]::Min(30.0,(Get-OutputDuration $src) * 0.3)
                if ($seek -gt 1) { $j.InArgs = @('-ss',(Format-Num ($seek-1))) }
                if ($seek -gt 0) {
                    $fps = Get-Fps $src
                    if ($fps -gt 0 -and $fps*$seek -ge 1) {
                        $j.Args += @('-ss',(Format-Num ([math]::Min($seek,1.0))))
                    }
                }
            }
        }
        $j.Args += @('-an','-frames:v','1','-update','1','-pix_fmt','rgb24')
    }
    return $j
}


# Inspect both container data and the first decoded frames (HEVC SEI).
function Get-HdrInfo([string]$path,[int]$index) {
    $fields = 'stream=color_range,color_space,color_transfer,color_primaries,pix_fmt:stream_side_data=side_data_type,dv_profile,max_content,max_luminance:frame_side_data=side_data_type,max_content,max_luminance'
    $json = (& $FFprobe -v error -select_streams $index -read_intervals '%+#4' -show_entries $fields -of json $path 2>$null) -join ''
    if (!$json -or $LASTEXITCODE) { throw 'Could not read color information' }
    $probe = $json | ConvertFrom-Json
    $s = $probe.streams[0]
    $side = @($s.side_data_list) + @($probe.frames | ForEach-Object { $_.side_data_list })
    return @{ Stream=$s; Side=$side }
}

function Get-SdrJob($j,[string]$src) {
    $main = Get-MainVideoIndex $src
    if ($null -eq $main) { throw 'No video stream or image' }
    $info = Get-HdrInfo $src $main
    $s = $info.Stream
    $trc = $s.color_transfer
    if ($info.Side | Where-Object { $_.dv_profile -eq 5 }) { throw 'This Dolby Vision profile needs a compatible HDR10 or HLG base layer' }
    if ($trc -notin 'smpte2084','arib-std-b67') { throw 'No PQ or HLG tag. Skipped to avoid distorting colors.' }
    $algo = switch ($Value) {
        'mobius'   { 'mobius:param=0.3' }
        'hable'    { 'hable' }
        'reinhard' { 'reinhard:param=0.5' }
        default { throw 'Unknown tone mapping mode' }
    }
    # Infer missing primaries and matrix only after checking the transfer function.
    $prim = switch ($s.color_primaries) {
        'bt709' { 'bt709' }
        'smpte432' { 'smpte432' }
        { !$_ -or $_ -in 'unknown','bt2020' } { 'bt2020' }
        default { throw 'Unsupported HDR color space' }
    }
    $matrix = switch ($s.color_space) {
        'bt709' { 'bt709' }
        'gbr' { 'gbr' }
        { !$_ -or $_ -in 'unknown','bt2020nc' } { 'bt2020nc' }
        default { throw 'Unsupported HDR color space' }
    }
    $range = if ($s.color_range -eq 'pc' -or $matrix -eq 'gbr') { 'full' } else { 'limited' }
    $peak = 1000.0
    if ($trc -eq 'smpte2084') {
        foreach ($entry in $info.Side) {
            if ($entry.max_content -gt 100 -and $entry.max_content -le 10000) { $peak=[double]$entry.max_content; break }
            if ($entry.max_luminance -match '^(\d+)/([1-9]\d*)$') {
                $nits = [double]$Matches[1]/[double]$Matches[2]
                if ($nits -gt 100 -and $nits -le 10000) { $peak=$nits }
            }
        }
    }
    $kind = if ($trc -eq 'smpte2084') { 'PQ' } else { 'HLG' }
    $j.Note = "$kind / $prim / $matrix / $(Format-Num $peak) nit -> SDR BT.709 / $Value"
    $j.Replace = $false
    $j.InArgs = @('-xerror')
    # Linear light, 100 nit reference white. Quantize only at the end.
    # Avoid highlight clipping from tonemap desaturation on linear RGB frames.
    $chain = @(
        "setparams=color_primaries=$($prim):color_trc=$($trc):colorspace=$($matrix):range=$range",
        'zscale=t=linear:npl=100','format=gbrpf32le','zscale=p=bt709',
        "tonemap=$($algo):desat=0:peak=$(Format-Num ($peak/100))",
        'zscale=t=bt709:m=bt709:r=limited:d=error_diffusion','format=yuv420p'
    )
    foreach ($type in 'MASTERING_DISPLAY_METADATA','CONTENT_LIGHT_LEVEL','DYNAMIC_HDR_PLUS','DYNAMIC_HDR_VIVID','DOVI_RPU_BUFFER','DOVI_METADATA','ICC_PROFILE') {
        $chain += "sidedata=mode=delete:type=$type"
    }
    $chain += 'setparams=color_primaries=bt709:color_trc=bt709:colorspace=bt709:range=limited'
    $j.Args = @('-map',"0:$main",'-map_metadata:s:v:0','-1')
    if ($Preset -eq 'sdrpreview') {
        $j.Ext = 'png'
        $j.Suffix = "(SDR preview $Value)"
        $seek = [math]::Min(30.0,(Get-OutputDuration $src)*0.3)
        if ($seek -gt 0) { $j.InArgs += @('-ss',(Format-Num $seek)) }
        $chain += 'scale=in_color_matrix=bt709:in_range=tv:out_range=pc,format=rgb24'
        $j.Args += @('-vf',($chain -join ','),'-an','-frames:v','1','-update','1')
    } else {
        $j.Ext = 'mp4'
        $j.Suffix = "(SDR $Value)"
        $tags = @('-color_primaries','bt709','-colorspace','bt709','-color_trc','bt709','-color_range','tv')
        $j.Args += @('-map','0:a?','-vf',($chain -join ',')) + (Get-VideoArgs 18) + $tags + (Get-KeepAudioArgs $src)
    }
    return $j
}

function Assert-SdrOutput([string]$path,[string]$src) {
    $info = Get-HdrInfo $path 0
    $s = $info.Stream
    if ($s.color_space -ne 'bt709' -or $s.color_transfer -ne 'bt709' -or $s.color_primaries -ne 'bt709' -or $s.color_range -ne 'tv' -or
        $s.pix_fmt -ne 'yuv420p' -or ($info.Side | Where-Object { $_.side_data_type -match 'Mastering display|Content light|HDR|DOVI|Dolby Vision' })) {
        throw 'Could not verify SDR BT.709 conversion'
    }
    if (@(Get-Streams $src 'a').Count -ne @(Get-Streams $path 'a').Count) { throw 'Some audio tracks are missing' }
}
function Get-SoundEffectJob($j,[string]$src,[string]$ext) {
    $filters = @{
        podcast   = 'highpass=f=75,equalizer=f=270:t=q:w=1:g=-2,equalizer=f=3200:t=q:w=1:g=2.5,acompressor=threshold=0.1:ratio=3:attack=10:release=150:makeup=1.6'
        clarity   = 'highpass=f=110,equalizer=f=400:t=q:w=0.9:g=-3,equalizer=f=2700:t=q:w=0.8:g=4'
        deess     = 'deesser=i=0.65:m=0.55:f=0.5,treble=g=-1.5:f=7000'
        night     = 'acompressor=threshold=0.045:ratio=6:attack=4:release=280:makeup=2.1:knee=4'
        bass      = 'bass=g=6:f=90:t=q:w=0.75'
        warm      = 'bass=g=3:f=230,treble=g=-3:f=5500'
        air       = 'treble=g=4.5:f=6500,equalizer=f=500:t=q:w=1:g=-1'
        punch     = 'bass=f=105:g=4,equalizer=f=3500:t=q:w=1.4:g=3,acompressor=threshold=0.14:ratio=3:attack=28:release=85:makeup=1.15'
        wide      = 'aformat=channel_layouts=stereo,stereowiden=delay=18:feedback=0.18:crossfeed=0.22:drymix=0.92'
        haas      = 'aformat=channel_layouts=stereo,haas=left_delay=2:right_delay=9:side_gain=0.55'
        phones    = 'aformat=channel_layouts=stereo,crossfeed=strength=0.45:range=0.6'
        orbit     = 'aformat=channel_layouts=stereo,apulsator=hz=0.125:amount=0.9:offset_l=0:offset_r=0.5'
        phone     = 'highpass=f=340:p=2,lowpass=f=3200:p=2,equalizer=f=1450:t=q:w=1:g=4'
        radio     = 'highpass=f=170,lowpass=f=4600,equalizer=f=1050:t=q:w=1:g=3,volume=2,asoftclip=type=tanh,volume=0.65'
        robot     = 'tremolo=f=73:d=0.95,aphaser=in_gain=0.8:out_gain=0.95:delay=2:decay=0.45:speed=0.8'
        chip      = 'acrusher=bits=8:mix=0.9:samples=6:aa=0.25'
    }
    if (!$filters.ContainsKey($Value)) { throw 'Unknown audio effect' }
    # Keep filter frequencies valid for low-rate sources and compensate limiter delay.
    $filter = "aresample=48000,$($filters[$Value]),alimiter=limit=0.89:level=0:latency=1"
    $j.Replace = $false
    $j.InArgs = @('-xerror')
    if ($Preset -eq 'afxpreview') {
        $tracks = @(Get-Streams $src 'a')
        if (!$tracks.Count) { throw 'The video has no audio - nothing to change' }
        $chosen = @(Request-Tracks $src $tracks 'Preview uses the first selected track.' 'Which tracks to change (numbers)')
        $index = $chosen[0]-1
        $duration = Get-Duration $src
        $seek = [math]::Min(30.0,[math]::Max(0.0,($duration-12)*0.3))
        if ($seek -gt 0) { $j.InArgs += @('-ss',(Format-Num $seek)) }
        $j.Ext = 'wav'
        $j.Suffix = "(AFX preview $Value $($index+1))"
        $j.Args = @('-map',"0:a:$index",'-t','12','-af',$filter,'-c:a','pcm_s16le')
        return $j
    }
    # Use playable output containers when the input codec has no matching encoder.
    $target = switch ($ext) {
        { $_ -in 'ape','wv','dts' } { 'flac' }
        'wmv' { 'mkv' }
        { $_ -in 'ogv','mpg','mpeg','vob','3gp' } { 'mkv' }
        default { $ext }
    }
    $j.Ext = $target
    $j.Args = Get-SoundJobArgs $target @($filter) $src
    $j.Suffix = "(AFX $Value$($script:soundNote))"
    return $j
}


function Get-Job([string]$src, [string]$srcExt) {
    $j = @{ InArgs = @(); Args = @(); Ext = ''; Suffix = ''; Replace = $true; Pass1 = $null; Note = ''; Custom = ''; OutLabel = '' }
    if ($Preset -like 'trim*' -and $null -ne $trimStart -and $trimStart -ge (Get-Duration $src)) { throw 'Trim start is beyond the end of this file' }
    if ($Preset -in @('av1','av1sample')) { return Get-Av1Job $j $src }
    if ($Preset -in @('afx','afxpreview')) { return Get-SoundEffectJob $j $src $srcExt }
    if ($Preset -in @('sdr','sdrpreview')) { return Get-SdrJob $j $src }
    if ($Preset -in @('fx','fxpreview')) { return Get-EffectJob $j $src $srcExt $Value }
    switch ($Preset) {
        'hq'       { $j = Get-HqJob $j $src }
        'lrotate' {
            # Rotation without re-encoding: only the rotation flag changes (MP4/MOV), the picture is untouched
            $delta = @{ 'right' = -90; 'left' = 90; '180' = 180 }[$Value]
            $rot = (Get-Rotation $src) + $delta
            while ($rot -gt 180) { $rot -= 360 }
            while ($rot -le -180) { $rot += 360 }
            $j.InArgs = @('-display_rotation', "$rot")
            $j.Args = @('-map', '0', '-c', 'copy')
            $j.Suffix = "($($rotateName[$Value]))"
        }
        'stab' {
            $trf = "ffmpeg-vidstab-$runId.trf"   # relative path: the working folder is TEMP
            $j.Pass1 = @('-vf', "vidstabdetect=shakiness=6:accuracy=15:result=$trf", '-an', '-f', 'null')
            $j.Args = @('-vf', "vidstabtransform=input=${trf}:smoothing=30:optzoom=1:interpol=bicubic,unsharp=5:5:0.6:3:3:0.3") + (Get-VideoArgs 18) + (Get-KeepAudioArgs $src)
            $j.Ext = 'mp4'; $j.Suffix = '(stabilized)'
        }
        'denoise'  { $j.Args = @('-vf', 'hqdn3d=4:3:6:4.5') + (Get-VideoArgs 18) + (Get-KeepAudioArgs $src); $j.Ext = 'mp4'; $j.Suffix = '(denoised)' }
        'sharpen'  { $j.Args = @('-vf', 'cas=strength=0.7') + (Get-VideoArgs 18) + (Get-KeepAudioArgs $src); $j.Ext = 'mp4'; $j.Suffix = '(sharpened)' }
        'deint'    { $j.Args = @('-vf', 'bwdif=mode=send_frame') + (Get-VideoArgs 18) + (Get-KeepAudioArgs $src); $j.Ext = 'mp4'; $j.Suffix = '(deinterlaced)' }
        'interp'   { $j.Args = @('-vf', 'minterpolate=fps=60:mi_mode=mci:mc_mode=aobmc:me_mode=bidir:vsbmc=1') + (Get-VideoArgs 18) + (Get-KeepAudioArgs $src); $j.Ext = 'mp4'; $j.Suffix = '(60 fps smooth)' }
        'crop' {
            $c = Get-CropFilter $src
            $j.Args = @('-vf', "crop=$c") + (Get-VideoArgs 18) + (Get-KeepAudioArgs $src)
            $j.Ext = 'mp4'; $j.Suffix = '(no bars)'
            $j.Note = "found crop $($c.Split(':')[0])×$($c.Split(':')[1])"
        }
        'pickaudio' {
            $tracks = Get-Streams $src 'a'
            if ($tracks.Count -lt 2) { throw 'The file has only one audio track - nothing to choose from' }
            # Track numbers are asked once for all selected files (or come in -Value: ‹1,3›)
            if ($null -eq $script:pickedTracks) {
                if ($Value) { $script:pickedTracks = @(ConvertTo-TrackList $Value $tracks.Count) }
                else {
                    Write-Host ''
                    Write-Host "Audio tracks in ‹$([IO.Path]::GetFileName($src))›:" -ForegroundColor White
                    for ($t = 0; $t -lt $tracks.Count; $t++) { Write-Host "  $(Format-Stream $tracks[$t] ($t + 1))" }
                    Write-Host '  Several are fine: ‹1 3›, ‹1,3› or ‹2-4›. The first one becomes the default track.' -ForegroundColor DarkGray
                    $script:pickedTracks = @(Read-TrackList 'Which ones to keep (numbers)' $tracks.Count)
                }
            }
            $keep = @($script:pickedTracks)
            if (-not $keep.Count) { throw "Could not read the track numbers: the file has tracks 1 to $($tracks.Count), for example ‹1 3› or ‹2-4›" }
            foreach ($k in $keep) { if ($k -gt $tracks.Count) { throw "There is no track number $k" } }
            $j.Args = @('-map', '0:v?')
            foreach ($k in $keep) { $j.Args += @('-map', "0:a:$($k - 1)") }
            if ($srcExt -ne 'mp4') { $j.Args += @('-map', '0:s?') }
            # the first kept track is the default, the others are regular
            $j.Args += @('-c', 'copy', '-disposition:a', '0', '-disposition:a:0', 'default') + (Get-TrackNameArgs $src $keep)
            if ($keep.Count -eq 1) { $j.Suffix = "(track $($keep[0]))" } else { $j.Suffix = "(tracks $($keep -join ', '))" }
            $j.Note = 'tracks kept: ' + (($keep | ForEach-Object { Format-Stream $tracks[$_ - 1] $_ }) -join '; ')
        }
        'voice'     { $j.Args = Get-SoundJobArgs $srcExt @('highpass=f=80,afftdn=nf=-25:tn=1') $src; $j.Suffix = "(clean audio$($script:soundNote))" }
        'stripmeta' { $j.Args = @('-map', '0', '-map_metadata', '-1', '-map_chapters', '-1', '-c', 'copy', '-fflags', '+bitexact'); $j.Suffix = '(no metadata)' }
        'teaser' {
            $dur = Get-Duration $src
            if ($dur -lt 20) { throw 'The video is shorter than 20 seconds - a teaser makes no sense' }
            $sel = Get-TeaserFilter $dur
            $j.Args = @('-vf', "select='$sel',setpts=N/FRAME_RATE/TB", '-af', "aselect='$sel',asetpts=N/SR/TB") + (Get-VideoArgs 20) + $mp4Audio
            $j.Ext = 'mp4'; $j.Suffix = '(teaser)'; $j.Replace = $false
        }
        'subs-add' {
            $sub = Find-SubSidecar $src
            if (-not $sub) { throw 'There is no subtitle file with the same name next to it (name.srt, name.en.srt, .ass, .vtt)' }
            $j.Args = @('-i', $sub, '-map', '0', '-map', '1', '-c', 'copy')
            $j.Ext = 'mkv'; $j.Suffix = '(with subtitles)'; $j.Replace = $false
            $j.Note = "adding ‹$([IO.Path]::GetFileName($sub))›"
        }
        'subs-burn' {
            # Subtitles are copied to a temporary file in TEMP: a path with ‹C:› would need escaping in the filter
            $sub = Find-SubSidecar $src
            if ($sub) {
                $tmp = "ffmpeg-sub-$runId" + [IO.Path]::GetExtension($sub).ToLower()
                Copy-Item -LiteralPath $sub -Destination (Join-Path $env:TEMP $tmp) -Force
                $j.Note = "burning in ‹$([IO.Path]::GetFileName($sub))›"
            } else {
                $text = Get-Streams $src 's' | Where-Object { $_.codec_name -in @('subrip', 'ass', 'ssa', 'mov_text', 'webvtt') } | Select-Object -First 1
                if (-not $text) { throw 'There is neither a subtitle file next to it nor text subtitles inside the video' }
                $tmp = "ffmpeg-sub-$runId.ass"
                & $FFmpeg -hide_banner -v error -nostdin -y -i $src -map "0:$($text.index)" (Join-Path $env:TEMP $tmp)
                $j.Note = "burning in embedded subtitles: $(Format-Stream $text 1)"
            }
            $j.Args = @('-vf', "subtitles=$tmp") + (Get-VideoArgs 18) + (Get-KeepAudioArgs $src)
            $j.Ext = 'mp4'; $j.Suffix = '(with burned-in subtitles)'; $j.Replace = $false
        }
        'subs-extract' { $j.Custom = 'subsx'; $j.OutLabel = 'subtitles to separate files'; $j.Replace = $false }
        'split'     { $j.Custom = 'split'; $j.OutLabel = "parts of $(Format-Num $splitMin) min"; $j.Replace = $false }
        'frames'    { $j.Custom = 'frames'; $j.OutLabel = "a frame every $(Format-Num $framesSec) s to a folder"; $j.Replace = $false }
        'check'     { $j.Custom = 'check'; $j.OutLabel = 'error check'; $j.Replace = $false }
        'spectrum'  { $j.Args = @('-lavfi', 'showspectrumpic=s=1600x900:legend=1', '-frames:v', '1', '-update', '1'); $j.Ext = 'png'; $j.Suffix = '(spectrum)'; $j.Replace = $false }
        'musicvideo' {
            # Video from music: the cover from the file (if any) or a waveform
            $cover = Join-Path $env:TEMP "ffmpeg-cover-$runId.png"
            Remove-Item -LiteralPath $cover -ErrorAction SilentlyContinue
            & $FFmpeg -hide_banner -v error -nostdin -y -i $src -an -map '0:v:0?' -frames:v 1 -update 1 $cover 2>$null
            if ((Test-Path -LiteralPath $cover) -and (Get-Item -LiteralPath $cover).Length -gt 0) {
                $j.InArgs = @('-loop', '1', '-framerate', '2', '-i', $cover)
                $j.Args = @('-map', '0:v', '-map', '1:a', '-vf', "scale='min(1920,iw)':'min(1080,ih)':force_original_aspect_ratio=decrease,pad=ceil(iw/2)*2:ceil(ih/2)*2,format=yuv420p",
                    '-c:v', 'libx264', '-tune', 'stillimage', '-preset', 'medium', '-crf', '20', '-r', '2', '-c:a', 'aac', '-b:a', '192k', '-shortest', '-movflags', '+faststart')
                $j.Note = 'picture: the cover from the file'
            } else {
                $j.Args = @('-filter_complex', '[0:a]showwaves=s=1280x720:mode=cline:rate=30:colors=0x4FC3F7,format=yuv420p[v]', '-map', '[v]', '-map', '0:a',
                    '-c:v', 'libx264', '-preset', 'fast', '-crf', '23', '-c:a', 'aac', '-b:a', '192k', '-movflags', '+faststart')
                $j.Note = 'no cover - using a waveform'
            }
            $j.Ext = 'mp4'; $j.Suffix = '(video)'; $j.Replace = $false
        }
        'web' { $j.Args = @('-frames:v', '1', '-update', '1', '-vf', "scale='min(2560,iw)':'min(2560,ih)':force_original_aspect_ratio=decrease", '-c:v', 'libwebp', '-quality', '80'); $j.Ext = 'webp'; $j.Suffix = '(for web)'; $j.Replace = $false }
        'fit'      { $j.Custom = 'fit'; $j.Ext = 'mp4'; $j.Suffix = "($fitLabel)"; $j.Replace = $false }
        'mp4'      { $j.Args = (Get-VideoArgs 20) + $mp4Audio; $j.Ext = 'mp4'; $j.Suffix = '(H.264)' }
        'compress' { $j.Args = (Get-VideoArgs 26 'slow') + @('-c:a', 'aac', '-b:a', '128k', '-movflags', '+faststart'); $j.Ext = 'mp4'; $j.Suffix = '(compressed)' }
        'h265'     { $j.Args = @('-c:v', 'libx265', '-preset', 'medium', '-crf', '26', '-tag:v', 'hvc1', '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '128k', '-movflags', '+faststart'); $j.Ext = 'mp4'; $j.Suffix = '(H.265)' }
        'gpu265'   { Assert-Gpu 'h265'; $j.Args = (Get-GpuArgs 'h265' -Quality 28) + @('-c:a', 'aac', '-b:a', '128k', '-movflags', '+faststart'); $j.Ext = 'mp4'; $j.Suffix = '(H.265 GPU)' }
        'size' {
            # Bitrate for a size: (megabytes * 8192 * 0.96 margin) / duration - 128 kbps for audio
            $dur = Get-Duration $src
            $mb = [double]::Parse($Value, $inv)   # the string must be turned into a number explicitly: "10" * 8192 — is string repetition
            $kbps = [math]::Floor($mb * 8192 * 0.96 / $dur) - 128
            if ($kbps -lt 100) { throw "The video is too long to fit into $Value MB" }
            if (Use-Gpu) {
                $j.Args = Get-GpuArgs 'h264' -Kbps $kbps
            } else {
                $log = Join-Path $env:TEMP "ffmpeg-2pass-$runId"
                $base2 = @('-c:v', 'libx264', '-preset', 'medium', '-b:v', "${kbps}k", '-pix_fmt', 'yuv420p', '-passlogfile', $log)
                $j.Pass1 = $base2 + @('-pass', '1', '-an', '-f', 'null')
                $j.Args = $base2 + @('-pass', '2')
            }
            $j.Args += @('-c:a', 'aac', '-b:a', '128k', '-movflags', '+faststart')
            $j.Ext = 'mp4'; $j.Suffix = "(up to $Value MB)"
        }
        'height'   { $j.Args = @('-vf', "scale=-2:'min($Value,ih)'") + (Get-VideoArgs 22) + $mp4Audio; $j.Ext = 'mp4'; $j.Suffix = "(${Value}p)" }
        'fps'      { $j.Args = @('-vf', "fps=$Value") + (Get-VideoArgs 20) + $mp4Audio; $j.Ext = 'mp4'; $j.Suffix = "($Value fps)" }
        'remux-mp4' { $j.Args = @('-map', '0:v', '-map', '0:a?', '-c', 'copy', '-movflags', '+faststart'); $j.Ext = 'mp4'; $j.Suffix = '(remux)' }
        'remux-mkv' { $j.Args = @('-map', '0', '-c', 'copy'); $j.Ext = 'mkv'; $j.Suffix = '(remux)' }
        'trim'     { $j.InArgs = $trimIn; $j.Args = @('-map', '0:v?', '-map', '0:a?', '-map', '0:s?', '-c', 'copy', '-avoid_negative_ts', 'make_zero'); $j.Suffix = '(trimmed)' }
        'trim-exact' { $j.InArgs = $trimIn; $j.Args = (Get-VideoArgs 18) + $mp4Audio; $j.Ext = 'mp4'; $j.Suffix = '(trimmed)' }
        'speed' {
            if ($videoExt -contains $srcExt) {
                $j.Args = @('-vf', "setpts=PTS/$Value", '-af', "atempo=$Value") + (Get-VideoArgs 20) + $mp4Audio; $j.Ext = 'mp4'
            } else {
                $j.Args = Get-SoundJobArgs $srcExt @("atempo=$Value")
            }
            $j.Suffix = "(speed ${Value}x)"
        }
        'reverse'  { $j.Args = @('-vf', 'reverse', '-af', 'areverse') + (Get-VideoArgs 20) + $mp4Audio; $j.Ext = 'mp4'; $j.Suffix = '(reversed)'; $j.Replace = $false }
        'square'   { $j.Args = @('-filter_complex', $square.Replace('[0:v]', "[0:$(Get-MainVideoIndex $src)]"), '-map', '[v]', '-map', '0:a?') + (Get-VideoArgs 21) + $mp4Audio; $j.Ext = 'mp4'; $j.Suffix = '(1x1)'; $j.Replace = $false }
        'boomerang' {
            # Forward and back from the first 4 seconds, no audio
            $m = Get-MainVideoIndex $src
            $j.InArgs = @('-t', '4')
            $j.Args = @('-filter_complex', "[0:$m]split[a][b];[b]reverse[r];[a][r]concat=n=2:v=1:a=0,$evenSize[v]", '-map', '[v]', '-an') + (Get-VideoArgs 20) + @('-movflags', '+faststart')
            $j.Ext = 'mp4'; $j.Suffix = '(boomerang)'; $j.Replace = $false
        }
        'gif2mp4' {
            # Like Telegram does it: the GIF is stored as a regular H.264 video - many times smaller and smoother
            $j.Args = @('-vf', $evenSize, '-c:v', 'libx264', '-preset', 'slow', '-crf', '20', '-pix_fmt', 'yuv420p', '-an', '-movflags', '+faststart')
            $j.Ext = 'mp4'
        }
        'tgsticker' {
            # Telegram video sticker: WEBM (VP9), one side 512 px, up to 3 seconds, no audio, transparency is kept
            $j.Args = @('-t', '3', '-vf', 'scale=512:512:force_original_aspect_ratio=decrease,fps=30', '-c:v', 'libvpx-vp9', '-pix_fmt', 'yuva420p', '-b:v', '400k', '-crf', '30', '-deadline', 'good', '-row-mt', '1', '-an')
            $j.Ext = 'webm'; $j.Suffix = '(sticker)'; $j.Replace = $false
            if ((Get-Duration $src) -gt 3) { $j.Note = 'a sticker can be at most 3 seconds long - the first 3 are used' }
        }
        'vertical' { $j.Args = @('-filter_complex', $vertical.Replace('[0:v]', "[0:$(Get-MainVideoIndex $src)]"), '-map', '[v]', '-map', '0:a?') + (Get-VideoArgs 21) + $mp4Audio; $j.Ext = 'mp4'; $j.Suffix = '(9x16)'; $j.Replace = $false }
        'frame'    { $j.InArgs = @('-ss', (Format-Num ((Get-Duration $src) / 2))); $j.Args = @('-frames:v', '1', '-update', '1', '-q:v', '2'); $j.Ext = 'jpg'; $j.Suffix = '(frame)'; $j.Replace = $false }
        'sheet' {
            $rate = Format-Num (16 / (Get-Duration $src))
            $j.Args = @('-vf', "fps=$rate,scale=480:-2,tile=4x4:padding=4:margin=4", '-frames:v', '1', '-update', '1', '-q:v', '3')
            $j.Ext = 'jpg'; $j.Suffix = '(thumbnails)'; $j.Replace = $false
        }
        'vrotate'  { $j.Args = @('-vf', $rotate[$Value]) + (Get-VideoArgs 18) + $mp4Audio; $j.Ext = 'mp4'; $j.Suffix = "($($rotateName[$Value]))" }
        'mute'     { $j.Args = @('-an', '-c', 'copy'); $j.Suffix = '(no audio)' }
        'gif'      { $j.Args = @('-vf', $gif[$Value][1], '-loop', '0'); $j.Ext = 'gif'; $j.Suffix = "(GIF $($gif[$Value][0]))"; $j.Replace = $false }
        'extract'  {
            $f = $audioFormats[$Value]; $j.Ext = $f[0]; $j.Replace = $false
            # MP3, WAV, FLAC and others hold one track: if there are several, each picked one goes to its own file (MKA holds them all)
            $tracks = @(Get-Streams $src 'a')
            if ($tracks.Count -eq 0) { throw 'The file has no audio' }
            if ($tracks.Count -eq 1 -and $script:pickedTracks.Count) { [void](Request-Tracks $src $tracks '' '') }
            if ($Value -ne 'mka' -and $tracks.Count -gt 1) { $j.Custom = 'audiox'; $j.OutLabel = 'audio tracks to separate files' }
            elseif ($Value -eq 'mka' -and $tracks.Count -gt 1) {
                # MKA holds all tracks: the picked ones go into one file, the first one is the default
                $keep = @(Request-Tracks $src $tracks 'The picked tracks go into one MKA file. You can type ‹1 3› or ‹2-4›, Enter = all.' 'Which ones to extract (numbers)')
                foreach ($k in $keep) { if ($k -gt $tracks.Count) { throw "There is no track number $k" } }
                $j.Args = @('-vn')
                foreach ($k in $keep) { $j.Args += @('-map', "0:a:$($k - 1)") }
                $j.Args += $f[1] + @('-disposition:a', '0', '-disposition:a:0', 'default') + (Get-TrackNameArgs $src $keep)
                if ($keep.Count -lt $tracks.Count) {
                    if ($keep.Count -eq 1) { $j.Suffix = "(track $($keep[0]))" } else { $j.Suffix = "(tracks $($keep -join ', '))" }
                }
            }
            else { $j.Args = @('-vn', '-map', '0:a') + $f[1] }
        }
        'audio'    {
            $tracks = @(Get-Streams $src 'a')
            if ($tracks.Count -eq 1 -and $script:pickedTracks.Count) { [void](Request-Tracks $src $tracks '' '') }
            if ($tracks.Count -gt 1) {
                $j.Custom = 'audiox'
                $j.Replace = $false
                $j.OutLabel = 'audio tracks to separate files'
                return $j
            }
            $f = $audioFormats[$Value]; $j.Ext = $f[0]; if ($Value -eq 'mp3vbr') { $j.Suffix = '(VBR)' }
            # MP3, M4A and FLAC hold a cover - it is carried over as is, other formats get audio only
            if (@('mp3', 'm4a', 'flac') -contains $f[0]) { $j.Args = @('-map', '0:a', '-map', '0:v?', '-c:v', 'copy', '-disposition:v', 'attached_pic') + $f[1] }
            else { $j.Args = @('-vn') + $f[1] }
        }
        'louder'   { $j.Args = Get-SoundJobArgs $srcExt @("volume=${Value}dB") $src; $j.Suffix = "(louder +$Value dB$($script:soundNote))" }
        'quieter'  { $j.Args = Get-SoundJobArgs $srcExt @("volume=-${Value}dB") $src; $j.Suffix = "(quieter -$Value dB$($script:soundNote))" }
        'normalize' { $j.Args = Get-SoundJobArgs $srcExt @('loudnorm=I=-16:TP=-1.5:LRA=11') $src @('-ar', '48000'); $j.Suffix = "(loudness$($script:soundNote))" }
        'fade' {
            $d = Get-Duration $src
            $in = [math]::Min(2, $d / 4); $out = [math]::Min(3, $d / 4)
            $j.Args = Get-SoundJobArgs $srcExt @("afade=t=in:st=0:d=$(Format-Num $in),afade=t=out:st=$(Format-Num ($d - $out)):d=$(Format-Num $out)") $src
            $j.Suffix = "(fade$($script:soundNote))"
        }
        'mono'      { $j.Args = Get-SoundJobArgs $srcExt @('aformat=channel_layouts=mono') $src; $j.Suffix = "(mono$($script:soundNote))" }
        'slowed' {
            if ($videoExt -contains $srcExt) { throw 'This effect changes the audio length - for audio files only, in a video the sound would drift away from the picture' }
            $sr = Get-SampleRate $src
            $j.Args = Get-SoundJobArgs $srcExt @("asetrate=$([int]($sr * 0.85)),aresample=$sr,aecho=0.8:0.88:60:0.4") $src
            $j.Suffix = "(slowed + reverb$($script:soundNote))"
        }
        'nightcore' {
            if ($videoExt -contains $srcExt) { throw 'This effect changes the audio length - for audio files only, in a video the sound would drift away from the picture' }
            $sr = Get-SampleRate $src
            $j.Args = Get-SoundJobArgs $srcExt @("asetrate=$([int]($sr * 1.25)),aresample=$sr") $src
            $j.Suffix = "(nightcore$($script:soundNote))"
        }
        'ringtone' {
            # iPhone ringtone: M4R (AAC), the first 30 seconds, fade-out at the end
            $d = [math]::Min((Get-Duration $src), 30)
            $j.Args = @('-t', '30', '-vn', '-c:a', 'aac', '-b:a', '256k', '-af', "afade=t=out:st=$(Format-Num ([math]::Max(0, $d - 2))):d=2", '-f', 'ipod')
            $j.Ext = 'm4r'; $j.Suffix = '(ringtone)'; $j.Replace = $false
        }
        'silence'  { $j.Args = Get-SoundJobArgs $srcExt @($silence); $j.Suffix = '(no silence)' }
        'image'    {
            $j.Ext = $Value; $j.Args = Get-ImageArgs $Value
            # JPG has no transparency: transparent areas are filled with white instead of turning black
            if (@('jpg', 'jpeg') -contains $Value -and (Test-HasAlpha $src)) {
                $j.Args = @('-filter_complex', '[0:v]format=rgba,split[a][b];[a]drawbox=c=white:t=fill[w];[w][b]overlay=format=auto') + $j.Args
            }
        }
        'ico'      { $j.Ext = 'ico'; $j.Args = @('-frames:v', '1', '-update', '1', '-vf', 'scale=256:256:force_original_aspect_ratio=decrease,format=rgba,pad=256:256:(ow-iw)/2:(oh-ih)/2:color=black@0', '-c:v', 'png'); $j.Replace = $false }
        'squarecrop' { $j.Args = @('-vf', "crop='min(iw,ih)':'min(iw,ih)'") + (Get-ImageArgs $srcExt); $j.Suffix = '(square)' }
        'gray'     { $j.Args = @('-vf', 'hue=s=0') + (Get-ImageArgs $srcExt); $j.Suffix = '(b-w)' }
        'upscale'  { $j.Args = @('-vf', "scale=iw*${Value}:ih*${Value}:flags=lanczos") + (Get-ImageArgs $srcExt); $j.Suffix = "(x$Value)" }
        'downscale' { $j.Args = @('-vf', "scale=iw/${Value}:-1:flags=lanczos") + (Get-ImageArgs $srcExt); $j.Suffix = "(downscaled $Value times)" }
        'irotate'  { $j.Args = @('-vf', $rotate[$Value]) + (Get-ImageArgs $srcExt); $j.Suffix = "($($rotateName[$Value]))" }
        default    { throw "Unknown operation: $Preset" }
    }
    return $j
}

# A free name: ‹name.ext›, or if taken ‹name (2).ext›, ‹name (3).ext›…
function Get-FreePath([string]$dir, [string]$name, [string]$ext) {
    $p = Join-Path $dir "$name.$ext"
    $k = 2
    while (Test-Path -LiteralPath $p) { $p = Join-Path $dir "$name ($k).$ext"; $k++ }
    return $p
}

# Folder for copies: next to the source or in the ‹FFmpeg› subfolder
function Get-OutDir([string]$dir) {
    if (-not $toSubfolder) { return $dir }
    $d = Join-Path $dir 'FFmpeg'
    if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Path $d | Out-Null }
    return $d
}

Add-Type -AssemblyName Microsoft.VisualBasic
function Send-ToRecycleBin([string]$path) {
    [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($path, 'OnlyErrorDialogs', 'SendToRecycleBin')
}

function Finish([int]$ok, [int]$n, [string[]]$failed) {
    Write-Host ''
    foreach ($tmp in @($script:owned.Keys)) { Remove-Item -LiteralPath $tmp -ErrorAction SilentlyContinue }
    if ($beepAtEnd -and -not $NoPause) { [Media.SystemSounds]::Asterisk.Play() }
    if ($revealAtEnd -and -not $NoPause -and -not $script:cancelled -and $script:lastOutput -and (Test-Path -LiteralPath $script:lastOutput)) {
        Start-Process explorer.exe -ArgumentList ('/select,"' + $script:lastOutput + '"')
    }
    if ($script:cancelled) {
        Write-Host "Cancelled. Processed before that: $ok of $n" -ForegroundColor Yellow
        if (-not $NoPause) { Read-Host 'Press Enter to close' }
        exit 2
    }
    if ($failed.Count -eq 0) {
        Write-Host "Done: $ok of $n" -ForegroundColor Green
        if ($NoPause) { exit 0 }
        if ($alwaysWait) { Read-Host 'Press Enter to close' } else { Start-Sleep -Seconds 3 }
    } else {
        Write-Host "Done: $ok of $n. Failed: $($failed.Count)" -ForegroundColor Yellow
        foreach ($f in $failed) { Write-Host "  $f" }
        if (-not $NoPause) { Read-Host 'Press Enter to close' }
        exit 1
    }
    exit 0
}

# Progress bar: [████████░░░░]  58%  1:45 / 3:00  ·  2.4x  ·  left ~0:52
function Get-ProgressText([double]$cur, [double]$total, [string]$spd, [double]$elapsed) {
    $w = 24
    if ($total -gt 0) {
        $p = [math]::Min(1.0, [math]::Max(0.0, $cur / $total))
        $fill = [int][math]::Round($p * $w)
        $bar = ([string][char]0x2588 * $fill) + ([string][char]0x2591 * ($w - $fill))
        $text = '  [{0}] {1,3}%  {2} / {3}' -f $bar, [int][math]::Floor($p * 100), (Format-Time ([math]::Floor($cur))), (Format-Time ([math]::Floor($total)))
        if ($spd) { $text += "  ·  $spd" }
        if ($p -gt 0.02 -and $p -lt 1) { $text += '  ·  left ~' + (Format-Time ([math]::Ceiling($elapsed * (1 - $p) / $p))) }
    } else {
        $text = '  processed {0}' -f (Format-Time ([math]::Floor($cur)))
        if ($spd) { $text += "  ·  $spd" }
    }
    return $text
}

# Computer load: CPU and memory of ffmpeg itself, the graphics card via nvidia-smi
$nvidiaSmi = (Get-Command nvidia-smi -ErrorAction SilentlyContinue).Source
$cores = [Environment]::ProcessorCount

function Format-Size([double]$bytes) {
    if ($bytes -ge 1GB) { return ($bytes / 1GB).ToString('0.0', $inv) + ' GB' }
    return [string][int]($bytes / 1MB) + ' MB'
}

function Update-Resources($state, [double]$now) {
    if ($state.Proc) {
        try {
            $state.Proc.Refresh()
            $cpuTime = $state.Proc.TotalProcessorTime.TotalSeconds
            if ($state.LastWall -gt 0 -and $now -gt $state.LastWall) {
                $state.Cpu = [int][math]::Min(100, ($cpuTime - $state.LastCpu) / ($now - $state.LastWall) / $cores * 100)
            }
            $state.LastCpu = $cpuTime
            $state.LastWall = $now
            $state.Ram = $state.Proc.WorkingSet64
        } catch { }
    }
    if ($nvidiaSmi -and ($now - $state.GpuAt) -ge 1) {
        $state.GpuAt = $now
        $r = & $nvidiaSmi --query-gpu=utilization.gpu,utilization.encoder,memory.used --format=csv,noheader,nounits 2>$null | Select-Object -First 1
        $v = "$r".Split(',') | ForEach-Object { $_.Trim() }
        if ($v.Count -ge 3) { $state.Gpu = '   │   GPU {0}% · encoder {1}% · VRAM {2}' -f $v[0], $v[1], (Format-Size ([double]$v[2] * 1MB)) }
    }
    $text = '  CPU {0}% · RAM {1}' -f $state.Cpu, (Format-Size $state.Ram)
    return $text + $state.Gpu
}

# Two lines, redrawn in place. If the output is redirected (tests), one line via `r
$plainOut = [Console]::IsOutputRedirected
function Write-Block([string]$l1, [string]$l2, $state) {
    if ($plainOut) { Write-Host ("`r" + $l1.PadRight(80)) -NoNewline; return }
    $w = [math]::Max(40, $Host.UI.RawUI.BufferSize.Width - 1)
    if ($l1.Length -gt $w) { $l1 = $l1.Substring(0, $w) }
    if ($l2.Length -gt $w) { $l2 = $l2.Substring(0, $w) }
    if ($state.Top -ge 0) { $Host.UI.RawUI.CursorPosition = New-Object Management.Automation.Host.Coordinates 0, $state.Top }
    Write-Host $l1.PadRight($w)
    Write-Host $l2.PadRight($w) -NoNewline
    $state.Top = $Host.UI.RawUI.CursorPosition.Y - 1
}

# Esc, Q or Ctrl+C (Ctrl+C arrives as a key while TreatControlCAsInput is on)
function Test-CancelKey {
    if ($plainOut) { return $false }
    while ([Console]::KeyAvailable) {
        $k = [Console]::ReadKey($true)
        if ($k.Key -eq [ConsoleKey]::Escape -or $k.Key -eq [ConsoleKey]::Q) { return $true }
        if ($k.Key -eq [ConsoleKey]::C -and ($k.Modifiers -band [ConsoleModifiers]::Control)) { return $true }
    }
    return $false
}

# Runs ffmpeg with a progress bar. $total is the expected result length in seconds
# (0 — unknown, then only the processed time is shown). Returns the exit code.
function Start-EncoderProcess([string[]]$ffArgs, [switch]$RawPreview) {
    $psi = New-Object Diagnostics.ProcessStartInfo
    $psi.FileName = $FFmpeg
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.StandardErrorEncoding = [Text.Encoding]::UTF8
    $psi.CreateNoWindow = $true
    $psi.WorkingDirectory = $env:TEMP
    $quoted = foreach ($arg in $ffArgs) {
        '"' + (($arg -replace '(\\*)"', '$1$1\"') -replace '(\\+)$', '$1$1') + '"'
    }
    $psi.Arguments = '-hide_banner -v error -nostats -nostdin -progress pipe:1 -stats_period 0.5 ' + ($quoted -join ' ')
    if ($RawPreview) { $psi.Arguments = '-hide_banner -v error -nostats -nostdin ' + ($quoted -join ' ') }
    $proc = [Diagnostics.Process]::Start($psi)
    return $proc
}

function Invoke-FFmpeg([string[]]$ffArgs, [double]$total) {
    $sw = [Diagnostics.Stopwatch]::StartNew()
    $state = @{ Cur = 0.0; Spd = ''; Shown = $false; Top = -1; Proc = $null; LastCpu = 0.0; LastWall = 0.0; Cpu = 0; Ram = 0; Gpu = ''; GpuAt = -10.0 }
    # Ctrl+C does not kill the window but arrives as a key; -nostdin keeps ffmpeg from grabbing key presses
    if (-not $plainOut) { [Console]::TreatControlCAsInput = $true }
    try {
        $proc = Start-EncoderProcess $ffArgs
        $state.Proc = $proc
        $errors = $proc.StandardError.ReadToEndAsync()
        $pending = $proc.StandardOutput.ReadLineAsync()
        while ($true) {
            if ((Test-CancelKey) -or ($TestCancelAfter -gt 0 -and $sw.Elapsed.TotalSeconds -ge $TestCancelAfter)) {
                $script:cancelled = $true
                if (!$proc.HasExited) { $proc.Kill() }
                break
            }
            if (!$pending.Wait(100)) { continue }
            $line = $pending.Result
            if ($null -eq $line) { break }
            $pending = $proc.StandardOutput.ReadLineAsync()
            if ($line.StartsWith('out_time_us=')) {
                $us = 0.0
                if ([double]::TryParse($line.Substring(12), [Globalization.NumberStyles]::Float, $inv, [ref]$us) -and $us -ge 0) { $state.Cur = $us / 1000000 }
            } elseif ($line.StartsWith('speed=')) {
                # ‹2.41x› -> ‹2.4x›, ‹1.85e+03x› -> ‹1850x›
                $sv = 0.0
                if ([double]::TryParse($line.Substring(6).Trim().TrimEnd('x'), [Globalization.NumberStyles]::Float, $inv, [ref]$sv)) {
                    $fmt = '0.0'
                    if ($sv -ge 10) { $fmt = '0' }
                    $state.Spd = $sv.ToString($fmt, $inv) + 'x'
                }
            } elseif ($line.StartsWith('progress=')) {
                if ($line -eq 'progress=end' -and $total -gt 0) { $state.Cur = $total }
                $now = $sw.Elapsed.TotalSeconds
                $l1 = Get-ProgressText $state.Cur $total $state.Spd $now
                try { $l2 = Update-Resources $state $now } catch { $l2 = "" }
                Write-Block $l1 $l2 $state
                $state.Shown = $true
            }
        }
        $proc.WaitForExit()
        $code = $proc.ExitCode
        foreach ($msg in ($errors.Result -split "\r?\n")) {
            if ($Preset -in 'av1','av1sample' -and $msg -match '^Svt\[info\]') { continue }
            if ($msg) { $script:ffErrorCount++; Write-Host $msg -ForegroundColor Red }
        }
    } finally {
        if ($state.Proc) {
            if (!$state.Proc.HasExited) { $state.Proc.Kill(); $state.Proc.WaitForExit() }
            $state.Proc.Dispose()
        }
        if (-not $plainOut) { [Console]::TreatControlCAsInput = $false }
    }
    if ($state.Shown) { Write-Host '' }
    return $code
}

# Expected result length: for speed and trimming it differs from the source
function Get-OutputDuration([string]$src) {
    $d = 0.0
    try { $d = Get-Duration $src } catch { return 0.0 }
    if ($Preset -eq 'speed') { $d = $d / [double]::Parse($Value, $inv) }
    if ($Preset -eq 'afxpreview') { $d = [math]::Min(12.0,$d) }
    if ($Preset -eq 'av1sample') { $d = [math]::Min(10.0,$d) }
    if ($Preset -eq 'teaser') { $d = 12 }
    if ($Preset -eq 'tgsticker') { $d = [math]::Min($d, 3) }
    if ($Preset -eq 'boomerang') { $d = 2 * [math]::Min($d, 4) }
    if ($Preset -eq 'ringtone') { $d = [math]::Min($d, 30) }
    if ($Preset -eq 'slowed') { $d = $d / 0.85 }
    if ($Preset -eq 'nightcore') { $d = $d / 1.25 }
    if ($Preset -like 'trim*') {
        $from = 0.0; $to = $d
        if ($null -ne $trimStart) { $from = $trimStart }
        if ($null -ne $trimEnd) { $to = [math]::Min($trimEnd, $d) }
        $d = [math]::Max(0.0, $to - $from)
    }
    return $d
}

# Images and frames need no progress bar: they take a fraction of a second
$noProgress = @('image', 'ico', 'gray', 'upscale', 'downscale', 'irotate', 'frame', 'sheet', 'spectrum', 'web', 'squarecrop')

# ---------- Extra operations ----------
$audioExt = @('mp3', 'm4a', 'aac', 'flac', 'wav', 'ogg', 'opus', 'wma', 'ac3', 'dts', 'aiff', 'ape', 'wv', 'mka')
$script:lastOutput = ''        # the last created file/folder - for ‹Show in Explorer›
$script:ffErrorCount = 0       # how many error lines ffmpeg printed (for the file check)

# Audio without re-encoding if all tracks are already AAC (MP4 holds it as is), otherwise AAC 192 kbps
function Get-KeepAudioArgs([string]$src) {
    $codecs = @(Get-Streams $src 'a' | ForEach-Object { "$($_.codec_name)" })
    if ($codecs.Count -and -not ($codecs | Where-Object { $_ -ne 'aac' })) { return @('-c:a', 'copy', '-movflags', '+faststart') }
    return @('-c:a', 'aac', '-b:a', '192k', '-movflags', '+faststart')
}

# Stream number of the main video: the first video that is not a cover (attached_pic). $null = no video
function Get-MainVideoIndex([string]$src) {
    $json = (& $FFprobe -v error -select_streams v -show_entries 'stream=index:stream_disposition=attached_pic' -of json $src 2>$null) -join ''
    if (-not $json) { return $null }
    foreach ($s in @(($json | ConvertFrom-Json).streams)) { if ($s.disposition.attached_pic -ne 1) { return [int]$s.index } }
    return $null
}

# If an operation re-encodes the video and does not pick streams itself, ffmpeg would take one audio track,
# and for a video with a cover sometimes the cover itself. So explicitly: the main video and all audio tracks
# (if the result format holds audio and the audio is not removed)
function Add-StreamMaps($job, [string]$src) {
    $a = @($job.Args)
    if ($a -contains '-map' -or $a -contains '-filter_complex' -or $a -contains '-lavfi') { return $job }
    if (-not ($a -contains '-vf' -or $a -contains '-c:v' -or $a -contains '-frames:v')) { return $job }
    $main = Get-MainVideoIndex $src
    if ($null -eq $main) { return $job }
    $maps = @('-map', "0:$main")
    $ext = $job.Ext
    if (-not $ext) { $ext = $srcExt }
    if ($a -notcontains '-an' -and @('mp4', 'mkv', 'mov', 'm4v', 'webm', 'ts', 'avi') -contains $ext) { $maps += @('-map', '0:a?') }
    $job.Args = $maps + $a
    if ($job.Pass1) { $job.Pass1 = @('-map', "0:$main") + @($job.Pass1) }
    return $job
}

# H.264 and H.265 (and GPU encoders) do not accept an odd frame size (for example 641×361):
# when re-encoding, the size is rounded to even - a scale is appended to the operation filters
function Add-EvenSize($job) {
    $a = @($job.Args)
    $encoders = @('libx264', 'libx265', 'h264_nvenc', 'hevc_nvenc', 'h264_amf', 'hevc_amf', 'h264_qsv', 'hevc_qsv')
    if (-not ($a | Where-Object { $encoders -contains $_ })) { return $job }
    $i = [array]::IndexOf($a, '-vf')
    if ($i -ge 0) {
        if ($a[$i + 1] -notlike '*trunc(iw/2)*') { $a[$i + 1] = $a[$i + 1] + ',' + $evenSize }
    } elseif ($a -notcontains '-filter_complex' -and $a -notcontains '-lavfi') {
        $a = @('-vf', $evenSize) + $a
    }
    $job.Args = $a
    return $job
}

# Whether the image has transparency (alpha channel or palette)
function Test-HasAlpha([string]$src) {
    $pf = "$(& $FFprobe -v error -select_streams v:0 -show_entries stream=pix_fmt -of csv=p=0 $src 2>$null)".Trim()
    return ($pf -match '^(rgba|bgra|argb|abgr|ya8|ya16|yuva|gbrap|pal8|rgba64|bgra64)')
}

# Current rotation from the metadata (degrees counterclockwise; phones write, for example, -90)
function Get-Rotation([string]$src) {
    $r = "$(& $FFprobe -v error -select_streams v:0 -show_entries stream_side_data=rotation -of csv=p=0 $src 2>$null)".Trim()
    $x = 0.0
    if ([double]::TryParse(($r -split '[,\s]')[0], [Globalization.NumberStyles]::Float, $inv, [ref]$x)) { return [int]$x }
    return 0
}

# Looks for black bars: runs up to a minute of video through cropdetect and takes the final crop
function Get-CropFilter([string]$src) {
    $dur = Get-Duration $src
    $from = Format-Num ([math]::Max(0, $dur * 0.1))
    $len = Format-Num ([math]::Min(60, [math]::Max(1, $dur * 0.8)))
    $last = ''
    & $FFmpeg -hide_banner -nostdin -ss $from -i $src -t $len -vf 'cropdetect=limit=24:round=2:reset=0' -an -sn -f null - 2>&1 | ForEach-Object {
        $m = [regex]::Match("$_", 'crop=(\d+:\d+:\d+:\d+)')
        if ($m.Success) { $last = $m.Groups[1].Value }
    }
    $info = Get-StreamInfo $src
    if (-not $last) { throw 'Could not detect the crop' }
    $p = $last.Split(':')
    if ([int]$p[0] -ge $info.W - 4 -and [int]$p[1] -ge $info.H - 4) { throw 'No black bars found' }
    return $last
}

# Subtitle file next to the video: ‹name.srt› or ‹name.en.srt› (srt, ass, ssa, vtt)
function Find-SubSidecar([string]$src) {
    $dir = [IO.Path]::GetDirectoryName($src)
    $base = [IO.Path]::GetFileNameWithoutExtension($src)
    Get-ChildItem -LiteralPath $dir -File | Where-Object {
        $_.Extension.ToLower() -in @('.srt', '.ass', '.ssa', '.vtt') -and ($_.BaseName -eq $base -or $_.BaseName.StartsWith("$base."))
    } | Sort-Object Name | Select-Object -First 1 -ExpandProperty FullName
}

# File streams of one type (a = audio, s = subtitles) with language and title
function Get-Streams([string]$src, [string]$type) {
    $json = (& $FFprobe -v error -select_streams $type -show_entries 'stream=index,codec_name,channels,sample_rate,bit_rate:stream_tags=language,title,name,handler_name' -of json $src 2>$null) -join ''
    if (-not $json) { return @() }
    return @(($json | ConvertFrom-Json).streams)
}

$langNames = @{ 'rus' = 'Russian'; 'ru' = 'Russian'; 'eng' = 'English'; 'en' = 'English'; 'jpn' = 'Japanese'; 'ja' = 'Japanese'; 'ukr' = 'Ukrainian'; 'deu' = 'German'; 'ger' = 'German'; 'fra' = 'French'; 'fre' = 'French'; 'spa' = 'Spanish'; 'ita' = 'Italian'; 'kor' = 'Korean'; 'chi' = 'Chinese'; 'zho' = 'Chinese'; 'und' = 'language not set' }
# Track name: title (MKV and others), name (MP4 from OBS - the udta/name box) or handler_name.
# Service names like ‹SoundHandler› do not count as a name
function Get-StreamName($s) {
    $name = "$($s.tags.title)".Trim()
    if (-not $name) { $name = "$($s.tags.name)".Trim() }
    if (-not $name) { $name = "$($s.tags.handler_name)".Trim() }
    if ($name -match '(?i)sound ?handler|media handler|core media|iso media|audio handler|video handler|subtitle handler') { $name = '' }
    return $name
}
function Format-Stream($s, [int]$num) {
    $lang = "$($s.tags.language)"
    if ($lang -eq 'und') { $lang = '' }
    if ($langNames.ContainsKey($lang)) { $lang = $langNames[$lang] }
    $name = Get-StreamName $s
    $head = "$num)"
    if ($name) { $head += " $name" }
    $parts = @("$head")
    $tech = @($s.codec_name)
    if ($s.sample_rate) { $tech += "$($s.sample_rate) Hz" }
    switch ("$($s.channels)") { '' { } '1' { $tech += 'mono' } '2' { $tech += 'stereo' } '6' { $tech += '5.1' } '8' { $tech += '7.1' } default { $tech += "$($s.channels) ch." } }
    if ($s.bit_rate -and "$($s.bit_rate)" -match '^[0-9]+$') { $tech += "$([math]::Round([double]$s.bit_rate / 1000)) kbps" }
    $parts += ($tech -join ', ')
    if ($lang) { $parts += $lang }
    return ($parts -join ' · ')
}

# When copying, ffmpeg loses the names of MP4 audio tracks, so every track of the result gets its name
# written explicitly (ffmpeg puts it into the same name box). $order = source track numbers (from 1) in output order
function Get-TrackNameArgs([string]$src, [int[]]$order) {
    $tracks = @(Get-Streams $src 'a')
    if (-not $order) { $order = @(1..$tracks.Count) }
    $a = @()
    for ($i = 0; $i -lt $order.Count; $i++) {
        $k = $order[$i]
        if ($k -lt 1 -or $k -gt $tracks.Count) { continue }
        $name = Get-StreamName $tracks[$k - 1]
        if ($name) { $a += @("-metadata:s:a:$i", "title=$name") }
    }
    return $a
}
# Whether all audio tracks go to the result in their original order (-map 0 or -map 0:a?)
function Test-KeepsAllAudio($a) {
    $a = @($a)
    for ($i = 0; $i -lt $a.Count - 1; $i++) { if ($a[$i] -eq '-map' -and @('0', '0:a', '0:a?') -contains $a[$i + 1]) { return $true } }
    return $false
}

# ‹1 3›, ‹1,3›, ‹2-4› -> track numbers in the order entered, without repeats; empty if written wrong
function ConvertTo-TrackList([string]$text, [int]$max) {
    $list = New-Object System.Collections.Generic.List[int]
    foreach ($part in ($text -split '[ ,;]+')) {
        if (-not $part) { continue }
        if ($part -match '^([0-9]+)-([0-9]+)$') {
            if ([double]$matches[1] -gt $max -or [double]$matches[2] -gt $max) { return @() }
            $a = [int]$matches[1]; $b = [int]$matches[2]
            if ($a -gt $b) { $a, $b = $b, $a }
            for ($i = $a; $i -le $b; $i++) { if (-not $list.Contains($i)) { $list.Add($i) } }
        } elseif ($part -match '^[0-9]+$') {
            if (-not $list.Contains([int]$part)) { $list.Add([int]$part) }
        } else { return @() }
    }
    foreach ($i in $list) { if ($i -lt 1 -or $i -gt $max) { return @() } }
    return $list.ToArray()
}
# Asks for track numbers until they are entered correctly. -AllowEmpty: an empty answer = all tracks (returns an empty list)
function Read-TrackList([string]$label, [int]$max, [switch]$AllowEmpty) {
    while ($true) {
        $answer = (Read-Host $label).Trim()
        if ($AllowEmpty -and -not $answer) { return @() }
        $list = @(ConvertTo-TrackList $answer $max)
        if ($list.Count) { return $list }
        Write-Host "  Numbers from 1 to $max are needed, for example ‹1 3› or ‹2-4›" -ForegroundColor Red
    }
}

# Which audio tracks to take: a list with names, one answer for all selected files. An empty answer = all tracks
function Request-Tracks([string]$src, $tracks, [string]$hint, [string]$label) {
    if ($TracksChoice -and $null -eq $script:pickedTracks) {
        if ($TracksChoice -eq 'all') { $script:pickedTracks = @() }
        else {
            $script:pickedTracks = @(ConvertTo-TrackList $TracksChoice $tracks.Count)
            if (!$script:pickedTracks.Count) { throw 'Invalid track selection' }
        }
    }
    if ($null -eq $script:pickedTracks -and $tracks.Count -le 1) { return 1 }
    if ($null -eq $script:pickedTracks) {
        Write-Host ''
        Write-Host "Audio tracks in ‹$([IO.Path]::GetFileName($src))›:" -ForegroundColor White
        for ($t = 0; $t -lt $tracks.Count; $t++) { Write-Host "  $(Format-Stream $tracks[$t] ($t + 1))" }
        Write-Host "  $hint" -ForegroundColor DarkGray
        $script:pickedTracks = @(Read-TrackList $label $tracks.Count -AllowEmpty)
    }
    $keep = @($script:pickedTracks)
    if (-not $keep.Count) { $keep = @(1..$tracks.Count) }
    foreach ($k in $keep) { if ($k -gt $tracks.Count) { throw "There is no track number $k" } }
    return $keep
}

# Audio from a file with several audio tracks: each picked track becomes its own file ‹name (track name).ext›.
# The numbers are asked once for all selected files
function Invoke-AudioExtract([string]$src) {
    $tracks = @(Get-Streams $src 'a')
    $f = $audioFormats[$Value]
    $keep = @(Request-Tracks $src $tracks 'Each picked track becomes its own file. You can type ‹1 3› or ‹2-4›, Enter = all.' 'Which ones to extract (numbers)')
    $dir = Get-OutDir ([IO.Path]::GetDirectoryName($src))
    $base = [IO.Path]::GetFileNameWithoutExtension($src)
    $dur = Get-Duration $src
    $made = 0
    foreach ($k in $keep) {
        if ($k -gt $tracks.Count) { Write-Host "  There is no track number $k - skipping" -ForegroundColor Yellow; continue }
        $s = $tracks[$k - 1]
        $name = Get-StreamName $s
        $label = $name
        if (-not $label) { $label = "track $k" }
        foreach ($c in [IO.Path]::GetInvalidFileNameChars()) { $label = $label.Replace([string]$c, '_') }
        $out = New-Output (Get-FreePath $dir "$base ($label)" $f[0])
        Write-Host "  $(Format-Stream $s $k)  ->  $([IO.Path]::GetFileName($script:owned[$out]))"
        $a = @('-n', '-i', $src, '-vn', '-map', "0:a:$($k - 1)") + $f[1]
        if ($name) { $a += @('-metadata', "title=$name") }
        $code = Invoke-FFmpeg ($a + @($out)) $dur
        if ($script:cancelled -or $code -ne 0 -or !(Test-Output $out 'a:0')) {
            if (Test-Path -LiteralPath $out) { Remove-Item -LiteralPath $out -Force -ErrorAction SilentlyContinue }
            if ($script:cancelled) { return 1 }
            continue
        }
        Publish-Output $out
        $made++
    }
    if ($made -ne $keep.Count) { Write-Warning "Extracted $made of $($keep.Count) audio tracks"; return 1 }
    return 0
}

# Extract all subtitles to separate files next to the video
function Invoke-SubsExtract([string]$src) {
    $subs = Get-Streams $src 's'
    if ($subs.Count -eq 0) { Write-Host '  The file has no subtitles' -ForegroundColor Yellow; return 1 }
    $dir = Get-OutDir ([IO.Path]::GetDirectoryName($src))
    $base = [IO.Path]::GetFileNameWithoutExtension($src)
    $made = 0
    $k = 0
    foreach ($s in $subs) {
        $k++
        $codec = "$($s.codec_name)"
        $ext = ''; $c = @('-c:s', 'copy')
        switch ($codec) {
            'subrip'            { $ext = 'srt' }
            'mov_text'          { $ext = 'srt'; $c = @('-c:s', 'srt') }
            'ass'               { $ext = 'ass' }
            'ssa'               { $ext = 'ass' }
            'webvtt'            { $ext = 'vtt' }
            'hdmv_pgs_subtitle' { $ext = 'sup' }
        }
        if (-not $ext) { Write-Host "  $(Format-Stream $s $k) — this format cannot be extracted, skipping" -ForegroundColor Yellow; continue }
        $tag = "$($s.tags.language)"
        if ($tag -notmatch '^[a-zA-Z]{2,3}(-[a-zA-Z0-9]{1,8})*$' -or $tag -eq 'und') { $tag = "$k" }
        $out = New-Output (Get-FreePath $dir "$base.$tag" $ext)
        & $FFmpeg -hide_banner -v error -nostdin -n -i $src -map "0:$($s.index)" @c $out
        if ($LASTEXITCODE -eq 0 -and (Test-Path -LiteralPath $out)) {
            Write-Host "  $(Format-Stream $s $k)  ->  $([IO.Path]::GetFileName($script:owned[$out]))"
            Publish-Output $out
            $made++
        }
    }
    if ($made -ne @($subs).Count) { Write-Warning "Extracted $made of $(@($subs).Count) subtitle tracks"; return 1 }
    return 0
}

# Split into N-minute parts without re-encoding
function Invoke-Split([string]$src) {
    $dir = Get-OutDir ([IO.Path]::GetDirectoryName($src))
    $base = [IO.Path]::GetFileNameWithoutExtension($src)
    $ext = [IO.Path]::GetExtension($src).TrimStart('.').ToLower()
    $work = Join-Path $dir ([guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($work)
    try {
        $pattern = Join-Path ($work.Replace('%','%%')) "part-%02d.$ext"
        $code = Invoke-FFmpeg (@('-n','-i',$src,'-map','0','-c','copy') + @(Get-TrackNameArgs $src) + @('-f','segment','-segment_time',(Format-Num ($splitMin * 60)),'-reset_timestamps','1','-segment_start_number','1',$pattern)) (Get-Duration $src)
        $parts = @(Get-ChildItem -LiteralPath $work -File | Sort-Object Name)
        if ($code -ne 0 -or $script:cancelled -or !$parts.Count) { return 1 }
        $k = 1
        do {
            $prefix = $base
            if ($k -gt 1) { $prefix += " ($k)" }
            $targets = @($parts | ForEach-Object { Join-Path $dir "$prefix (part $($_.BaseName.Substring(5))).$ext" })
            $k++
        } while ($targets | Where-Object { Test-Path -LiteralPath $_ })
        for ($i=0; $i -lt $parts.Count; $i++) { [IO.File]::Move($parts[$i].FullName,$targets[$i]) }
        $script:lastOutput = $targets[0]
        Write-Host "  Parts created: $($parts.Count)" -ForegroundColor Green
        return 0
    } finally {
        Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# Frames every N seconds - to a separate folder
function Invoke-Frames([string]$src) {
    $dir = Get-OutDir ([IO.Path]::GetDirectoryName($src))
    $base = [IO.Path]::GetFileNameWithoutExtension($src)
    $folder = Join-Path $dir "$base (frames)"
    $k = 2
    while (Test-Path -LiteralPath $folder) { $folder = Join-Path $dir "$base (frames $k)"; $k++ }
    $destination = $folder
    $folder = Join-Path $dir ([guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $folder -ErrorAction Stop | Out-Null
    $code = Invoke-FFmpeg @('-n', '-i', $src, '-map', "0:$(Get-MainVideoIndex $src)", '-vf', "fps=1/$(Format-Num $framesSec)", '-q:v', '2', (Join-Path ($folder.Replace('%','%%')) 'frame %04d.jpg')) (Get-Duration $src)
    if ($script:cancelled -or $code -ne 0) {
        Start-Sleep -Milliseconds 300
        Remove-Item -LiteralPath $folder -Recurse -ErrorAction SilentlyContinue
        return 1
    }
    $count = @(Get-ChildItem -LiteralPath $folder -File).Count
    if (!$count) { [IO.Directory]::Delete($folder); return 1 }
    [IO.Directory]::Move($folder,$destination)
    $folder = $destination
    Write-Host "  Frames saved: $count  ->  folder ‹$([IO.Path]::GetFileName($folder))›" -ForegroundColor Green
    $script:lastOutput = $folder
    return 0
}

# File check: full decode, every error is printed
function Invoke-Check([string]$src) {
    $script:ffErrorCount = 0
    $code = Invoke-FFmpeg @('-i', $src, '-map', '0:v?', '-map', '0:a?', '-f', 'null', '-') (Get-OutputDuration $src)
    if ($script:cancelled) { return 1 }
    if ($code -eq 0 -and $script:ffErrorCount -eq 0) { Write-Host '  No errors found - the file is intact' -ForegroundColor Green; return 0 }
    Write-Host "  Errors found: $($script:ffErrorCount) - the file is damaged (some parts may not play)" -ForegroundColor Red
    return 1
}

# Short teaser: 6 clips of 2 seconds, evenly spread over the whole video
function Get-TeaserFilter([double]$dur) {
    $parts = @()
    for ($k = 0; $k -lt 6; $k++) {
        $t = $dur * (0.08 + 0.84 * $k / 5) - 1
        $parts += "between(t,$(Format-Num $t),$(Format-Num ($t + 2)))"
    }
    return ($parts -join '+')
}

# ---------- Fit into a size limit (Discord, Catbox, custom size) ----------
# Value = ‹target:mode:codec›, for example discord20:auto:h264.
#   target - discord20 | discord10 | catbox | custom (ask) | a number of megabytes
#   mode   - auto (balanced) | smooth (keep 60 fps) | sharp (30 fps, higher resolution)
#   codec  - h264 | h265; CPU or graphics card by the Encoder setting
$fitTargets = @{ 'discord20' = @(20, 'Discord 20 MB'); 'discord10' = @(10, 'Discord 10 MB'); 'catbox' = @(200, 'Catbox 200 MB') }
# How many bits per pixel a frame needs to look decent (H.265 is more efficient)
$fitBpp = @{ 'h264' = 0.05; 'h265' = 0.035 }
# Steps: short side of the frame and frame rate
$fitLadder = @(@(2160, 60), @(2160, 30), @(1440, 60), @(1440, 30), @(1080, 60), @(1080, 30), @(720, 60), @(720, 30),
               @(540, 60), @(540, 30), @(480, 60), @(480, 30), @(360, 60), @(360, 30), @(240, 30))

$fitMB = 0.0
$fitLabel = ''
if ($Preset -eq 'fit') {
    $fitTarget, $fitMode, $fitCodec = $Value.Split(':')
    if ($fitTargets.ContainsKey($fitTarget)) { $fitMB = $fitTargets[$fitTarget][0]; $fitLabel = $fitTargets[$fitTarget][1] }
    elseif ($fitTarget -ne 'custom') { $fitMB = [double]::Parse($fitTarget, $inv); $fitLabel = "up to $fitTarget MB" }
    else {
        while ($true) {
            $answer = (Read-Host 'How many megabytes the result should be (for example 25 or 49.5)').Trim().Replace(',', '.')
            $mb = 0.0
            if ([double]::TryParse($answer, [Globalization.NumberStyles]::Float, $inv, [ref]$mb) -and $mb -ge 1) { break }
            Write-Host '  A number of 1 or more is needed' -ForegroundColor Red
        }
        $fitMB = $mb
        $fitLabel = "up to $(Format-Num $mb) MB"
    }
}

# Source frame rate: ‹60000/1001› -> 59.94
function Get-Fps([string]$path) {
    $r = "$(& $FFprobe -v error -select_streams (Get-MainVideoIndex $path) -show_entries stream=avg_frame_rate -of csv=p=0 $path 2>$null)".Trim()
    $a, $b = $r.Split('/')
    $x = 0.0; $y = 1.0
    if ([double]::TryParse($a, [Globalization.NumberStyles]::Float, $inv, [ref]$x) -and $b -and [double]::TryParse($b, [Globalization.NumberStyles]::Float, $inv, [ref]$y) -and $x -gt 0 -and $y -gt 0) { return $x / $y }
    return 30.0
}

# Picks resolution and frame rate: the best step the bitrate is enough for
function Get-FitPlan([int]$w, [int]$h, [double]$fps, [double]$vKbps, [string]$mode, [double]$bppNeed) {
    $short = [math]::Min($w, $h)
    $aspect = [math]::Max($w, $h) / [math]::Max(1, $short)
    $seen = @{}
    $rungs = @()
    foreach ($r in $fitLadder) {
        $s = [math]::Min($r[0], $short)
        $f = [math]::Min($r[1], $fps)
        if ($mode -eq 'sharp' -and $r[1] -gt 30) { continue }
        $k = "$s/$([math]::Round($f, 2))"
        if ($seen.ContainsKey($k)) { continue }
        $seen[$k] = $true
        $rate = $s * $s * $aspect * $f
        $rungs += [pscustomobject]@{ Short = $s; Fps = $f; Rate = $rate; Bpp = $vKbps * 1000 / $rate; High = ($r[1] -gt 30) }
    }
    if ($mode -eq 'smooth') { $rungs = @($rungs | Sort-Object @{ e = { $_.High }; Descending = $true }, @{ e = { $_.Rate }; Descending = $true }) }
    else { $rungs = @($rungs | Sort-Object Rate -Descending) }
    foreach ($r in $rungs) { if ($r.Bpp -ge $bppNeed) { return $r } }
    return ($rungs | Sort-Object Rate | Select-Object -First 1)
}

# File size in the same megabytes as the limits (1 MB = 1 000 000 bytes), one decimal
function Format-MB([double]$bytes) { return ($bytes / 1000000).ToString('0.0', $inv) + ' MB' }

function Remove-PassLogs {
    Remove-Item -Path (Join-Path $env:TEMP "ffmpeg-2pass-$runId*") -ErrorAction SilentlyContinue
    Remove-Item -Path (Join-Path $env:TEMP "ffmpeg-x265-$runId*") -ErrorAction SilentlyContinue
    Remove-Item -Path (Join-Path $env:TEMP "ffmpeg-vidstab-$runId*") -ErrorAction SilentlyContinue
    Remove-Item -Path (Join-Path $env:TEMP "ffmpeg-sub-$runId*") -ErrorAction SilentlyContinue
    Remove-Item -Path (Join-Path $env:TEMP "ffmpeg-cover-$runId*") -ErrorAction SilentlyContinue
}

# Returns 0 = success, 'skip' — the file is already under the limit, otherwise an error code
function Invoke-Fit([string]$src, [string]$out) {
    $limit = $fitMB * 1000000
    $dur = Get-Duration $src
    $info = Get-StreamInfo $src
    $srcSize = (Get-Item -LiteralPath $src).Length
    if (!$script:pickedTracks.Count -and !$TracksChoice -and $srcSize -le $limit -and $src.ToLower().EndsWith('.mp4') -and $info.VCodec -eq 'h264') {
        Write-Host "  The file is already $(Format-MB $srcSize) - under the limit, nothing to compress" -ForegroundColor Green
        return 'skip'
    }
    $fps = Get-Fps $src
    $totalKbps = $limit * 0.97 * 8 / 1000 / $dur
    $tracks = @(Get-Streams $src 'a')
    $keep = @()
    if ($tracks.Count) { $keep = @(Request-Tracks $src $tracks 'Enter — all tracks' 'Which ones to keep (numbers)') }
    elseif ($script:pickedTracks.Count) { throw 'The file has no audio' }
    $aKbps = 0
    if ($tracks.Count) {
        if ($totalKbps -ge 4000) { $aKbps = 192 } elseif ($totalKbps -ge 1500) { $aKbps = 160 } elseif ($totalKbps -ge 600) { $aKbps = 128 } elseif ($totalKbps -ge 300) { $aKbps = 96 } else { $aKbps = 64 }
    }
    if ($keep.Count -gt 1) { $aKbps = [math]::Max(48, [int]($aKbps / $keep.Count)) }
    $vKbps = [math]::Floor($totalKbps - $aKbps * $keep.Count)
    if ($vKbps -lt 40) {
        Write-Host "  The video is too long ($(Format-Time ([math]::Floor($dur)))): even at the lowest quality it will not fit into $(Format-Num $fitMB) MB. Trim it first." -ForegroundColor Red
        return 1
    }
    $need = $fitBpp[$fitCodec]
    $fitGpu = Use-Gpu $fitCodec
    if ($fitGpu) { $need *= 1.2 }   # graphics card encoders are a bit less efficient than 2-pass x264/x265
    $plan = Get-FitPlan $info.W $info.H $fps $vKbps $fitMode $need

    $plan.Short = [math]::Max(2, [int]$plan.Short - ($plan.Short % 2))
    $vf = "scale=-2:$($plan.Short)"
    if ($info.W -lt $info.H) { $vf = "scale=$($plan.Short):-2" }
    if ($plan.Fps -lt $fps - 0.5) { $vf += ",fps=$(Format-Num $plan.Fps)" }
    $codecName = 'H.264'
    if ($fitCodec -eq 'h265') { $codecName = 'H.265' }
    $how = '2 passes, CPU'
    if ($fitGpu) { $how = 'graphics card' }
    Write-Host ("  Length {0} · limit {1} MB  ->  {2}p {3} fps · video {4} kbps · audio {5} kbps · {6} ({7})" -f (Format-Time ([math]::Floor($dur))), (Format-Num $fitMB), $plan.Short, [math]::Round($plan.Fps), $vKbps, ($aKbps * $keep.Count), $codecName, $how) -ForegroundColor DarkGray
    if ($plan.Bpp -lt $need / 2) { Write-Host '  The video is long for this limit - the quality will be low. If the picture matters, better trim it.' -ForegroundColor Yellow }

    $preset = 'medium'
    if ($fitMB -le 50) { $preset = 'slow' }   # small limits mean short clips, so time can be spent on quality
    $audio = @('-an')
    if ($aKbps -gt 0) { $audio = @('-c:a', 'aac', '-b:a', "${aKbps}k", '-ac', '2') }
    $common = @('-map', "0:$(Get-MainVideoIndex $src)", '-sn', '-dn', '-vf', $vf)
    foreach ($k in $keep) { $audio += @('-map',"0:a:$($k-1)") }
    if ($keep.Count) { $audio += @(Get-TrackNameArgs $src $keep) }

    for ($attempt = 1; $attempt -le 3; $attempt++) {
        $passes = @()
        if ($fitGpu) {
            $v = Get-GpuArgs $fitCodec -Kbps $vKbps
            $passes += , @(@('-y', '-i', $src) + $common + $v + $audio + @('-movflags', '+faststart', $out))
        } elseif ($fitCodec -eq 'h265') {
            # x265 writes its stats to a relative path (the colon in a ‹C:› path breaks the options)
            $stats = "ffmpeg-x265-$runId.log"
            $v = @('-c:v', 'libx265', '-preset', $preset, '-b:v', "${vKbps}k", '-tag:v', 'hvc1', '-pix_fmt', 'yuv420p')
            $passes += , @(@('-y', '-i', $src) + $common + $v + @('-x265-params', "pass=1:stats=${stats}:log-level=error", '-an', '-f', 'null', '-'))
            $passes += , @(@('-y', '-i', $src) + $common + $v + @('-x265-params', "pass=2:stats=${stats}:log-level=error") + $audio + @('-movflags', '+faststart', $out))
        } else {
            $log = Join-Path $env:TEMP "ffmpeg-2pass-$runId"
            $v = @('-c:v', 'libx264', '-preset', $preset, '-b:v', "${vKbps}k", '-pix_fmt', 'yuv420p', '-passlogfile', $log)
            $passes += , @(@('-y', '-i', $src) + $common + $v + @('-pass', '1', '-an', '-f', 'null', '-'))
            $passes += , @(@('-y', '-i', $src) + $common + $v + @('-pass', '2') + $audio + @('-movflags', '+faststart', $out))
        }

        $code = 0
        $oldDir = [Environment]::CurrentDirectory
        [Environment]::CurrentDirectory = $env:TEMP
        try {
            for ($p = 0; $p -lt $passes.Count -and $code -eq 0; $p++) {
                if ($passes.Count -gt 1) {
                    $what = 'analysis'
                    if ($p -eq 1) { $what = 'encoding' }
                    Write-Host "  Pass $($p + 1) of $($passes.Count) ($what)" -ForegroundColor DarkGray
                }
                $code = Invoke-FFmpeg $passes[$p] $dur
            }
        } finally {
            [Environment]::CurrentDirectory = $oldDir
            Remove-PassLogs
        }
        if ($code -ne 0 -or $script:cancelled) { return $code }

        $size = (Get-Item -LiteralPath $out).Length
        if ($size -le $limit * 0.985) {
            Write-Host "  Result: $(Format-MB $size) of $(Format-Num $fitMB) MB" -ForegroundColor Green
            return 0
        }
        # Did not fit (happens on very ‹heavy› scenes) - lower the bitrate proportionally and try again
        if ($attempt -eq 3) { break }
        $newKbps = [math]::Floor($vKbps * ($limit * 0.95 / $size))
        $why = 'over the limit'
        if ($size -le $limit) { $why = 'right at the limit, but a small margin is needed' }
        Write-Host "  Got $(Format-MB $size) - $why. Re-encoding at $newKbps kbps (attempt $($attempt + 1) of 3)" -ForegroundColor Yellow
        $vKbps = [math]::Max(30, $newKbps)
    }
    Write-Host "  Could not fit into $(Format-Num $fitMB) MB in 3 attempts" -ForegroundColor Red
    return 1
}

# A number from the user answer (or from -Value); asks until it is entered correctly
function Read-Number([string]$label, [double]$min, [double]$max) {
    while ($true) {
        $answer = (Read-Host $label).Trim().Replace(',', '.')
        $x = 0.0
        if ([double]::TryParse($answer, [Globalization.NumberStyles]::Float, $inv, [ref]$x) -and $x -ge $min -and $x -le $max) { return $x }
        Write-Host "  A number from $(Format-Num $min) to $(Format-Num $max) is needed" -ForegroundColor Red
    }
}
function Get-NumberSetting([string]$label, [double]$min, [double]$max) {
    $x = 0.0
    if ($Value -and [double]::TryParse($Value, [Globalization.NumberStyles]::Float, $inv, [ref]$x)) { return $x }
    return Read-Number $label $min $max
}

$splitMin = 0.0
$framesSec = 0.0
if ($Preset -eq 'split') { $splitMin = Get-NumberSetting 'How many minutes per part (for example 10)' 0.1 10000 }
if ($Preset -eq 'frames') { $framesSec = Get-NumberSetting 'Save a frame every how many seconds (for example 10)' 0.04 100000 }

# Video + music: two selected files - replace the audio or mix the music in the background (it loops)
if ($Preset -eq 'addaudio') {
    $vid = $Files | Where-Object { $videoExt -contains [IO.Path]::GetExtension($_).TrimStart('.').ToLower() } | Select-Object -First 1
    $aud = $Files | Where-Object { $audioExt -contains [IO.Path]::GetExtension($_).TrimStart('.').ToLower() } | Select-Object -First 1
    if ($Files.Count -ne 2 -or -not $vid -or -not $aud) {
        Write-Host 'Select exactly two files: one video and one music or audio file.' -ForegroundColor Red
        Finish 0 1 @($Files)
        return
    }
    $info = Get-StreamInfo $vid
    $dur = Get-Duration $vid
    $ext = 'mkv'
    if ($info.VCodec -in @('h264', 'hevc', 'av1', 'vp9')) { $ext = 'mp4' }
    $suffix = '(new audio)'
    $audioMap = @('-map', '1:a:0')
    if ($Value -eq 'mix' -and $info.ACodec) {
        $suffix = '(with music)'
        $audioMap = @('-filter_complex', '[1:a]volume=0.35[m];[0:a][m]amix=inputs=2:duration=first:dropout_transition=0:normalize=0[a]', '-map', '[a]')
    }
    $vdir = [IO.Path]::GetDirectoryName($vid)
    $out = New-Output (Get-FreePath (Get-OutDir $vdir) "$([IO.Path]::GetFileNameWithoutExtension($vid)) $suffix" $ext)
    Write-Host ''
    Write-Host "$([IO.Path]::GetFileName($vid)) + $([IO.Path]::GetFileName($aud))  ->  $([IO.Path]::GetFileName($script:owned[$out]))" -ForegroundColor White
    if ($Value -eq 'mix' -and -not $info.ACodec) { Write-Host '  The video has no audio of its own - just adding the music' -ForegroundColor DarkGray }
    $code = Invoke-FFmpeg (@('-n', '-i', $vid, '-stream_loop', '-1', '-i', $aud, '-map', "0:$(Get-MainVideoIndex $vid)") + $audioMap + @('-c:v', 'copy', '-c:a', 'aac', '-b:a', '192k', '-t', (Format-Num $dur), '-movflags', '+faststart', $out)) $dur
    if ($script:cancelled -or $code -ne 0 -or -not (Test-Path -LiteralPath $out)) {
        Start-Sleep -Milliseconds 300
        Remove-Item -LiteralPath $out -ErrorAction SilentlyContinue
        if (-not $script:cancelled) { Write-Host 'Error - the sources are untouched' -ForegroundColor Red }
        Finish 0 1 @($vid)
    } else { Publish-Output $out; Finish 1 1 @() }
    return
}

# Slideshow: the selected images in alphabetical order into an MP4 1920×1080, each shown for N seconds
# Collage: the selected images in alphabetical order into one - in a row (same height) or in a column (same width)
if ($Preset -eq 'collage') {
    $sorted = @($Files | Sort-Object)
    if ($sorted.Count -lt 2) { Write-Host 'Select at least two images' -ForegroundColor Red; Finish 0 1 @($Files); return }
    $sizes = @()
    foreach ($f in $sorted) {
        $wh = "$(& $FFprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0 $f 2>$null)".Trim().Split(',')
        $sizes += , @([int]$wh[0], [int]$wh[1])
    }
    $inputs = @(); $chain = ''; $labels = ''
    if ($Value -eq 'v') { $w = ($sizes | ForEach-Object { $_[0] } | Measure-Object -Minimum).Minimum; $fit = "scale=$([int]$w):-2" ; $stack = 'vstack' }
    else { $h = ($sizes | ForEach-Object { $_[1] } | Measure-Object -Minimum).Minimum; $fit = "scale=-2:$([int]$h)"; $stack = 'hstack' }
    for ($i = 0; $i -lt $sorted.Count; $i++) {
        $inputs += @('-i', $sorted[$i])
        $chain += "[$($i):v]$fit,setsar=1,format=rgba[v$i];"
        $labels += "[v$i]"
    }
    $allJpg = -not ($sorted | Where-Object { @('.jpg', '.jpeg') -notcontains [IO.Path]::GetExtension($_).ToLower() })
    $ext = $(if ($allJpg) { 'jpg' } else { 'png' })
    $graph = "$chain$($labels)$($stack)=inputs=$($sorted.Count)"
    if ($allJpg) { $graph += ',format=yuvj444p' }
    $first = $sorted[0]
    $label = $(if ($Value -eq 'v') { 'collage in a column' } else { 'collage in a row' })
    $out = New-Output (Get-FreePath (Get-OutDir ([IO.Path]::GetDirectoryName($first))) "$([IO.Path]::GetFileNameWithoutExtension($first)) ($label)" $ext)
    Write-Host ''
    Write-Host "Collage of $($sorted.Count) images  ->  $([IO.Path]::GetFileName($script:owned[$out]))" -ForegroundColor White
    $a = @('-hide_banner', '-v', 'error', '-nostdin', '-n') + $inputs + @('-filter_complex', $graph, '-frames:v', '1', '-update', '1')
    if ($allJpg) { $a += @('-q:v', '2') }
    & $FFmpeg @a $out
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $out)) {
        Remove-Item -LiteralPath $out -ErrorAction SilentlyContinue
        Write-Host 'Error - the sources are untouched' -ForegroundColor Red
        Finish 0 1 @($first)
    } else { Publish-Output $out; Finish 1 1 @() }
    return
}

if ($Preset -eq 'slideshow') {
    $sec = Get-NumberSetting 'How many seconds to show each image (for example 3)' 0.1 3600
    $sorted = @($Files | Sort-Object)
    $first = $sorted[0]
    $out = New-Output (Get-FreePath (Get-OutDir ([IO.Path]::GetDirectoryName($first))) "$([IO.Path]::GetFileNameWithoutExtension($first)) (slideshow)" 'mp4')
    $work = Join-Path $env:TEMP ([guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($work)
    $code = 1
    try {
        $vf = 'scale=1920:1080:force_original_aspect_ratio=decrease,pad=1920:1080:(ow-iw)/2:(oh-ih)/2:color=black,setsar=1,format=rgb24'
        $count = 0
        foreach ($photo in $sorted) {
            $count++
            $slide = Join-Path $work ('{0:D6}.png' -f $count)
            $code = Invoke-FFmpeg @('-n','-i',$photo,'-vf',$vf,'-frames:v','1','-update','1',$slide) 0
            if ($code -ne 0 -or $script:cancelled -or ![IO.File]::Exists($slide)) { $code=1; break }
        }
        if ($code -eq 0) {
            $duration = $sorted.Count * $sec
            $fps = '100000/' + [long][math]::Round($sec * 100000)
            $code = Invoke-FFmpeg (@('-n','-framerate',$fps,'-i',(Join-Path $work '%06d.png'),'-vf','fps=30,format=yuv420p','-t',(Format-Num $duration)) + (Get-VideoArgs 20) + @('-movflags','+faststart',$out)) $duration
            if ($code -eq 0 -and !$script:cancelled -and [math]::Abs((Get-Duration $out) - $duration) -gt 0.05) { $code=1 }
        }
    } finally { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
    if ($script:cancelled -or $code -ne 0 -or -not (Test-Path -LiteralPath $out)) {
        Start-Sleep -Milliseconds 300
        Remove-Item -LiteralPath $out -ErrorAction SilentlyContinue
        if (-not $script:cancelled) { Write-Host 'Error - the sources are untouched' -ForegroundColor Red }
        Finish 0 1 @($first)
    } else { Publish-Output $out; Finish 1 1 @() }
    return
}

# Join: all selected files in alphabetical order into one, without re-encoding
if ($Preset -eq 'concat') {
    $sorted = @($Files | Sort-Object)
    $first = $sorted[0]
    $ext = [IO.Path]::GetExtension($first).TrimStart('.').ToLower()
    $out = New-Output (Get-FreePath (Get-OutDir ([IO.Path]::GetDirectoryName($first))) "$([IO.Path]::GetFileNameWithoutExtension($first)) (joined)" $ext)
    $list = Join-Path $env:TEMP "ffmpeg-concat-$runId.txt"
    $bs = [string][char]92
    # In the ffmpeg list the path is in single quotes; an apostrophe inside is written as '\''
    $lines = $sorted | ForEach-Object { "file '" + ($_.Replace($bs, '/').Replace("'", "'" + $bs + "''")) + "'" }
    [IO.File]::WriteAllLines($list, [string[]]$lines, (New-Object Text.UTF8Encoding $false))
    Write-Host ''
    Write-Host "Joining $($sorted.Count) files  ->  $([IO.Path]::GetFileName($script:owned[$out]))" -ForegroundColor White
    $sorted | ForEach-Object { Write-Host "  $([IO.Path]::GetFileName($_))" }
    $total = 0.0
    foreach ($f in $sorted) { try { $total += Get-Duration $f } catch { } }
    $code = Invoke-FFmpeg @('-n', '-f', 'concat', '-safe', '0', '-i', $list, '-map', '0', '-c', 'copy', $out) $total
    Remove-Item -LiteralPath $list -ErrorAction SilentlyContinue
    if ($script:cancelled) {
        Remove-Item -LiteralPath $out -ErrorAction SilentlyContinue
        Write-Host 'The unfinished file is deleted, the sources are untouched.' -ForegroundColor Yellow
        Finish 0 1 @()
        return
    }
    if ($code -ne 0 -or -not (Test-Path -LiteralPath $out)) {
        Remove-Item -LiteralPath $out -ErrorAction SilentlyContinue
        Write-Host 'Error: the files probably have different parameters (codec, resolution, frame rate). Convert them to one format first.' -ForegroundColor Red
        Finish 0 1 @($first)
    } else { Publish-Output $out; Finish 1 1 @() }
    return
}

if ($Preset -in @('gallery','compare','scenes','montage','pano')) {
    try {
        $ErrorActionPreference = 'Stop'
        Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase
        if ($Preset -eq 'pano') {
            if ($Files.Count -ne 1) { throw 'Select one video' }
            . (Join-Path $PSScriptRoot 'pano.ps1') -SourceFile $Files[0]
        } elseif ($Preset -eq 'montage') {
            . (Join-Path $PSScriptRoot 'montage.ps1') -Sources $Files
        } elseif ($Preset -eq 'scenes') {
            if ($Files.Count -ne 1) { throw 'Select one video' }
            . (Join-Path $PSScriptRoot 'scenes.ps1') -SourceFile $Files[0]
        } elseif ($Preset -eq 'compare') {
            . (Join-Path $PSScriptRoot 'compare.ps1') -Sources $Files
        } else {
            . (Join-Path $PSScriptRoot 'gallery.ps1') -SourceFile $Files[0]
        }
    } catch {
        if ($NoPause) { throw }
        [void][Windows.MessageBox]::Show($_.Exception.Message,'FFmpeg','OK','Error')
        exit 1
    }
    exit 0
}

$n = $Files.Count
$ok = 0
$failed = @()
$i = 0
foreach ($src in $Files) {
    $i++
    $dir = [IO.Path]::GetDirectoryName($src)
    $base = [IO.Path]::GetFileNameWithoutExtension($src)
    $srcExt = [IO.Path]::GetExtension($src).TrimStart('.').ToLower()
    $out = $null
    try {
        $job = Get-Job $src $srcExt
        $ext = $job.Ext
        if (-not $ext) { $ext = $srcExt }

        $replace = $replaceMode -and $job.Replace
        if ($replace) {
            $final = Join-Path $dir "$base.$ext"
            if ((Test-Path -LiteralPath $final) -and ($final -ne $src)) {
                Write-Host ''
                Write-Host "[$i/$n] $base.$srcExt — skipped: $base.$ext already exists next to it" -ForegroundColor Yellow
                $failed += $src
                continue
            }
        } else {
            $name = $base
            if ($job.Suffix) { $name = "$base $($job.Suffix)" }
            $final = Get-FreePath (Get-OutDir $dir) $name $ext
        }
        if (!$job.Custom -or $job.Custom -eq 'fit') { $out = New-Output $final }

        Write-Host ''
        $label = [IO.Path]::GetFileName($final)
        if ($job.OutLabel) { $label = $job.OutLabel }
        Write-Host "[$i/$n] $base.$srcExt  ->  $label" -ForegroundColor White
        if ($job.Note) { Write-Host "  $($job.Note)" -ForegroundColor DarkGray }
        $code = 0
        if (-not $job.Custom -and $videoExt -contains $srcExt) { $job = Add-EvenSize (Add-StreamMaps $job $src) }
        if ($job.Custom) {
            switch ($job.Custom) {
                'fit'    { $r = Invoke-Fit $src $out }
                'subsx'  { $r = Invoke-SubsExtract $src }
                'audiox' { $r = Invoke-AudioExtract $src }
                'split'  { $r = Invoke-Split $src }
                'frames' { $r = Invoke-Frames $src }
                'check'  { $r = Invoke-Check $src }
            }
            if ("$r" -eq 'skip') { $ok++; continue }
            if ($job.Custom -ne 'fit') {
                # these operations create (and on cancel remove) their own files
                if ($script:cancelled) {
                    Write-Host 'Cancelled, unfinished files deleted, the source is untouched.' -ForegroundColor Yellow
                    break
                }
                if ("$r" -eq '0') { $ok++ } else { $failed += $src }
                continue
            }
            $code = [int]$r
        } elseif ($noProgress -contains $Preset) {
            & $FFmpeg -hide_banner -v error -nostdin -n @($job.InArgs) -i $src @($job.Args) $out
            $code = $LASTEXITCODE
        } else {
            if ($Preset -ne 'pickaudio' -and (Test-KeepsAllAudio $job.Args)) { $job.Args = @($job.Args) + @(Get-TrackNameArgs $src) }
            $total = Get-OutputDuration $src
            if ($job.Pass1) {
                Write-Host '  Pass 1 of 2 (analysis)' -ForegroundColor DarkGray
                $code = Invoke-FFmpeg (@('-y') + @($job.InArgs) + @('-i', $src) + @($job.Pass1) + @('-')) $total
                if ($code -eq 0) { Write-Host '  Pass 2 of 2 (encoding)' -ForegroundColor DarkGray }
            }
            if ($code -eq 0) {
                $code = Invoke-FFmpeg (@('-n') + @($job.InArgs) + @('-i', $src) + @($job.Args) + @($out)) $total
                # Hardware can pass the probe yet reject this resolution or input.
                if ($job.Av1Gpu -and $code -ne 0 -and !$script:cancelled) {
                    Write-Host 'GPU encoding failed for this file. Retrying on CPU.' -ForegroundColor Yellow
                    [IO.File]::Delete($out)
                    $job = Get-Av1Job $job $src -CpuOnly
                    Write-Host "  $($job.Note)" -ForegroundColor DarkGray
                    $job.Args += @(Get-TrackNameArgs $src)
                    $code = Invoke-FFmpeg (@('-n') + @($job.InArgs) + @('-i',$src) + @($job.Args) + @($out)) $total
                }
            }
        }
        if ($script:cancelled) {
            Start-Sleep -Milliseconds 300   # let ffmpeg release the file
            Remove-Item -LiteralPath $out -ErrorAction SilentlyContinue
            Write-Host 'The unfinished file is deleted, the source is untouched.' -ForegroundColor Yellow
            if ($i -lt $n) { Write-Host "The remaining files ($($n - $i)) were not processed." -ForegroundColor Yellow }
            break
        }
        if ($code -ne 0 -or -not (Test-Path -LiteralPath $out)) {
            Remove-Item -LiteralPath $out -ErrorAction SilentlyContinue
            Write-Host 'Error - the source is untouched' -ForegroundColor Red
            $failed += $src
            continue
        }
        $kind = ''
        if ($videoExt -contains $srcExt -and $videoExt -contains $ext) { $kind = 'V:0' }
        elseif ($audioExt -contains $ext -or $Preset -in @('extract','ringtone')) { $kind = 'a:0' }
        if (!(Test-Output $out $kind)) { throw 'Empty output file' }
        if ($Preset -eq 'afx') {
            if (!(Test-Output $out 'a:0') -or @(Get-Streams $src 'a').Count -ne @(Get-Streams $out 'a').Count) { throw 'Some audio tracks are missing' }
        }
        if ($Preset -in @('av1','av1sample')) { Assert-Av1Output $job $out $src }
        if ($Preset -eq 'sdr') { Assert-SdrOutput $out $src }
        if ($replace -and $kind -eq 'V:0' -and $Preset -ne 'mute' -and @(Get-Streams $src 'a').Count -and !(Test-Output $out 'a:0')) {
            throw 'The file has no audio'
        }
        if ($replace) {
            $saved = Join-Path $dir ('.original-' + [guid]::NewGuid().ToString('N') + '.' + $srcExt)
            [IO.File]::Move($src,$saved)
            try { Publish-Output $out }
            catch {
                [IO.File]::Move($saved,$src)
                throw
            }
            try {
                # Recycle under the original name, including same-extension replacements.
                $holding = Join-Path $dir ([guid]::NewGuid().ToString('N'))
                [void][IO.Directory]::CreateDirectory($holding)
                $old = Join-Path $holding ([IO.Path]::GetFileName($src))
                [IO.File]::Move($saved,$old)
                $saved = $old
                Send-ToRecycleBin $saved
                [IO.Directory]::Delete($holding)
            } catch { Write-Warning "Original saved here: $saved"; $failed += $src; continue }
        } else { Publish-Output $out }
        $ok++
        if ($Preset -in @('av1sample','afxpreview','fxpreview','sdrpreview') -and !$NoPause) {
            try { Invoke-Item -LiteralPath $final -ErrorAction Stop } catch { Write-Warning $final }
        }
    } catch {
        Write-Host "$src — $($_.Exception.Message)" -ForegroundColor Red
        $failed += $src
        if ($script:cancelled) { break }
    } finally { Remove-PassLogs }
}

Finish $ok $n $failed
