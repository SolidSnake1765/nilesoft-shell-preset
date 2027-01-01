"""Exercise the actual WPF window off-screen in Windows PowerShell 5.1."""
import json
import os
from pathlib import Path
import shutil
import subprocess as sp
import tempfile

root = Path(__file__).resolve().parents[1]
ff = Path(shutil.which('ffmpeg.exe'))
driver = Path(__file__).with_name('gallery-driver.ps1').read_text('utf-8-sig')


def exercise(folder, lang, src, case, expected):
    imports = root / 'config' / lang / 'imports'
    menu = (imports / 'ffmpeg.nss').read_text('utf8')
    assert menu.count('-Preset gallery ') == 1 and menu.count('// FX|') == 54
    shutil.copyfile(imports / 'ffmpeg.nss', folder / 'ffmpeg.nss')
    for name in ('ffmpeg-run.ps1', 'gallery.ps1'):
        script = (imports / name).read_text('utf-8-sig')
        if name == 'gallery.ps1':
            anchor = '    [void]$window.ShowDialog()'
            assert script.count(anchor) == 1
            script = script.replace(anchor, driver + '\n' + anchor)
        else:
            anchor = '$cfg = Get-ItemProperty -Path $RegKey -ErrorAction SilentlyContinue'
            assert script.count(anchor) == 1
            script = script.replace(anchor, "$cfg = @{Mode='replace'; Encoder='cpu'}")
        (folder / name).write_text(script, encoding='utf-8-sig')
    before = src.read_bytes()
    proc = sp.run(['powershell.exe', '-NoProfile', '-NonInteractive', '-STA', '-ExecutionPolicy', 'Bypass',
                   '-File', folder / 'ffmpeg-run.ps1', '-FFmpeg', ff, '-Preset', 'gallery', '-NoPause', src],
                  env=dict(os.environ, TEMP=str(folder), TMP=str(folder), NSS_CASE=case),
                  capture_output=True, timeout=85)
    log = (proc.stdout + proc.stderr).decode('utf8', 'replace')
    assert proc.returncode == 0 and 'SUCCESS ' + expected in log and 'FAILED' not in log, log
    assert before == src.read_bytes()
    assert not list(folder.glob('NSS-Gallery-*')) and not list(folder.glob('.nss-*'))
    print(lang, case, expected, 'OK', flush=True)


with tempfile.TemporaryDirectory(prefix='NSS WPF [фото] ') as scratch:
    folder = Path(scratch)
    video = folder / 'видео [1].mkv'
    photo = folder / "test's picture.png"
    bad = folder / 'broken.png'
    bad.write_bytes(b'broken')
    sp.run([ff, '-v', 'error', '-f', 'lavfi', '-i', 'testsrc2=s=480x270:d=4:r=8', '-f', 'lavfi', '-i',
            'anullsrc=d=4', '-map', '0:v', '-map', '1:a', '-map', '1:a', '-c:a', 'aac', '-c:v', 'libx264', video], check=True)
    sp.run([ff, '-v', 'error', '-i', video, '-frames:v', '1', '-update', '1', photo], check=True)
    exercise(folder, 'ru', bad, 'bad', 'bad input')
    exercise(folder, 'en', video, 'early', 'early close')
    saved = folder / (photo.stem + ' (FX ibm 63%).png')
    saved.write_bytes(b'preserve')
    exercise(folder, 'ru', photo, 'small', '50')
    assert saved.read_bytes() == b'preserve'
    result = folder / (saved.stem + ' (2).png')
    assert result.read_bytes() != photo.read_bytes()
    # Compare the saved intensity with the same effect at 100% and the original.
    sp.run(['powershell.exe', '-NoProfile', '-NonInteractive', '-ExecutionPolicy', 'Bypass',
            '-File', folder / 'ffmpeg-run.ps1', '-FFmpeg', ff, '-Preset', 'fx', '-Value', 'ibm',
            '-NoPause', photo], check=True)

    def pixels(path):
        return sp.check_output([ff, '-v', 'error', '-i', path, '-frames:v', '1',
                                '-pix_fmt', 'rgb24', '-f', 'rawvideo', '-'])

    original, full, saved_pixels = map(pixels, [photo, folder / (photo.stem + ' (FX ibm).png'), result])
    assert len(original) == len(saved_pixels) == len(full)
    diff = sum(abs(a*0.37 + b*0.63 - c) for a,b,c in zip(original, full, saved_pixels))
    assert diff / len(original) < 3, diff / len(original)
    exercise(folder, 'en', video, 'video', '54')
    result = folder / (video.stem + ' (FX ibm 63%).mp4')
    streams = json.loads(sp.check_output([ff.with_name('ffprobe.exe'), '-v', 'error', '-show_streams',
                                          '-of', 'json', result]))['streams']
    assert [s['codec_name'] for s in streams] == ['h264','aac','aac']
    assert int(streams[0]['nb_frames']) == 32
