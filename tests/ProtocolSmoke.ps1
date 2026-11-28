# Negative framing tests. No real files are modified. Import tests use a disposable folder.
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'NativeTestSupport.ps1')
$exe=Join-Path $env:LOCALAPPDATA 'ZenExplorer\ZenExplorerHost.exe'
if (!(Test-Path -LiteralPath $exe)) { throw 'Install the matching helper first.' }
function Start-TestHost {
 $psi=New-Object Diagnostics.ProcessStartInfo
 $psi.FileName=$exe;$psi.UseShellExecute=$false;$psi.CreateNoWindow=$true;$psi.RedirectStandardInput=$true;$psi.RedirectStandardOutput=$true
 return [Diagnostics.Process]::Start($psi)
}
function Send-TestFrame([Diagnostics.Process]$Process,[byte[]]$Bytes,[int]$Declared) {
 if (!$PSBoundParameters.ContainsKey('Declared')) { $Declared=[int]$Bytes.Length }
 $s=$Process.StandardInput.BaseStream;$head=[BitConverter]::GetBytes([int]$Declared)
 $s.Write($head,0,4);$s.Write($Bytes,0,$Bytes.Length);$s.Flush()
}
function Encode([string]$Text){ return ,([Text.Encoding]::UTF8.GetBytes($Text)) }
function Assert-Rejected([string]$Name,[byte[]]$Bytes,[int]$Declared) {
 if (!$PSBoundParameters.ContainsKey('Declared')) { $Declared=[int]$Bytes.Length }
 $p=Start-TestHost
 try { Send-TestFrame $p $Bytes $Declared; $p.StandardInput.Close(); $r=Read-TestFrame $p 15; if ($r.ok -ne $false) { throw "$Name was not rejected." }; Write-Host "PASS: $Name" }
 finally { Close-TestHost $p }
}
Assert-Rejected 'Zero length' ([byte[]]@()) 0
Assert-Rejected 'Negative length' ([byte[]]@()) -1
Assert-Rejected 'Oversized length' ([byte[]]@()) 1000001
Assert-Rejected 'Truncated frame' (Encode '{}') 9
Assert-Rejected 'Malformed UTF-8' ([byte[]]@(0xC0,0xAF))
Assert-Rejected 'Null request' (Encode 'null')
Assert-Rejected 'Malformed JSON' (Encode '{')
Assert-Rejected 'Unsupported operation' (Encode '{"op":"notAnOperation"}')
Assert-Rejected 'Wrong version' (Encode '{"op":"home","clientVersion":"0.0.0"}')
# Protocol v1: build versions may differ only under the exact supported contract.
foreach ($case in @(
 @{Text='{"op":"home","clientVersion":"1.2.0","protocolVersion":1,"capabilityProfile":"core-v1"}';Valid=$true},
 @{Text='{"op":"home","clientVersion":"1.2.0","protocolVersion":2,"capabilityProfile":"core-v1"}';Valid=$false},
 @{Text='{"op":"home","clientVersion":"1.2.0","protocolVersion":"1","capabilityProfile":"core-v1"}';Valid=$false},
 @{Text='{"op":"home","clientVersion":"1.2.0","protocolVersion":1,"capabilityProfile":"unknown"}';Valid=$false},
 @{Text='{"op":"home","clientVersion":"1.1.0","capabilityProfile":"core-v1"}';Valid=$false},
 @{Text='{"op":"home","clientVersion":123,"protocolVersion":1,"capabilityProfile":"core-v1"}';Valid=$false},
 @{Text='{"op":"home","protocolVersion":1,"capabilityProfile":"core-v1"}';Valid=$false})) {
 $p=Start-TestHost
 try { Send-TestFrame $p (Encode $case.Text);$p.StandardInput.Close();$r=Read-TestFrame $p 15
  if ($r.ok -ne $case.Valid) { throw ('Protocol negotiation failed for {0}; expected ok={1}, response ok={2}, error={3}' -f $case.Text,$case.Valid,$r.ok,$r.error) }
  if ($case.Valid -and ($r.data.protocolVersion -ne 1 -or $r.data.capabilityProfile -ne 'core-v1')) { throw 'Protocol contract missing.' }
 } finally { Close-TestHost $p }
}
Write-Host 'PASS: compatible builds, unsupported and malformed protocols, missing client and capability rejection.'
$root=Join-Path ([IO.Path]::GetTempPath()) ('zen-protocol-test-'+[Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $root | Out-Null
try {
 foreach ($case in @(@{Name='Null import frame';Payload=(Encode 'null')},@{Name='Invalid UTF-8 import frame';Payload=([byte[]]@(0xC0,0xAF))},@{Name='Unexpected import frame';Payload=(Encode '{"op":"home"}')},@{Name='Incorrect import offset';Payload=(Encode '{"op":"importChunk","offset":4,"data":"YQ=="}')})) {
  $p=Start-TestHost
  try {
   $start=@{op='importFile';path=$root;name='fixture.bin';size=1}|ConvertTo-Json -Compress
   Send-TestFrame $p (Encode $start);$r=Read-TestFrame $p 15
   if ($r.eventType -ne 'importReady') { throw 'Import fixture could not initialize.' }
   Send-TestFrame $p $case.Payload;$r=Read-TestFrame $p 15
   if ($r.ok -ne $false) { throw "$($case.Name) was not rejected." }
  } finally { Close-TestHost $p }
  if (@(Get-ChildItem -LiteralPath $root -Force).Count -ne 0) { throw 'Failed import left published or staging data.' }
  Write-Host "PASS: $($case.Name), no published or staged file remains."
 }
} finally { Remove-Item -LiteralPath $root -Recurse -Force }
