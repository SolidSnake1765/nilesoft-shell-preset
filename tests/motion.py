"""Exercise the actual WPF window off-screen in Windows PowerShell 5.1."""
import json
import os
from pathlib import Path
import shutil
import subprocess as sp
import tempfile

root = Path(__file__).resolve().parents[1]
ff = Path(shutil.which('ffmpeg.exe'))
driver = Path(__file__).with_name('motion-driver.ps1').read_text('utf-8-sig')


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
                  capture_output=True, timeout=180)
    log = (proc.stdout + proc.stderr).decode('utf8', 'replace')
    assert proc.returncode == 0 and 'SUCCESS ' + expected in log and 'FAILED' not in log, log
    assert before == src.read_bytes()
    assert not list(folder.glob('NSS-Gallery-*')) and not list(folder.glob('.nss-*'))
    print(lang, case, expected, 'OK', flush=True)


with tempfile.TemporaryDirectory(prefix='NSS motion [фото] ') as scratch:
    folder = Path(scratch)
    video = folder / 'видео [1].mkv'
    sp.run([ff, '-v', 'error', '-f', 'lavfi', '-i', 'testsrc2=s=640x360:d=4:r=8', '-f', 'lavfi', '-i',
            'anullsrc=d=4', '-map', '0:v', '-map', '1:a', '-map', '1:a', '-c:a', 'aac', '-c:v', 'libx264', video], check=True)

    exercise(folder, 'ru', video, 'play', 'motion')
    if os.getenv('NSS_CAPTURE'):
        shutil.copyfile(folder / 'motion.png', os.environ['NSS_CAPTURE'])
    result = folder / (video.stem + ' (FX vhs 63%).mp4')
    streams = json.loads(sp.check_output([ff.with_name('ffprobe.exe'), '-v', 'error', '-show_streams',
                                          '-of', 'json', result]))['streams']
    assert [s['codec_name'] for s in streams] == ['h264','aac','aac']
    assert int(streams[0]['nb_frames']) == 32 and streams[0]['width'] == 640
    exercise(folder, 'en', video, 'close', 'motion')
    short = folder / 'short.mp4'
    sp.run([ff, '-v', 'error', '-f', 'lavfi', '-i', 'testsrc2=s=160x90:r=25:d=0.28', short], check=True)
    exercise(folder, 'en', short, 'all', '54')
