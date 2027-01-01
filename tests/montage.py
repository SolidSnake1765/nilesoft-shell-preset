"""Exercise the actual WPF window off-screen in Windows PowerShell 5.1."""
import json
import os
from pathlib import Path
import shutil
import subprocess as sp
import tempfile

root = Path(__file__).resolve().parents[1]
ff = Path(shutil.which('ffmpeg.exe'))
driver = Path(__file__).with_name('montage-driver.ps1').read_text('utf-8-sig')


def exercise(folder, lang, src, case, expected):
    imports = root / 'config' / lang / 'imports'
    menu = (imports / 'ffmpeg.nss').read_text('utf8')
    assert menu.count('-Preset montage ') == 1
    shutil.copyfile(imports / 'ffmpeg.nss', folder / 'ffmpeg.nss')
    for name in ('ffmpeg-run.ps1', 'montage.ps1'):
        script = (imports / name).read_text('utf-8-sig')
        if name == 'montage.ps1':
            anchor = '    [void]$window.ShowDialog()'
            assert script.count(anchor) == 1
            script = script.replace(anchor, driver + '\n' + anchor)
        else:
            anchor = '$cfg = Get-ItemProperty -Path $RegKey -ErrorAction SilentlyContinue'
            assert script.count(anchor) == 1
            script = script.replace(anchor, "$cfg = @{Mode='replace'; Encoder='cpu'}")
        (folder / name).write_text(script, encoding='utf-8-sig')
    before = [p.read_bytes() for p in src]
    proc = sp.run(['powershell.exe', '-NoProfile', '-NonInteractive', '-STA', '-ExecutionPolicy', 'Bypass',
                   '-File', folder / 'ffmpeg-run.ps1', '-FFmpeg', ff, '-Preset', 'montage', '-NoPause', *src],
                  env=dict(os.environ, TEMP=str(folder), TMP=str(folder), NSS_CASE=case),
                  capture_output=True, timeout=85)
    log = (proc.stdout + proc.stderr).decode('utf8', 'replace')
    assert proc.returncode == 0 and 'SUCCESS ' + expected in log and 'FAILED' not in log, log
    assert before == [p.read_bytes() for p in src]
    assert not list(folder.glob('nss-montage-*')) and not list(folder.glob('.nss-*'))
    print(lang, case, expected, 'OK', flush=True)
    if os.getenv('NSS_CAPTURE') and case == 'ru':
        shutil.copyfile(folder / 'montage.png', os.environ['NSS_CAPTURE'])


with tempfile.TemporaryDirectory(prefix='Montage [тест] ') as scratch:
    folder = Path(scratch)
    files = []
    for name,color,size,fps,duration,freq in [
        ('01 начало','red','480x270',25,2,440),("02 silent's",'blue','240x320',24,1,0),
        ('03 финал','lime','320x180',30,2,880)]:
        path = folder / (name+'.mp4')
        opts = ['-f','lavfi','-i',f'sine=f={freq}:d={duration}','-c:a','aac'] if freq else []
        call = [ff,'-v','error','-f','lavfi','-i',f'color={color}:s={size}:r={fps}:d={duration}',
                *opts,'-c:v','libx264',path]
        sp.run(call,check=True)
        files.append(path)
    existing = folder / '01 начало (montage).mp4'
    existing.write_bytes(b'keep')
    for lang,num in [('ru',2),('en',3)]:
        exercise(folder,lang,files[::-1],lang,'export')
        assert existing.read_bytes()==b'keep'
        output = folder / f'01 начало (montage) ({num}).mp4'
        streams = json.loads(sp.check_output([ff.with_name('ffprobe.exe'),'-v','error','-show_streams',
                                              '-of','json',output]))['streams']
        v = streams[0]
        assert [s['codec_name'] for s in streams]==(['h264','aac'] if lang=='ru' else ['h264'])
        assert (v['width'],v['height'],v['nb_frames'])==(480,270,'138'),v
        for t,channel in [(0.3,0),(2.3,2),(4,1)]:
            pixel=sp.check_output([ff,'-v','error','-ss',str(t),'-i',output,'-vf','crop=4:4,scale=1:1',
                                   '-frames:v','1','-pix_fmt','rgb24','-f','rawvideo','-'])
            assert pixel[channel]>200,pixel
        if lang=='ru':
            assert abs(float(streams[1]['duration'])-4.6)<0.05
            sound=sp.check_output([ff,'-v','error','-i',output,'-map','0:a','-ac','1','-ar','8000','-f','u8','-'])
            assert max(sound[:8000])>130 and max(sound[17000:19700])<130 and max(sound[24000:32000])>130
