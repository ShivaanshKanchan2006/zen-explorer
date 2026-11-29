# Native-only warm-session measurements. Read-only: the runner provides disposable fixture folders.
param([Parameter(Mandatory=$true)][string]$Folder,[ValidateRange(1,30)][int]$Runs=7,[string]$CsvPath,[string]$Label='custom')
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'NativeTestSupport.ps1')
$exe=Join-Path $env:LOCALAPPDATA 'ZenExplorer\ZenExplorerHost.exe'
$version=(& $exe --version | Out-String).Trim()
if ($LASTEXITCODE -ne 0 -or $version -ne '1.1.0') { throw 'Install the matching helper first.' }
$Folder=(Get-Item -LiteralPath $Folder).FullName
function Start-SessionHost {
 $psi=New-Object Diagnostics.ProcessStartInfo
 $psi.FileName=$exe;$psi.UseShellExecute=$false;$psi.CreateNoWindow=$true;$psi.RedirectStandardInput=$true;$psi.RedirectStandardOutput=$true
 return [Diagnostics.Process]::Start($psi)
}
function Measure-SessionRequest([Diagnostics.Process]$Process,[hashtable]$Request,[Diagnostics.Stopwatch]$Clock,[string]$Mode) {
 $Request.clientVersion=$version;$Request.readSession=$true
 $payload=[Text.Encoding]::UTF8.GetBytes(($Request | ConvertTo-Json -Compress -Depth 5));$head=[BitConverter]::GetBytes([int]$payload.Length)
 $s=$Process.StandardInput.BaseStream;$s.Write($head,0,4);$s.Write($payload,0,$payload.Length);$s.Flush()
 $r=Read-TestFrame $Process 60;$elapsed=$Clock.Elapsed.TotalMilliseconds
 if (!$r.ok) { throw $r.error }
 $ws=$null;$private=$null
 try { $Process.Refresh();if (!$Process.HasExited) { $ws=[math]::Round($Process.WorkingSet64/1MB,2);$private=[math]::Round($Process.PrivateMemorySize64/1MB,2) } } catch {}
 [pscustomobject]@{Version=$version;Scenario=$Label;Mode=$Mode;Operation=$Request.op;RoundTripMs=[math]::Round($elapsed,2);NativeScanMs=$r.data.elapsedMs;Entries=$r.data.total;WorkingSetMiB=$ws;PrivateMemoryMiB=$private}
}
$p=$null;$count=0
try {
 $results=for ($i=0;$i -lt $Runs;$i++) {
  if ($null -eq $p -or $count -ge 21) {
   if ($null -ne $p) { Close-TestHost $p;$p=$null }
   $clock=[Diagnostics.Stopwatch]::StartNew();$p=Start-SessionHost
   Measure-SessionRequest $p @{op='home'} $clock 'startup';$count=1
  }
  $clock=[Diagnostics.Stopwatch]::StartNew();Measure-SessionRequest $p @{op='home'} $clock 'warm';$count++
  $clock=[Diagnostics.Stopwatch]::StartNew();Measure-SessionRequest $p @{op='list';path=$Folder} $clock 'warm';$count++
 }
} finally { if ($null -ne $p) { Close-TestHost $p } }
if ($CsvPath) { $results | Export-Csv -LiteralPath $CsvPath -NoTypeInformation -Encoding UTF8 -NoClobber }
$results | Format-Table -AutoSize
$results | Where-Object {$_.Mode -eq 'warm'} | Group-Object Operation | ForEach-Object { $m=$_.Group | Measure-Object RoundTripMs -Average -Minimum -Maximum;[pscustomobject]@{Operation=$_.Name;MeanMs=[math]::Round($m.Average,2);MinMs=$m.Minimum;MaxMs=$m.Maximum} } | Format-Table -AutoSize
Write-Host 'Warm measurements exclude process startup and shutdown. Working-set and private-memory samples describe the helper only, not Zen or total system RAM. Startup rows are kept separate.'
