"""Exercise interactive Windows PowerShell setup without UAC, Explorer or registry writes."""
import base64
import json
import os
from pathlib import Path
import shutil
import subprocess as sp
import tempfile

# Let Windows PowerShell use its native modules even when run from pwsh.
os.environ.pop('PSModulePath', None)
root = Path(__file__).resolve().parents[1]
src = (root / 'setup/install.ps1').read_text('utf-8-sig')
ps = ['powershell.exe', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File']
choices = base64.b64encode(json.dumps(dict(ff='-', ev='-', lc='-', gpu='')).encode()).decode()

# Simulate administrator status and registered COM servers only in a disposable copy.
# Run a second real PowerShell process with no elevation for the worker phase.
start = src.index('$isAdmin = ')
end = src.index('if ($Worker', start)
src = src[:start] + r"""
$isAdmin = $Worker -or $env:CASE -eq 'admin'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
function Read-Host($prompt) {
    if ($Worker) {throw 'Unexpected prompt in worker'}
    Write-Host "PROMPT $prompt"
    if ($prompt -match 'Nilesoft Shell') {return $env:ANSWER}
    if ($prompt -match 'Trust this build') {return 'n'}
    return ''
}
""" + src[end:]
start = src.index('function Get-RegisteredShells')
end = src.index('function Test-RegisteredShell')
src = src[:start] + r"""
function Get-RegisteredShells {
    if ($env:CASE -eq 'mismatch') {return 'C:\other\shell.dll'}
    if ($env:CASE -eq 'partial') {return (Join-Path $Target 'shell.dll')}
    if ($env:CASE -eq 'delay' -and !$script:delayed) { $script:delayed=$true; return }
    foreach ($n in 1..3) { '"' + (Join-Path $Target 'shell.dll') + '"' }
}
""" + src[end:]
start = src.index('    $registration = [Diagnostics.Process]::Start')
end = src.index('    for ($retry', start)
src = src[:start] + r"""
    Set-Content -LiteralPath (Join-Path $Target 'called') -Value 'yes'
    $code = if ($env:CASE -in 'zero','delay','partial') {0} else {1}
    if ($env:CASE -notin 'stale','zero','delay') {
        [IO.File]::AppendAllText($logPath,"2027-01-02 02:39:54 [info] Register completed successfully.  " + [Environment]::NewLine,[Text.Encoding]::Unicode)
    }
""" + src[end:]
src = src.replace('Start-Sleep -Milliseconds 250', 'Start-Sleep -Milliseconds 5')
src = src.replace("        $launch.Verb = 'runas'", "        if ($env:CASE -eq 'cancel') {throw 'UAC cancelled'}")
src = src.replace("        $child = [Diagnostics.Process]::Start($launch)", """
        if ($launch.WindowStyle -ne 'Hidden' -or $argLine -notmatch '-NonInteractive') {throw 'Unexpected console'}
        if ($env:CASE -eq 'tamper') { $launch.Arguments = $argLine.Replace($encoded, [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($payload.Replace($fingerprints['shell.exe'],'bad')))) }
        $launch.UseShellExecute = $false
        $launch.CreateNoWindow = $true
        $child = [Diagnostics.Process]::Start($launch)""")
start = src.index('        if ($binary.VersionInfo.CompanyName')
src = src[:start] + src[src.index('        $fingerprints[$name] =', start):]
start = src.index("        if ($fingerprints[$name] -eq $knownFiles")
end = src.index('    }\n    if ($Worker)',start)
src = src[:start] + '        if ($env:CASE -eq "trust") { $confirmBuild=$true }\n' + src[end:]
assert 'runas' not in src and 'Process]::Start($shellExe' not in src
assert src.count('[Diagnostics.Process]::Start(') == 1 and 'Start-Process' not in src
with tempfile.TemporaryDirectory(prefix='Setup [test] ') as folder:
    tmp = Path(folder)
    shutil.copytree(root / 'config', tmp / 'config')
    (tmp / 'setup').mkdir()
    script = tmp / 'setup/install.ps1'
    script.write_text(src, 'utf-8-sig')
    for case in ('skip','admin','reported','zero','delay','mismatch','partial','stale','cancel','tamper','trust'):
        target = tmp / ('Тест [1] ' + case)
        target.mkdir()
        (target / 'shell.exe').write_bytes(b'test')
        (target / 'shell.dll').write_bytes(b'dll')
        (target / 'shell.nss').write_text('previous')
        (target / 'shell.log').write_text('[info] Register completed successfully.\r\n','utf-16')
        lang = 'ru' if case in ('admin','reported','skip') else 'en'
        run = sp.run([*ps, script, '-Target', target, '-Offline', '-Lang', lang, '-Theme', 'modern',
                      '-Choices', choices], env=dict(os.environ, CASE=case, ANSWER='n' if case=='skip' else 'y'),
                     capture_output=True, timeout=30)
        log = (run.stdout + run.stderr).decode('utf8','replace')
        failed = case in ('mismatch','partial','stale','cancel','tamper','trust')
        assert run.returncode == int(failed), (case, log)
        assert log.count('PROMPT ') == (3 if case=='trust' else 2), log
        copied = case not in ('cancel','tamper','trust')
        assert (target / 'called').exists() == (copied and case!='skip'), log
        assert ('modern.nss' in (target / 'shell.nss').read_text('utf8')) == copied, log
        if copied:
            backup = next(target.glob('backup/*/shell.nss'))
            assert backup.read_text()=='previous' and backup.parent.name in log, log
            assert log.count('What the menu will have') + log.count('Что будет в меню') == 1, log
        if case in ('stale','partial','mismatch'): assert 'shell.log' in log, log
        print(case, 'OK')
