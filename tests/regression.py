"""Windows regression checks. Run with python -I -B tests/regression.py.
Uses temporary media, a simulated Recycle Bin and offline setup without registration.
Requires Windows PowerShell 5.1 and a GPL FFmpeg build on PATH.
"""
from pathlib import Path
import tempfile, subprocess as sp, os, json, sys, shutil, base64
r = Path(__file__).resolve().parents[1]
pkg = r
if not shutil.which('ffmpeg.exe'):
    raise SystemExit('Put ffmpeg.exe and ffprobe.exe on PATH before running these tests.')
scratch = tempfile.TemporaryDirectory(prefix='NSS-')
d = Path(scratch.name)
ff = Path(shutil.which('ffmpeg.exe'))
ps = ['powershell.exe', '-NoProfile', '-NonInteractive', '-ExecutionPolicy', 'Bypass', '-File']

def call(*args, expected=0):
    p = sp.run(list(map(str, args)), cwd=d, capture_output=True, timeout=60, env=dict(os.environ, TEMP=str(d), TMP=str(d), LOCALAPPDATA=str(d)))
    msg = (p.stdout + p.stderr).decode('utf8', 'replace')
    if p.returncode != expected:
        raise Exception((args[1:9], p.returncode, msg[-1500:]))
    return msg

def media(*a):
    call(ff, '-v', 'error', '-nostdin', *a)

def probe(p):
    return json.loads(call(ff.parent / 'ffprobe.exe', '-v', 'error', '-show_streams', '-show_format', '-of', 'json', p))

def streams(p):
    return [a['codec_name'] for a in probe(p)['streams']]

def duration(p):
    return float(probe(p)['format']['duration'])

def runner(mode='copy', lang='ru'):
    global file
    file = d / 'runner.ps1'
    t = (pkg / 'config' / lang / 'imports/ffmpeg-run.ps1').read_text('utf-8-sig')
    t = t.replace('$cfg = Get-ItemProperty -Path $RegKey -ErrorAction SilentlyContinue', "$cfg = @{Mode='" + mode + "'; Encoder='cpu'}").replace("[Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($path, 'OnlyErrorDialogs', 'SendToRecycleBin')", '[IO.File]::Move($path,(Join-Path $env:TEMP ([IO.Path]::GetFileName($path)+".saved")))')
    if '::DeleteFile(' in t or 'Mode=' not in t or '$cfg = Get-ItemProperty' in t:
        raise RuntimeError('Test isolation failed')
    file.write_text(t, encoding='utf-8-sig')

def menu(p, v, *files, rc=0, tracks='all', extra=[]):
    print(p, v, flush=True)
    return call(*ps, file, '-FFmpeg', ff, '-Preset', p, '-NoPause', '-TracksChoice', tracks, *extra, *(['-Value', v] if v else []), *[d / f for f in files], expected=rc)
runner()
f = d / 'Тест [1].mkv'
media('-f', 'lavfi', '-i', 'testsrc2=s=160x120:r=10:d=13', '-f', 'lavfi', '-i', 'anullsrc=r=44100:cl=stereo', '-map', '0:v', '-map', '1:a', '-map', '1:a', '-c:v', 'libx264', '-g', '10', '-c:a:0', 'aac', '-c:a:1', 'pcm_s16le', '-t', '13', f)
m = d / 'Тест [1] (часть 02).mkv'
m.write_bytes(b'keep')
menu('split', '0.1', f)
assert m.read_bytes() == b'keep' and len(list(d.glob('*часть*'))) == 4
menu('hq', 'auto', f)
assert streams(next(d.glob('*(MP4)*'))) == ['h264', 'aac', 'aac']
menu('fit', '1:auto:h264', f)
o = next(d.glob('*1 МБ*'))
assert o.stat().st_size < 1000000 and streams(o) == ['h264', 'aac', 'aac']
menu('pickaudio', '2,1', f)
assert streams(next(d.glob('*2, 1*'))) == ['h264', 'pcm_s16le', 'aac']
media('-i', f, '-map', '0:a', '-c', 'copy', 'dual.mka')
menu('audio', 'mp3', 'dual.mka')
assert len(list(d.glob('dual*.mp3'))) == 2
media('-i', f, '-map', '0:v', '-map', '0:a:0', '-c', 'copy', 'one.mkv')
media('-i', 'one.mkv', '-t', '1', '-c', 'copy', 'short.mp4')
for n in ['a.png', 'b.jpg']:
    media('-f', 'lavfi', '-i', 'color=' + ('red' if n[0] == 'a' else 'blue') + ':s=160x120', '-frames:v', '1', n)
menu('slideshow', '1', 'a.png', 'b.jpg')
show = next(d.glob('*слайд*'))
assert abs(duration(show) - 2) < 0.05
for t, channel in [('.5', 0), ('1.5', 2)]:
    pix = sp.check_output([ff, '-loglevel', 'error', '-ss', '0.5' if channel == 0 else t, '-i', show, '-frames:v', '1', '-vf', 'scale=1:1', '-pix_fmt', 'rgb24', '-f', 'rawvideo', '-'])
    assert pix[channel] > 180
