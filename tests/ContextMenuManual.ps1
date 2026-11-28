# Interactive test: opens real Windows classic context menu on a disposable file.
# This tests the Windows worker directly, not browser native messaging.
$ErrorActionPreference = 'Stop'
$exe = Join-Path $env:LOCALAPPDATA 'ZenExplorer\ZenExplorerHost.exe'
if (!(Test-Path -LiteralPath $exe)) { throw 'Run Install.cmd first.' }
$root = Join-Path ([IO.Path]::GetTempPath()) ('zen-context-menu-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $root | Out-Null
$file = Join-Path $root 'Context menu test.txt'
[IO.File]::WriteAllText($file,'Zen Explorer Context menu test')
try {
 Write-Host 'The Windows classic context menu for Context menu test.txt should appear near the pointer. Press Escape to dismiss it without executing an action.'
 $p = Start-Process -FilePath $exe -ArgumentList ('--shell-action contextMenu "' + $file + '"') -PassThru -Wait
 Write-Host ('Worker exit code: ' + $p.ExitCode)
 if ($p.ExitCode -ne 0) { throw 'Context menu worker reported failure.' }
 Write-Host 'Confirm visually whether the menu appeared. Exit code zero only means Windows accepted the request.'
 Read-Host 'Press Enter after dismissing the menu' | Out-Null
} finally { Remove-Item -LiteralPath $root -Recurse -Force }
