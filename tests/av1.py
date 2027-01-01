"""AV1 menu and encode tests for Windows PowerShell 5.1 and FFmpeg 9."""
import json
from pathlib import Path
import shutil
import subprocess as sp
import tempfile

root = Path(__file__).resolve().parents[1]
ff = Path(shutil.which('ffmpeg.exe'))
probe = ff.with_name('ffprobe.exe')
profiles = ['balanced','quality','compact']


def call(*args, rc=0):
    p = sp.run(args, capture_output=True, timeout=120)
    if p.returncode != rc:
        raise RuntimeError((args, (p.stdout + p.stderr).decode('utf8', 'replace')[-1300:]))
    return p.stdout


def runner(lang, gpu=False, simulate=''):
    folder = root / 'config' / lang / 'imports'
    menu = (folder / 'ffmpeg.nss').read_text('utf-8-sig')
    for profile in profiles:
        for ext in ('mp4','mkv','webm'):
            assert menu.count(f'-Preset av1 -Value {ext}:{profile} ') == 1
        assert menu.count(f'-Preset av1sample -Value mp4:{profile} ') == 1
    script = (folder / 'ffmpeg-run.ps1').read_text('utf-8-sig')
    anchor = '$cfg = Get-ItemProperty -Path $RegKey -ErrorAction SilentlyContinue'
    assert script.count(anchor)==1
    script = script.replace(anchor,"$cfg = @{Mode='replace'; Encoder='%s'}" % ('gpu' if gpu else 'cpu'))
    script = script.replace('[Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile','throw #')
    if simulate=='fail':
        script = script.replace('if (!$CpuOnly -and $cfg.Encoder', "if (!$CpuOnly) { $encoder='av1_invalid' } elseif (!$CpuOnly -and $cfg.Encoder")
    if simulate=='aom':
        script = script.replace("'libsvtav1','libaom-av1'", "'libaom-av1'")
    path=temp/(lang+simulate+str(gpu)+'.ps1')
    path.write_text(script,encoding='utf-8-sig')
    return path


def run(script, value, *files, action='av1', rc=0, extra=()):
    return call('powershell.exe','-NoProfile','-NonInteractive','-ExecutionPolicy','Bypass','-File',script,
                '-FFmpeg',ff,'-NoPause','-Preset',action,'-Value',value,*extra,*files,rc=rc)


def streams(path):
    return json.loads(call(probe,'-v','error','-count_frames','-show_streams','-of','json',path))['streams']


def audio(path):
    return call(ff,'-v','error','-i',path,'-map','0:a:1','-c','copy','-f','data','-')


with tempfile.TemporaryDirectory(prefix='AV1 [тест] ') as scratch:
    temp=Path(scratch)
    ru,en=runner('ru'),runner('en')
    src=temp/"клип [1]'s.mkv"
    sub=temp/'test.srt'
    sub.write_text('1\n00:00:00,000 --> 00:00:00,700\nTest\n','utf8')
    call(ff,'-v','error','-f','lavfi','-i','testsrc2=s=320x180:r=8:d=1',
         '-f','lavfi','-i','sine=d=1','-i',sub,'-map','0:v','-map','1:a','-map','1:a','-map','2:s',
         '-c:v','libx264','-c:a:0','aac','-c:a:1','flac','-c:s','srt',src)
    original=src.read_bytes()
    for ext,codecs in [('mp4',['aac','aac']),('mkv',['aac','flac','subrip']),('webm',['opus','opus'])]:
        for profile in profiles:
            log=run(ru if profile=='balanced' else en,ext+':'+profile,src)
            assert b'Svt[info]' not in log
            result=temp/f'{src.stem} (AV1 {profile}).{ext}'
            tracks=streams(result)
            assert [s['codec_name'] for s in tracks]==['av1']+codecs,tracks
            assert int(tracks[0]['nb_read_frames'])==8
            if ext=='mkv':
                assert audio(result)==audio(src)
            print(ext,profile,'OK',flush=True)
    hdr=temp/'hdr.mp4'
    call(ff,'-v','error','-f','lavfi','-i','testsrc2=s=256x144:r=5:d=1,format=yuv420p10le',
         '-c:v','libx265','-x265-params','log-level=error:colorprim=bt2020:transfer=smpte2084:colormatrix=bt2020nc',hdr)
    odd=temp/'odd.mkv'
    call(ff,'-v','error','-f','lavfi','-i','testsrc=s=161x129:r=5:d=11','-c:v','ffv1',odd)
    run(ru,'mp4:balanced',hdr,odd)
    v,=streams(temp/'hdr (AV1 balanced).mp4')
    assert (v['pix_fmt'],v['color_transfer'],v['color_primaries'],v['color_space'])==('yuv420p10le','smpte2084','bt2020','bt2020nc')
    v,=streams(temp/'odd (AV1 balanced).mp4')
    assert (v['width'],v['height'],v['nb_read_frames'])==(160,128,'55')
    run(en,'mp4:balanced',odd,action='av1sample')
    assert streams(temp/'odd (AV1 sample balanced).mp4')[0]['nb_read_frames']=='50'
    first=temp/f'{src.stem} (AV1 balanced).mp4'
    prior=first.read_bytes()
    for n,mode in enumerate(('fail','aom',''),2):
        log=run(runner('en',mode!='aom',mode),'mp4:balanced',src)
        assert streams(temp/f'{first.stem} ({n}).mp4')[0]['codec_name']=='av1'
        if mode=='fail':
            assert b'Retrying on CPU' in log
        if mode=='aom':
            assert b'libaom-av1' in log
        print(mode or 'auto',log.decode('utf8','replace').splitlines()[3],flush=True)
    run(ru,'mp4:quality',odd,rc=2,extra=('-TestCancelAfter','0.001'))
    run(en,'mp4:unknown',src,rc=1)
    assert src.read_bytes()==original and first.read_bytes()==prior
    assert not list(temp.glob('.nss-*'))
    print('AV1 tests OK')
