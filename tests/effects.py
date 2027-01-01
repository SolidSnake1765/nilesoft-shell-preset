"""Run with python -X utf8 -I -B tests/effects.py on Windows with FFmpeg on PATH."""
from pathlib import Path
import concurrent.futures as cf
import json
import re
import shutil
import subprocess as sp
import tempfile

root = Path(__file__).resolve().parents[1]
ff = Path(shutil.which('ffmpeg.exe'))
probe = ff.with_name('ffprobe.exe')
ids = 'cga ega pal vga vga2 fuzzy grille arcade dos ibm p7 apple trs amber paper white lcd eld blue plasma lite backlit gameboy 4x1a 4x2a 4x1b 4x2b 8x2 16x2 t4x1 t4x2 t8x2 t16x2 vhs film cam90 pixel glitch teal golden noir arctic bleach matte nightcity bloom pencil water comic poster cyanotype neonink etch duo'.split()
moving = {'t4x1','t4x2','t8x2','t16x2'}


def call(*args, rc=0):
    p = sp.run(args, capture_output=True, timeout=100)
    if p.returncode != rc:
        raise RuntimeError((args, (p.stdout + p.stderr).decode('utf8', 'replace')[-1200:]))
    return p.stdout


def info(path):
    return json.loads(call(probe, '-v', 'error', '-show_streams', '-show_format', '-of', 'json', path))


def frame(path):
    return call(ff, '-v','error','-i',path,'-frames:v','1','-pix_fmt','rgb24','-f','rawvideo','-')


def runner(lang, opts=''):
    folder = root / 'config' / lang / 'imports'
    menu = (folder / 'ffmpeg.nss').read_text('utf-8-sig')
    for action in ['fx','fxpreview']:
        assert re.findall('-Preset ' + action + ' -Value ([^ ]+)', menu) == ids
    script = (folder / 'ffmpeg-run.ps1').read_text('utf-8-sig')
    original = '$cfg = Get-ItemProperty -Path $RegKey -ErrorAction SilentlyContinue'
    assert script.count(original) == 1
    script = script.replace(original, "$cfg = @{Mode='replace'; Encoder='cpu'" + opts + "}")
    script = script.replace('[Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile', 'throw #')
    path = temp / (lang + ('-custom' if opts else '') + '.ps1')
    path.write_text(script, encoding='utf-8-sig')
    return path


def run(script, action, key, *files, rc=0, extra=()):
    call('powershell.exe','-NoProfile','-NonInteractive','-ExecutionPolicy','Bypass','-File',script,
         '-FFmpeg',ff,'-NoPause','-Preset',action,'-Value',key,*extra,*files,rc=rc)


def check(key):
    d = temp / key
    d.mkdir()
    video = d / movie.name
    shutil.copyfile(movie, video)
    run(ru, 'fx', key, video)
    result = d / f'{video.stem} (FX {key}).mp4'
    data = info(result)
    assert [s['codec_name'] for s in data['streams']] == ['h264','aac','aac'], key
    assert abs(float(data['format']['duration']) - 1) < 0.1
    assert int(data['streams'][0]['nb_frames']) == 8
    run(en, 'fxpreview', key, video)
    png = d / f'{video.stem} (FX preview {key}).png'
    pixels = frame(png)
    assert len(pixels) == 240*160*3 and max(pixels)-min(pixels) > 40
    if key not in moving:
        still = d / 'still.png'
        shutil.copyfile(picture, still)
        run(en, 'fx', key, still)
        assert frame(d / f'still (FX {key}).png') != raw
        assert still.read_bytes() == picture.read_bytes()
    assert movie.read_bytes() == video.read_bytes()
    print(key, flush=True)
    return pixels


with tempfile.TemporaryDirectory(prefix='FX [тест] ') as tmp:
    temp = Path(tmp)
    ru, en = runner('ru'), runner('en')
    movie, picture = temp / 'клип [1].mkv', temp / 'source.png'
    call(ff,'-v','error','-f','lavfi','-i','testsrc2=s=240x160:r=8:d=1','-f','lavfi','-i','anullsrc=d=1',
         '-map','0:v','-map','1:a','-map','1:a','-c:a:0','aac','-c:a:1','pcm_s16le','-c:v','libx264',movie)
    call(ff,'-v','error','-i',movie,'-frames:v','1','-update','1',picture)
    raw = frame(picture)
    with cf.ThreadPoolExecutor(4) as pool:
        previews = list(pool.map(check,ids))
    assert len(set(previews)) == len(ids), 'Duplicate preview'
    # Exercise internal split/blend graphs together with the intensity mix.
    mixed = runner('ru', "; FxStrength='50'")
    for key in ('bleach', 'bloom', 'comic', 'pencil', 'neonink'):
        d = temp / key
        run(mixed,'fx',key,d / 'still.png')
        full = frame(d / f'still (FX {key}).png')
        half = frame(d / f'still (FX {key}) (2).png')
        assert len(half) == len(full) == len(raw)
        assert sum(abs(a+b-2*c) for a,b,c in zip(raw,full,half))/len(raw) < 6, key
    run(ru,'fx','t4x1',picture,rc=1)
    run(ru,'fx','unknown',movie,rc=1)
    run(ru,'fx','ibm',movie,rc=2,extra=('-TestCancelAfter','0.001'))
    assert not list(temp.glob('.nss-*'))
    for strength, aspect, curve, quality in [(25,'43','high','fine'),(50,'169','off','fast'),(75,'43','auto','normal')]:
        custom = runner('en',f"; FxStrength='{strength}'; FxAspect='{aspect}'; FxCurve='{curve}'; FxQuality='{quality}'")
        source = temp / f'{strength}.mkv'
        shutil.copyfile(movie, source)
        run(custom,'fx','pal',source, picture)
        stream = info(temp / f'{strength} (FX pal).mp4')['streams'][0]
        assert stream['display_aspect_ratio'] == ('4:3' if aspect=='43' else '16:9')
    assert len(list(temp.glob('source (FX pal)*.png'))) == 3
    print('Video, PNG, preview, settings, cancellation and repeated batch output OK')
