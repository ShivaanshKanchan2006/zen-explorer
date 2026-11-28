# Interactive test: opens real Windows Properties on a disposable file.
# This tests the Windows worker directly, not browser native messaging.
$ErrorActionPreference = 'Stop'
$exe = Join-Path $env:LOCALAPPDATA 'ZenExplorer\ZenExplorerHost.exe'
if (!(Test-Path -LiteralPath $exe)) { throw 'Run Install.cmd first.' }
$root = Join-Path ([IO.Path]::GetTempPath()) ('zen-properties-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $root | Out-Null
$file = Join-Path $root 'Properties test.txt'
[IO.File]::WriteAllText($file,'Zen Explorer Properties test')
try {
 Write-Host 'The Windows Properties dialog for Properties test.txt should appear. Close it to finish. Alt+Tab if necessary.'
 $p = Start-Process -FilePath $exe -ArgumentList ('--shell-action properties "' + $file + '"') -PassThru -Wait
 Write-Host ('Worker exit code: ' + $p.ExitCode)
 if ($p.ExitCode -ne 0) { throw 'Properties worker reported failure.' }
 Write-Host 'Confirm visually whether the dialog appeared. Exit code zero only means Windows accepted the request.'
 Read-Host 'Press Enter after closing the Properties dialog' | Out-Null
} finally { Remove-Item -LiteralPath $root -Recurse -Force }
