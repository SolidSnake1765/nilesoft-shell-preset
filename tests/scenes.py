"""Exercise the actual WPF window off-screen in Windows PowerShell 5.1."""
import json
import os
from pathlib import Path
import shutil
import subprocess as sp
import tempfile

root = Path(__file__).resolve().parents[1]
ff = Path(shutil.which('ffmpeg.exe'))
driver = Path(__file__).with_name('scenes-driver.ps1').read_text('utf-8-sig')


def exercise(folder, lang, src, case, expected):
    imports = root / 'config' / lang / 'imports'
    menu = (imports / 'ffmpeg.nss').read_text('utf8')
    assert menu.count('-Preset scenes ') == 1
    shutil.copyfile(imports / 'ffmpeg.nss', folder / 'ffmpeg.nss')
    for name in ('ffmpeg-run.ps1', 'scenes.ps1'):
        script = (imports / name).read_text('utf-8-sig')
        if name == 'scenes.ps1':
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
                   '-File', folder / 'ffmpeg-run.ps1', '-FFmpeg', ff, '-Preset', 'scenes', '-NoPause', src],
                  env=dict(os.environ, TEMP=str(folder), TMP=str(folder), NSS_CASE=case),
                  capture_output=True, timeout=85)
    log = (proc.stdout + proc.stderr).decode('utf8', 'replace')
    assert proc.returncode == 0 and 'SUCCESS ' + expected in log and 'FAILED' not in log, log
    assert before == src.read_bytes()
    assert not list(folder.glob('nss-scenes-*')) and not list(folder.glob('.nss-*'))
    print(lang, case, expected, 'OK', flush=True)
    if os.getenv('NSS_CAPTURE') and case == 'ru':
        shutil.copyfile(folder / 'scenes.png', os.environ['NSS_CAPTURE'])


def frame(path, index):
    return sp.check_output([ff, '-v', 'error', '-i', path, '-vf', f"select=eq(n\\,{index}),scale=1:1",
                            '-frames:v', '1', '-pix_fmt', 'rgb24', '-f', 'rawvideo', '-'])


with tempfile.TemporaryDirectory(prefix='NSS [сцены] ') as scratch:
    folder = Path(scratch)
    for lang, rate in [('ru','25'), ('en','30000/1001')]:
        src = folder / ("Монтаж [1] " + lang + ".mp4")
        # Hard cuts at frames 37 and 90. Only the first frame is a keyframe.
        graph = (f'color=red:s=480x270:r={rate},trim=end_frame=37[r];'
                 f'color=blue:s=480x270:r={rate},trim=end_frame=53[b];'
                 f'color=white:s=480x270:r={rate},trim=end_frame=45[w];'
                 '[r][b][w]concat=n=3:v=1:a=0')
        options = ['-f','lavfi','-i','sine=d=6','-map','0:v','-map','1:a','-map','1:a','-c:a','aac'] if lang=='ru' else []
        sp.run([ff,'-v','error','-f','lavfi','-i',graph,*options,'-c:v','libx264','-r',rate,
                '-g','250','-sc_threshold','0',src],check=True)
        old = folder / (src.stem + ' (scenes)')
        old.mkdir()
        (old / 'keep').write_bytes(b'keep')
        exercise(folder,lang,src,lang,'clips')
        assert (old / 'keep').read_bytes() == b'keep'
        files = sorted((folder / (old.name + ' (2)')).glob('*.mp4'))
        assert len(files) == 3
        for path, count, start in zip(files,[37,53,45],[0,37,90]):
            streams = json.loads(sp.check_output([ff.with_name('ffprobe.exe'),'-v','error','-show_streams',
                                                  '-of','json',path]))['streams']
            assert int(streams[0]['nb_frames']) == count, (path,streams[0]['nb_frames'],count)
            assert [s['codec_name'] for s in streams] == ['h264'] + (['aac','aac'] if lang=='ru' else [])
            for audio in streams[1:]:
                assert abs(float(audio['duration'])-count/25) < 0.06, audio['duration']
            for pos in (0,count-1):
                a,b = frame(path,pos),frame(src,start+pos)
                assert len(a)==len(b)==3 and max(abs(x-y) for x,y in zip(a,b)) < 8, (a,b)
    soft = folder / 'soft.mp4'
    steps = ';'.join(f'color={shade}:d=1.5[{i}]' for i,shade in enumerate(['0x101010','0x303030','0x505050']))
    sp.run([ff,'-v','error','-f','lavfi','-i',steps+';[0][1][2]concat=n=3:v=1:a=0',soft],check=True)
    exercise(folder,'ru',soft,'soft','sensitivity')
    flat = folder / 'static.mp4'
    sp.run([ff,'-v','error','-f','lavfi','-i','color=gray:d=2',flat],check=True)
    exercise(folder,'en',flat,'flat','flat')
