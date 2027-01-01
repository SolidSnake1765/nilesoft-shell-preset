"""Exercise the actual WPF window off-screen in Windows PowerShell 5.1."""
import json
import os
from pathlib import Path
import shutil
import subprocess as sp
import tempfile

root = Path(__file__).resolve().parents[1]
ff = Path(shutil.which('ffmpeg.exe'))
driver = Path(__file__).with_name('pano-driver.ps1').read_text('utf-8-sig')


def exercise(folder, lang, src, case, expected):
    imports = root / 'config' / lang / 'imports'
    menu = (imports / 'ffmpeg.nss').read_text('utf8')
    assert menu.count('-Preset pano ') == 1
    shutil.copyfile(imports / 'ffmpeg.nss', folder / 'ffmpeg.nss')
    for name in ('ffmpeg-run.ps1', 'pano.ps1'):
        script = (imports / name).read_text('utf-8-sig')
        if name == 'pano.ps1':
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
                   '-File', folder / 'ffmpeg-run.ps1', '-FFmpeg', ff, '-Preset', 'pano', '-NoPause', src],
                  env=dict(os.environ, TEMP=str(folder), TMP=str(folder), NSS_CASE=case),
                  capture_output=True, timeout=85)
    log = (proc.stdout + proc.stderr).decode('utf8', 'replace')
    assert proc.returncode == 0 and 'SUCCESS ' + expected in log and 'FAILED' not in log, log
    assert before == src.read_bytes()
    assert not list(folder.glob('nss-pano-*')) and not list(folder.glob('.nss-*'))
    print(lang, case, expected, 'OK', flush=True)
    if os.getenv('NSS_CAPTURE') and case == 'ru':
        shutil.copyfile(folder / 'pano.png', os.environ['NSS_CAPTURE'])


def tag360(path):
    # The test MP4 has moov after mdat. Add the spherical and stereo boxes
    # to its visual sample entry without moving media offsets.
    data = bytearray(path.read_bytes())
    def box(name, payload):
        return (8 + len(payload)).to_bytes(4, 'big') + name + payload
    extra = box(b'sv3d', box(b'svhd', bytes(4)+b'NSS\0') +
                box(b'proj', box(b'prhd', bytes(16)) + box(b'equi', bytes(20)))) + box(b'st3d', bytes(4)+b'\x02')
    start = data.index(b'moov')
    assert start > data.index(b'mdat')
    for key in (b'moov', b'trak', b'mdia', b'minf', b'stbl', b'stsd', b'avc1'):
        start = data.index(key, start)
        size = int.from_bytes(data[start-4:start], 'big')
        data[start-4:start] = (size + len(extra)).to_bytes(4, 'big')
    end = start-4+size
    data[end:end] = extra
    path.write_bytes(data)
    details = sp.check_output([ff.with_name('ffprobe.exe'), '-v', 'error', '-show_streams', path])
    assert b'Spherical Mapping' in details and b'Stereo 3D' in details


for lang in ('ru', 'en'):
    with tempfile.TemporaryDirectory() as tmp:
        folder = Path(tmp)
        src = folder / 'Панорама [360].mp4'
        sound = ['-f', 'lavfi', '-i', 'anullsrc', '-map', '0:v', '-map', '1:a', '-map', '1:a'] if lang == 'ru' else []
        sp.run([ff, '-v', 'error', '-f', 'lavfi', '-i',
                'testsrc2=s=960x480:r=8,drawgrid=w=60:h=60:c=white@0.6,drawbox=x=480:y=0:w=480:h=480:c=blue:t=fill',
                *sound, '-t', '1', '-c:v', 'libx264', src], check=True)
        if sound:
            tag360(src)
        exercise(folder, lang, src, lang, 'export')
        for ext, size in [('png', (1080, 1920)), ('mp4', (1280, 720))]:
            path = folder / (src.stem + '_pano.' + ext)
            streams = json.loads(sp.check_output([ff.with_name('ffprobe.exe'), '-v', 'error',
                                                   '-show_streams', '-of', 'json', path]))['streams']
            v = streams[0]
            assert not any(x['side_data_type'] in ('Spherical Mapping','Stereo 3D') for x in v.get('side_data_list', [])), v
            assert (v['width'], v['height']) == size
            assert len(streams) == (3 if ext == 'mp4' and sound else 1)
            if ext == 'mp4':
                assert v['codec_name'] == 'h264' and int(v['nb_frames']) == 8
            rgb = sp.check_output([ff, '-v', 'error', '-i', path, '-vf', 'scale=1:1',
                                   '-frames:v', '1', '-pix_fmt', 'rgb24', '-f', 'rawvideo', '-'])
            assert rgb[2] > 230 and max(rgb[:2]) < 20, rgb
