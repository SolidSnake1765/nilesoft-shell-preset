"""Run with python -X utf8 -I -B tests/hdr.py on Windows with FFmpeg 9 full."""
import json
import math
from pathlib import Path
import shutil
import subprocess as sp
import tempfile

root = Path(__file__).resolve().parents[1]
ff = Path(shutil.which('ffmpeg.exe'))
probe = ff.with_name('ffprobe.exe')
modes = ['mobius', 'hable', 'reinhard']


def call(*args, rc=0):
    p = sp.run(args, capture_output=True, timeout=90)
    if p.returncode != rc:
        raise RuntimeError((args, (p.stdout + p.stderr).decode('utf8', 'replace')[-1200:]))
    return p.stdout


def runner(lang):
    folder = root / 'config' / lang / 'imports'
    menu = (folder / 'ffmpeg.nss').read_text('utf-8-sig')
    for action in ['sdr', 'sdrpreview']:
        for mode in modes:
            assert menu.count(f'-Preset {action} -Value {mode} ') == 1
    script = (folder / 'ffmpeg-run.ps1').read_text('utf-8-sig')
    anchor = '$cfg = Get-ItemProperty -Path $RegKey -ErrorAction SilentlyContinue'
    assert script.count(anchor) == 1
    script = script.replace(anchor, "$cfg = @{Mode='replace'; Encoder='cpu'}")
    script = script.replace('[Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile', 'throw #')
    path = temp / (lang + '.ps1')
    path.write_text(script, encoding='utf-8-sig')
    return path


def run(script, action, key, *files, rc=0, extra=()):
    return call('powershell.exe','-NoProfile','-NonInteractive','-ExecutionPolicy','Bypass','-File',script,
                '-FFmpeg',ff,'-NoPause','-Preset',action,'-Value',key,*extra,*files,rc=rc)


def ramp(path, trc, audio=False):
    # Neutral 10-bit ramp up to ~1000 nits for PQ or full scale for HLG.
    span = 658 if trc == 'smpte2084' else 876
    graph = f"nullsrc=s=320x180:r=8:d=1,format=yuv420p10le,geq=lum='64+{span}*X/W':cb=512:cr=512"
    opts = ['-f','lavfi','-i','sine=d=1','-map','0:v','-map','1:a','-map','1:a','-c:a:0','aac','-c:a:1','pcm_s16le'] if audio else []
    params = f'log-level=error:colorprim=bt2020:transfer={trc}:colormatrix=bt2020nc:repeat-headers=1'
    if trc == 'smpte2084':
        params += ':master-display=G(13250,34500)B(7500,3000)R(34000,16000)WP(15635,16450)L(40000000,1):max-cll=1200,400'
    call(ff,'-v','error','-f','lavfi','-i',graph,*opts,'-c:v','libx265','-x265-params',params,path)


def row(path):
    frame = call(ff,'-v','error','-i',path,'-frames:v','1','-pix_fmt','rgb24','-f','rawvideo','-')
    assert len(frame) == 320*180*3
    return frame[320*90*3:320*91*3:3]


with tempfile.TemporaryDirectory(prefix='HDR [тест] ') as folder:
    temp = Path(folder)
    ru, en = runner('ru'), runner('en')
    pq, hlg, sdr, unknown = [temp / n for n in ('тест PQ.mkv', "HLG's.mp4", 'SDR.mp4', 'unknown.mp4')]
    ramp(pq, 'smpte2084', True)
    ramp(hlg, 'arib-std-b67')
    ramp(sdr, 'bt709')
    call(ff,'-v','error','-f','lavfi','-i','testsrc2=s=160x90:d=1','-c:v','libx264',unknown)
    originals = {p:p.read_bytes() for p in (pq,hlg,sdr,unknown)}
    for mode in modes:
        log = run(ru, 'sdr', mode, pq, hlg)
        assert b'1200 nit' in log and b'HLG' in log, log
        for src in (pq,hlg):
            out = temp / f'{src.stem} (SDR {mode}).mp4'
            data = json.loads(call(probe,'-v','error','-show_streams','-show_frames','-of','json',out))
            streams = data['streams']
            assert [s['codec_name'] for s in streams] == ['h264'] + (['aac','aac'] if src == pq else [])
            v = streams[0]
            assert v['pix_fmt'] == 'yuv420p' and v['color_range'] == 'tv' and int(v['nb_frames']) == 8
            assert all(v[tag] == 'bt709' for tag in ('color_transfer','color_primaries','color_space'))
            assert 'Mastering display' not in str(data) and 'Content light' not in str(data)
            run(en,'sdrpreview',mode,src)
            png = temp / f'{src.stem} (SDR preview {mode}).png'
            a,b = row(out),row(png)
            assert sum(abs(x-y) for x,y in zip(a,b))/len(a) < 5
            assert a[3] < 15 and a[-4] > 220 and a[-4]-a[240] > 5, (mode, list(a[::32]))
            if src == hlg and mode == 'hable':
                # For a neutral HLG ramp this curve is nearly the identity in code values.
                # Check against the HLG EOTF, Hable curve and SDR display gamma.
                def filmic(x):
                    return (x*(0.15*x+0.05)+0.004)/(x*(0.15*x+0.5)+0.06)-0.02/0.3

                for pos in range(32,320,32):
                    x = pos/320
                    light = x*x/3 if x <= 0.5 else (math.exp((x-0.55991073)/0.17883277)+0.28466892)/12
                    expected = 255*(filmic(10*light**1.2)/filmic(10))**(1/2.4)
                    assert abs(a[pos]-expected) < 5, (pos, a[pos], expected)
                assert a[192] < 152 and a[288] > 231
            else:
                assert sum(abs(x-y) for x,y in zip(a,row(src)))/len(a) > 5
            assert all(y-x > 2 for x,y in zip(a[::32],a[32::32]))
            print(src.name, mode, list(a[::32]), flush=True)
    for src in (pq,hlg):
        assert len({row(temp / f'{src.stem} (SDR {m}).mp4') for m in modes}) == 3
    existing = temp / f'{pq.stem} (SDR mobius).mp4'
    saved = existing.read_bytes()
    run(en,'sdr','mobius',sdr,unknown,pq,rc=1)
    assert existing.read_bytes() == saved and (temp / f'{existing.stem} (2).mp4').exists()
    assert not list(temp.glob('SDR (*')) and not list(temp.glob('unknown (*'))
    run(ru,'sdr','hable',pq,rc=2,extra=('-TestCancelAfter','0.001'))
    assert not list(temp.glob('.nss-*'))
    assert all(p.read_bytes() == original for p,original in originals.items())
    print('HDR tests OK')
