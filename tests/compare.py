"""Exercise the actual WPF window off-screen in Windows PowerShell 5.1."""
import json
import os
from pathlib import Path
import shutil
import subprocess as sp
import tempfile

root = Path(__file__).resolve().parents[1]
ff = Path(shutil.which('ffmpeg.exe'))
driver = Path(__file__).with_name('compare-driver.ps1').read_text('utf-8-sig')


def exercise(folder, lang, src, other, case, expected):
    imports = root / 'config' / lang / 'imports'
    menu = (imports / 'ffmpeg.nss').read_text('utf8')
    assert menu.count('-Preset compare ') == 1
    shutil.copyfile(imports / 'ffmpeg.nss', folder / 'ffmpeg.nss')
    for name in ('ffmpeg-run.ps1', 'compare.ps1'):
        script = (imports / name).read_text('utf-8-sig')
        if name == 'compare.ps1':
            anchor = '    [void]$window.ShowDialog()'
            assert script.count(anchor) == 1
            script = script.replace(anchor, driver + '\n' + anchor)
        else:
            anchor = '$cfg = Get-ItemProperty -Path $RegKey -ErrorAction SilentlyContinue'
            assert script.count(anchor) == 1
            script = script.replace(anchor, "$cfg = @{Mode='replace'; Encoder='cpu'}")
        (folder / name).write_text(script, encoding='utf-8-sig')
    before = src.read_bytes(), other.read_bytes()
    proc = sp.run(['powershell.exe', '-NoProfile', '-NonInteractive', '-STA', '-ExecutionPolicy', 'Bypass',
                   '-File', folder / 'ffmpeg-run.ps1', '-FFmpeg', ff, '-Preset', 'compare', '-NoPause', src, other],
                  env=dict(os.environ, TEMP=str(folder), TMP=str(folder), NSS_CASE=case),
                  capture_output=True, timeout=85)
    log = (proc.stdout + proc.stderr).decode('utf8', 'replace')
    assert proc.returncode == 0 and 'SUCCESS ' + expected in log and 'FAILED' not in log, log
    assert before == (src.read_bytes(), other.read_bytes())
    assert not list(folder.glob('.nss-*'))
    print(lang, case, expected, 'OK', flush=True)
    if os.getenv('NSS_CAPTURE') and case == 'photo':
        shutil.copyfile(folder / 'compare.png', os.environ['NSS_CAPTURE'])
    return folder / (src.stem + '_compare.mp4')


def pixels(path, time):
    return sp.check_output([ff, '-v', 'error', '-ss', str(time), '-i', path, '-frames:v', '1',
                            '-vf', 'scale=8:8', '-pix_fmt', 'rgb24', '-f', 'rawvideo', '-'])


with tempfile.TemporaryDirectory(prefix='NSS split [тест] ') as scratch:
    folder = Path(scratch)
    red = folder / 'До [1].png'
    blue = folder / "После's.png"
    a, b = folder / 'A.mp4', folder / 'B.mp4'
    for name, color in [(red, 'red'), (blue, 'blue')]:
        sp.run([ff, '-v', 'error', '-f', 'lavfi', '-i', f'color={color}:s=480x270',
                '-frames:v', '1', '-update', '1', name], check=True)
    for name, size, seconds, rate in [(a, '480x270', 3, 25), (b, '240x320', 2, 12)]:
        sp.run([ff, '-v', 'error', '-f', 'lavfi', '-i', f'testsrc2=s={size}:r={rate}:d={seconds}',
                '-f','lavfi','-i',f'sine=f={rate*40}:d={seconds}', '-c:v','libx264', '-c:a','aac', name], check=True)
    for lang, case, src, other, duration, audio in [
        ('ru', 'photo', red, blue, 4, False), ('en', 'video', a, b, 2, True), ('ru', 'mixed', blue, a, 3, False)]:
        existing = folder / (src.stem + '_compare.png')
        existing.write_bytes(b'keep')
        result = exercise(folder, lang, src, other, case, 'export')
        assert existing.read_bytes() == b'keep'
        streams = json.loads(sp.check_output([ff.with_name('ffprobe.exe'), '-v', 'error', '-show_streams',
                                             '-of', 'json', result]))['streams']
        assert [s['codec_name'] for s in streams] == (['h264','aac'] if audio else ['h264'])
        assert abs(float(streams[0]['duration'])-duration) < 0.05, streams[0]
        if case == 'photo':
            png = pixels(folder / (src.stem + '_compare (2).png'), 0)
            assert png[2] > 200 and png[24*3] > 200
            start, mid, end = [pixels(result, t) for t in (0, 2, 3.9)]
            assert start[0] > 200 and mid[2] > 200 and end[0] > 200
        if case == 'video':
            assert pixels(result, 0.1) != pixels(result, 1.9)
            # B carries a 480 Hz tone. A carries 1000 Hz.
            import array
            samples = array.array('h', sp.check_output([ff, '-v', 'error', '-i', result, '-map', '0:a',
                                                       '-t', '1', '-f', 's16le', '-ac', '1', '-']))
            assert 470 < sum(x < 0 <= y for x, y in zip(samples, samples[1:])) < 490