menu('collage', 'h', 'a.png', 'b.jpg')
menu('image', 'jpg', 'a.png')
menu('gif', '1', 'short.mp4')
(d / 'broken.mp4').write_bytes(b'broken')
msg = menu('check', '', 'broken.mp4', 'one.mkv', rc=1)
assert '1 из 2' in msg, msg
menu('compress', '', 'one.mkv', rc=2, extra=['-TestCancelAfter', '0.001'])
assert not list(d.glob('one*сжато*'))
menu('compress', '', 'one.mkv')
menu('frames', '1', 'one.mkv')
menu('extract', 'mp3', f, 'one.mkv', rc=1, tracks='2')
runner('replace')
(d / 'short.ffmpeg-tmp.mp4').write_bytes(b'keep')
old = (d / 'short.mp4').read_bytes()
menu('trim-exact', '8~10', 'one.mkv', 'short.mp4', rc=1)
assert (d / 'short.mp4').read_bytes() == old and (d / 'short.ffmpeg-tmp.mp4').read_bytes() == b'keep'
assert abs(duration(d / 'one.mp4') - 2) < 0.06 and (d / 'one.mkv.saved').exists()
assert not list(d.glob('.nss-*'))
runner('replace')
menu('trim-exact', '0~0.5', 'short.mp4')
assert (d / 'short.mp4.saved').read_bytes() == old and abs(duration(d / 'short.mp4') - 0.5) < 0.1
print('Media tests passed')
runner()
media('-f', 'lavfi', '-i', 'testsrc=size=321x241:rate=12:duration=2', '-f', 'lavfi', '-i', 'anullsrc=r=44100:cl=stereo', '-t', '2', '-map', '0:v', '-map', '1:a', '-map', '1:a', '-c:v', 'libx264', '-pix_fmt', 'yuv444p', '-c:a', 'aac', 'odd.mkv')
menu('fit', '1:auto:h264', 'odd.mkv', tracks='2')
o = next(d.glob('odd*.mp4'))
assert len(streams(o)) == 2 and probe(o)['streams'][0]['height'] % 2 == 0
menu('fit', '2:auto:h265', 'odd.mkv')
menu('louder', '3', 'odd.mkv', tracks='2')
menu('extract', 'mka', 'odd.mkv', tracks='2,1')
menu('trim-exact', '0~1', 'odd.mkv')
menu('frame', '', 'odd.mkv')
menu('remux-mkv', '', 'odd.mkv')
menu('mute', '', 'odd.mkv')
menu('slideshow', '0.5', *[d / 'a.jpg'] * 2)
tool = pkg / 'config/ru/imports/tools-run.ps1'
undo = d / 'Nilesoft-tools-rename-undo.json'
undo.write_text(json.dumps([{'from': str(d / 'before'), 'to': str(d / 'after')}, {'from': str(d / 'old'), 'to': str(d / 'missing')}]))
(d / 'after').write_text('keep')
call(*ps, tool, '-Action', 'rename-undo', '-NoPause', expected=1)
assert (d / 'before').read_text() == 'keep' and len(json.loads(undo.read_text('utf-8-sig'))) == 1
(d / 'missing').write_text('second')
call(*ps, tool, '-Action', 'rename-undo', '-NoPause')
assert not undo.exists() and (d / 'old').read_text() == 'second'
print('undo OK')
runner('copy', 'en')
menu('check', '', 'odd.mkv')
menu('split', '0.1', 'odd.mkv')
assert list(d.glob('odd*part 01*'))
print('EN ok')
setup = pkg / 'setup/install.ps1'
target = d / 'install [1]'
target.mkdir()
(target / 'shell.exe').touch()
(target / 'imports').mkdir()
(target / 'imports/theme.nss').write_text('legacy')

def install(*args, rc=0):
    return call(*ps, setup, '-Target', target, '-Offline', '-NoRegister', '-NoElevate', '-Yes', *args, expected=rc)
