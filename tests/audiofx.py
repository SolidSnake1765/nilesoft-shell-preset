"""Windows PowerShell 5.1 and FFmpeg 9. Use generated test signals only."""
from array import array
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import re
import shutil
import subprocess as sp
import tempfile

root = Path(__file__).resolve().parents[1]
ff = Path(shutil.which('ffmpeg.exe'))
probe = ff.with_name('ffprobe.exe')
profiles = 'podcast clarity deess night bass warm air punch wide haas phones orbit phone radio robot chip'.split()


def call(*args, rc=0):
    p = sp.run(args, capture_output=True, timeout=90)
    if p.returncode != rc:
        raise RuntimeError((args, (p.stdout + p.stderr).decode('utf8', 'replace')[-1000:]))
    return p.stdout


def runner(lang):
    folder = root / 'config' / lang / 'imports'
    menu = (folder / 'ffmpeg.nss').read_text('utf-8-sig')
    for action in ('afx','afxpreview'):
        assert re.findall('-Preset ' + action + ' -Value ([^ ]+)', menu) == profiles * 2
    script = (folder / 'ffmpeg-run.ps1').read_text('utf-8-sig')
    anchor = '$cfg = Get-ItemProperty -Path $RegKey -ErrorAction SilentlyContinue'
    assert script.count(anchor) == 1
    script = script.replace(anchor, "$cfg = @{Mode='replace'; Encoder='cpu'}")
    script = script.replace('[Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile', 'throw #')
    path = temp / (lang + '.ps1')
    path.write_text(script, encoding='utf-8-sig')
    return path


def run(script, action, key, *files, tracks='all', rc=0, extra=()):
    call('powershell.exe','-NoProfile','-NonInteractive','-ExecutionPolicy','Bypass','-File',script,
         '-FFmpeg',ff,'-NoPause','-Preset',action,'-Value',key,'-TracksChoice',tracks,*extra,*files,rc=rc)


def packets(path, stream):
    return call(ff,'-v','error','-i',path,'-map',stream,'-c','copy','-f','data','-')


def streams(path):
    return json.loads(call(probe,'-v','error','-show_streams','-of','json',path))['streams']


def samples(path):
    return array('h',call(ff,'-v','error','-i',path,'-map','0:a:0','-f','s16le','-'))


def check(key):
    run(ru,'afx',key,wav)
    path = temp / f'{wav.stem} (AFX {key}).wav'
    values = samples(path)
    assert len(values)==48000*2*2 and 100 < max(map(abs,values)) < 30000, key
    assert values != original, key
    run(en,'afxpreview',key,wav)
    assert samples(temp / f'{wav.stem} (AFX preview {key} 1).wav')==values, key
    print(key,flush=True)
    return values.tobytes()


with tempfile.TemporaryDirectory(prefix='AFX [тест] ') as scratch:
    temp=Path(scratch)
    ru,en=runner('ru'),runner('en')
    wav=temp/"звук [1]'s.wav"
    video=temp/'two.mkv'
    silent=temp/'silent.mp4'
    signal='aevalsrc=0.25*sin(2*PI*75*t)+0.1*sin(2*PI*8000*t)|0.22*sin(2*PI*3400*t):s=48000:d=2'
    call(ff,'-v','error','-f','lavfi','-i',signal,wav)
    before=wav.read_bytes()
    original=samples(wav)
    with ThreadPoolExecutor(4) as pool:
        results=list(pool.map(check,profiles))
    assert len(set(results))==len(profiles)
    def energy(name,channel):
        return sum(x*x for x in samples(temp / f'{wav.stem} (AFX {name}).wav')[channel::2])
    assert energy('bass',0)>energy('phone',0)*8
    # At 48 kHz a three-sample difference emphasizes the 8 kHz test component.
    def highs(name):
        values=samples(temp / f'{wav.stem} (AFX {name}).wav')[::2]
        return sum((x-y)**2 for x,y in zip(values,values[3:]))
    assert highs('air')>highs('warm')*2
    call(ff,'-v','error','-f','lavfi','-i','testsrc2=s=160x90:d=2:r=12','-c:v','libx264',silent)
    call(ff,'-v','error','-i',silent,'-i',wav,'-f','lavfi','-i','sine=f=110:d=2',
         '-map','0:v','-map','1:a','-map','2:a','-c:v','copy','-c:a','flac',video)
    movie=video.read_bytes()
    run(en,'afx','phone',video,tracks='2')
    result,=temp.glob('two (AFX phone*).mkv')
    assert packets(video,'0:v')==packets(result,'0:v')
    assert packets(video,'0:a:0')==packets(result,'0:a:0')
    assert [s['codec_name'] for s in streams(result)]==['h264','flac','aac']
    multi=temp/'two.mka'
    call(ff,'-v','error','-i',video,'-map','0:a','-c','copy',multi)
    run(ru,'afx','radio',multi,tracks='1')
    changed,=temp.glob('two (AFX radio*).mka')
    assert packets(multi,'0:a:1')==packets(changed,'0:a:1')
    assert [s['codec_name'] for s in streams(changed)]==['aac','flac']
    run(ru,'afxpreview','orbit',video,tracks='2')
    assert streams(temp/'two (AFX preview orbit 2).wav')[0]['channels']==2
    run(ru,'afx','robot',video)
    assert [s['codec_name'] for s in streams(temp/'two (AFX robot).mkv')]==['h264','aac','aac']
    long=temp/'long.flac'
    call(ff,'-v','error','-f','lavfi','-i','sine=d=18:r=8000',long)
    run(en,'afxpreview','podcast',long)
    assert len(samples(temp/'long (AFX preview podcast 1).wav'))==12*48000
    run(en,'afx','bass',silent,wav,rc=1)
    assert (temp/f'{wav.stem} (AFX bass) (2).wav').exists()
    run(en,'afx','invalid',wav,rc=1)
    run(ru,'afx','deess',long,rc=2,extra=('-TestCancelAfter','0.001'))
    assert wav.read_bytes()==before and video.read_bytes()==movie
    assert not list(temp.glob('.nss-*'))
    print('Audio effects OK')
