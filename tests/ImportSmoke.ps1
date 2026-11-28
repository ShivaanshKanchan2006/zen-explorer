# Run after installing the matching release. All writes stay inside a new temporary directory.
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'NativeTestSupport.ps1')
$exe=Join-Path $env:LOCALAPPDATA 'ZenExplorer\ZenExplorerHost.exe'
if (!(Test-Path -LiteralPath $exe)) { throw 'Install the helper first.' }
$root=Join-Path ([IO.Path]::GetTempPath()) ('zen-import-test-'+[Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $root | Out-Null
function Invoke-Import([string]$Name,[byte[]]$Bytes,[string]$Mode='complete',[bool]$KeepBoth=$false) {
 $psi=New-Object Diagnostics.ProcessStartInfo
 $psi.FileName=$exe;$psi.UseShellExecute=$false;$psi.CreateNoWindow=$true;$psi.RedirectStandardInput=$true;$psi.RedirectStandardOutput=$true
 $p=[Diagnostics.Process]::Start($psi)
 try {
  $out=$p.StandardInput.BaseStream
  function Send-Frame([hashtable]$m) { $b=[Text.Encoding]::UTF8.GetBytes(($m|ConvertTo-Json -Compress));$h=[BitConverter]::GetBytes([int]$b.Length);$out.Write($h,0,4);$out.Write($b,0,$b.Length);$out.Flush() }
  function Receive-Frame { Read-TestFrame $p }
  Send-Frame @{op='importFile';path=$root;name=$Name;size=$Bytes.Length;keepBoth=$KeepBoth}
  $r=Receive-Frame
  if($r.eventType -ne 'importReady'){return $r}
  $offset=0
  while($offset -lt $Bytes.Length){
   $count=[Math]::Min(256*1024,$Bytes.Length-$offset)
   Send-Frame @{op='importChunk';offset=$offset;data=[Convert]::ToBase64String($Bytes,$offset,$count)}
   $r=Receive-Frame;$offset+=$count
   if($r.eventType -ne 'importReady' -or $r.done -ne $offset){throw 'Incorrect chunk acknowledgement.'}
   if($Mode -eq 'cancel'){Send-Frame @{op='cancel'};return (Receive-Frame)}
   if($Mode -eq 'short'){break}
  }
  Send-Frame @{op='finishImport'};return (Receive-Frame)
 } finally { Close-TestHost $p }
}
try {
 $data=New-Object byte[] (600*1024);(New-Object Random).NextBytes($data)
 $r=Invoke-Import 'payload.bin' $data
 if(!$r.ok){throw $r.error}
 $actual=[IO.File]::ReadAllBytes((Join-Path $root 'payload.bin'))
 if([Convert]::ToBase64String($actual) -ne [Convert]::ToBase64String($data)){throw 'Imported bytes differ.'}
 $r=Invoke-Import 'payload.bin' $data
 if($r.ok){throw 'Collision should have been blocked.'}
 $r=Invoke-Import 'payload.bin' $data 'complete' $true
 if(!$r.ok -or !(Test-Path (Join-Path $root 'payload (2).bin'))){throw 'Keep-both failed.'}
 $r=Invoke-Import 'cancelled.bin' $data 'cancel'
 if($r.ok -or !$r.cancelled -or (Test-Path (Join-Path $root 'cancelled.bin'))){throw 'Cancellation failed.'}
 $r=Invoke-Import 'short.bin' $data 'short'
 if($r.ok -or (Test-Path (Join-Path $root 'short.bin'))){throw 'Truncated import was published.'}
 $r=Invoke-Import '..\escape.bin' $data
 if($r.ok){throw 'Invalid filename accepted.'}
 $r=Invoke-Import 'empty.bin' ([byte[]]@())
 if(!$r.ok -or (Get-Item (Join-Path $root 'empty.bin')).Length -ne 0){throw 'Empty file import failed.'}
 if(@(Get-ChildItem -LiteralPath $root -Force -Filter '.zen-import-*.tmp').Count){throw 'Staging files left behind.'}
 Write-Host 'PASS: import integrity, collision, keep both, cancel, truncated input, invalid names, empty file, cleanup.' -ForegroundColor Green
} finally { Remove-Item -LiteralPath $root -Recurse -Force }