install('-Lang', 'ru', '-Theme', 'sunset')
assert (target / 'imports/gallery.ps1').read_bytes() == (pkg / 'config/ru/imports/gallery.ps1').read_bytes()
assert (target / 'imports/compare.ps1').read_bytes() == (pkg / 'config/ru/imports/compare.ps1').read_bytes()
assert (target / 'imports/scenes.ps1').read_bytes() == (pkg / 'config/ru/imports/scenes.ps1').read_bytes()
assert (target / 'imports/montage.ps1').read_bytes() == (pkg / 'config/ru/imports/montage.ps1').read_bytes()
assert (target / 'imports/pano.ps1').read_bytes() == (pkg / 'config/ru/imports/pano.ps1').read_bytes()
assert next(target.glob('backup/*/imports/theme.nss')).read_text() == 'legacy'
assert not (target / 'imports/theme.nss').exists()
print('legacy ok')
install('-Lang', 'en')
assert (target / 'imports/gallery.ps1').read_bytes() == (pkg / 'config/en/imports/gallery.ps1').read_bytes()
assert (target / 'imports/compare.ps1').read_bytes() == (pkg / 'config/en/imports/compare.ps1').read_bytes()
assert (target / 'imports/scenes.ps1').read_bytes() == (pkg / 'config/en/imports/scenes.ps1').read_bytes()
assert (target / 'imports/montage.ps1').read_bytes() == (pkg / 'config/en/imports/montage.ps1').read_bytes()
assert (target / 'imports/pano.ps1').read_bytes() == (pkg / 'config/en/imports/pano.ps1').read_bytes()
assert 'sunset.nss' in (target / 'shell.nss').read_text('utf8')
install('-Lang', 'ru', '-Theme', 'invalid', rc=1)
assert len(list(target.glob('backup/*'))) == 2
settings = base64.b64encode(json.dumps(dict(ff='-', ev='-', lc='-', gpu='')).encode()).decode()
install('-Lang', 'ru', '-Choices', settings)
assert (target / 'imports/paths.nss').read_text('utf8').count("_user = '-'") == 3
print('languages, theme, disabled paths ok')

def py(*a, rc=0):
    return call(sys.executable, '-I', '-B', *a, expected=rc)
dev = pkg / 'dev'
py(dev / 'build_paths_nss.py', d / 'paths', 'D:\\OBS\\bin')
assert 'D:\\OBS\\bin' in (d / 'paths').read_text('utf8')
py(dev / 'build_paths_nss.py', d / 'paths', "D:/O'Neil", rc=1)
(d / 'bad').write_text('no marker')
py(dev / 'build_ffmpeg_nss.py', d / 'bad', d / 'ignored', rc=1)
py(dev / 'nss_check.py', target)
(target / 'imports/themes/modern.nss').write_text('menu(')
py(dev / 'nss_check.py', target, rc=1)
print('generator negatives ok')
temp = d / 'pkg'
temp.mkdir()
for part in ['config', 'setup', 'dev']:
    shutil.copytree(pkg / part, temp / part)
setup = temp / 'setup/install.ps1'
(temp / 'config/ru/imports/themes/neon.nss').unlink()
install('-Lang', 'ru', rc=1)
assert len(list(target.glob('backup/*'))) == 3
source = d / 'source'
shutil.copytree(pkg / 'config/ru', source)
(source / 'imports/ffmpeg.nss').write_text('stale')
py(dev / 'build_package.py', source, temp, rc=1)
assert not (temp / 'config/ru/imports/themes/neon.nss').exists() and setup.exists()
print('incomplete package and stale inputs rejected')
setup = pkg / 'setup/install.ps1'
rollback = d / 'rollback'
rollback.mkdir()
target = rollback
(target / 'shell.exe').touch()
(target / 'imports/tools.nss').mkdir(parents=True)
(target / 'imports/ffmpeg.nss').write_text('previous')
(target / 'shell.nss').write_text('previous')
install('-Lang', 'ru', rc=1)
assert (target / 'imports/ffmpeg.nss').read_text() == 'previous'
assert (target / 'shell.nss').read_text() == 'previous'
assert not (target / 'imports/paths.nss').exists()
print('rollback OK')
for lang in ('ru', 'en'):
    target = d / lang
    shutil.copytree(pkg / 'config' / lang, target)
    src = pkg / 'config' / lang
    for theme in (src / 'imports/themes').glob('*.nss'):
        shutil.copyfile(theme, target / 'imports/themes' / theme.name)
        (target / 'shell.nss').write_bytes((src / 'shell.nss').read_bytes().replace(b'acrylic.nss', theme.name.encode()))
        py(dev / 'nss_check.py', target)
print('themes ok')
py(dev / 'build_package.py', pkg / 'config/ru', d / 'rebuilt')
for part in ('config', 'setup', 'dev', 'Install.cmd'):
    files = [pkg / part] if (pkg / part).is_file() else (pkg / part).rglob('*')
    for item in files:
        if item.is_file() and '__pycache__' not in item.parts:
            assert item.read_bytes().replace(b'\r\n', b'\n') == (d / 'rebuilt' / item.relative_to(pkg)).read_bytes().replace(b'\r\n', b'\n'), item
for f in [setup, *(pkg / 'config').rglob('*.ps1')]:
    assert f.read_bytes().startswith(b'\xef\xbb\xbf')
    call(*ps[:-1], '-Command', "$err=$null; $null=[Management.Automation.Language.Parser]::ParseFile('" + str(f) + "',[ref]$null,[ref]$err); if ($err) { $err; exit 1 }")
print('PS5 OK')
scratch.cleanup()
