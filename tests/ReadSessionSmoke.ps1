# Bounded native read-session acceptance tests; no personal files touched.
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'NativeTestSupport.ps1')
$exe=Join-Path $env:LOCALAPPDATA 'ZenExplorer\ZenExplorerHost.exe'
$version=(& $exe --version | Out-String).Trim()
if ($LASTEXITCODE -ne 0 -or $version -ne '1.1.0') { throw 'Install the matching helper first.' }
function Start-ReadHost {
 $psi=New-Object Diagnostics.ProcessStartInfo
 $psi.FileName=$exe;$psi.UseShellExecute=$false;$psi.CreateNoWindow=$true;$psi.RedirectStandardInput=$true;$psi.RedirectStandardOutput=$true
 return [Diagnostics.Process]::Start($psi)
}
function Send-ReadFrame([Diagnostics.Process]$Process,[hashtable]$Request) {
 $payload=[Text.Encoding]::UTF8.GetBytes(($Request | ConvertTo-Json -Compress -Depth 5));$head=[BitConverter]::GetBytes([int]$payload.Length)
 $s=$Process.StandardInput.BaseStream;$s.Write($head,0,4);$s.Write($payload,0,$payload.Length);$s.Flush()
 return Read-TestFrame $Process 20
}
function Assert-Exited([Diagnostics.Process]$Process,[int]$Millis=3000) { if (!$Process.WaitForExit($Millis)) { throw 'Read helper did not exit within the expected limit.' } }
$root=Join-Path ([IO.Path]::GetTempPath()) ('zen-read-session-'+[Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $root | Out-Null
try {
 [IO.File]::WriteAllText((Join-Path $root 'fixture.txt'),'session fixture')
 $hello=@{op='home';clientVersion='1.2.0';protocolVersion=1;capabilityProfile='core-v1';readSession=$true}
 $listing=@{op='list';path=$root;clientVersion='1.2.0';protocolVersion=1;capabilityProfile='core-v1';readSession=$true}
 $p=Start-ReadHost
 try {
  $r=Send-ReadFrame $p $hello;if (!$r.ok -or $r.data.version -ne $version) { throw 'Session handshake failed.' }
  $r=Send-ReadFrame $p $listing;if (!$r.ok -or $r.data.total -ne 1 -or $r.data.items[0].name -ne 'fixture.txt') { throw 'Session listing failed.' }
  $r=Send-ReadFrame $p @{op='properties';path=(Join-Path $root 'fixture.txt');clientVersion=$version;readSession=$true};if (!$r.ok -or $r.data.name -ne 'fixture.txt') { throw 'Session properties failed.' }
  $p.StandardInput.Close();Assert-Exited $p
  Write-Host 'PASS: multiple sequential reads and clean EOF on one process.'
 } finally { Close-TestHost $p }
 foreach ($first in @($true,$false)) {
  $p=Start-ReadHost
  try {
   if (!$first) { $r=Send-ReadFrame $p $hello;if (!$r.ok) { throw 'Session handshake failed.' } }
   $r=Send-ReadFrame $p @{op='newFile';path=$root;name='forbidden.txt';clientVersion='1.2.0';protocolVersion=1;capabilityProfile='core-v1';readSession=$true}
   if ($r.ok -ne $false -or (Test-Path -LiteralPath (Join-Path $root 'forbidden.txt'))) { throw 'Mutation escaped read-only session.' }
   Assert-Exited $p;Write-Host "PASS: mutation rejected (first frame: $first)."
  } finally { Close-TestHost $p }
 }
 foreach ($bad in @(@{op='home';clientVersion='0.0.0';readSession=$true},@{op='home';readSession=$true},@{op='home';clientVersion=$version},@{op='copyStream';clientVersion=$version;readSession=$true})) {
  $p=Start-ReadHost
  try {
   $r=Send-ReadFrame $p $hello;if (!$r.ok) { throw 'Session handshake failed.' }
   $r=Send-ReadFrame $p $bad;if ($r.ok -ne $false) { throw 'Invalid session frame accepted.' };Assert-Exited $p
   Write-Host "PASS: invalid subsequent frame rejected ($($bad.op))."
  } finally { Close-TestHost $p }
 }
 $p=Start-ReadHost
 try {
  for ($i=0;$i -lt 24;$i++) { $r=Send-ReadFrame $p $listing;if (!$r.ok -or $r.data.total -ne 1) { throw "Session request $i failed." } }
  Assert-Exited $p;Write-Host 'PASS: process exits after exactly 24 replies.'
 } finally { Close-TestHost $p }
 $p=Start-ReadHost
 try {
  $r=Send-ReadFrame $p $hello;if (!$r.ok) { throw 'Session handshake failed.' }
  Assert-Exited $p 10000;Write-Host 'PASS: idle read session exits without client EOF.'
 } finally { Close-TestHost $p }
 # The original one-shot contract must still exit even while input remains open.
 $p=Start-ReadHost
 try {
  $r=Send-ReadFrame $p @{op='home';clientVersion=$version};if (!$r.ok) { throw 'One-shot request failed.' }
  Assert-Exited $p;Write-Host 'PASS: one-shot operation still exits after one reply.'
 } finally { Close-TestHost $p }
} finally { Remove-Item -LiteralPath $root -Recurse -Force }
