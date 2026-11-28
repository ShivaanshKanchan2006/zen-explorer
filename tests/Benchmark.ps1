# Read-only native helper benchmark. No files are copied, written or deleted.
param([string]$Folder = $env:USERPROFILE, [ValidateRange(1,30)][int]$Runs = 5, [string]$CsvPath, [string]$Label="custom")
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'NativeTestSupport.ps1')
$exe = Join-Path $env:LOCALAPPDATA 'ZenExplorer\ZenExplorerHost.exe'
if (!(Test-Path -LiteralPath $exe)) { throw 'Run Install.cmd first.' }
$Folder = (Get-Item -LiteralPath $Folder).FullName
function Measure-Request([hashtable]$request) {
 $psi = New-Object Diagnostics.ProcessStartInfo
 $psi.FileName = $exe; $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true; $psi.RedirectStandardInput = $true; $psi.RedirectStandardOutput = $true
 $clock = [Diagnostics.Stopwatch]::StartNew(); $p = [Diagnostics.Process]::Start($psi)
 try {
  $payload = [Text.Encoding]::UTF8.GetBytes(($request | ConvertTo-Json -Compress -Depth 5))
  $s = $p.StandardInput.BaseStream; $prefix = [BitConverter]::GetBytes([int]$payload.Length); $s.Write($prefix,0,4); $s.Write($payload,0,$payload.Length); $s.Flush(); $p.StandardInput.Close()
  $res=Read-TestFrame $p 60
  if (!$res.ok) { throw $res.error }
  if (!$p.WaitForExit(5000)) { throw 'Helper did not exit promptly.' }
  [pscustomobject]@{Version=$version;Scenario=$Label;Operation=$request.op;RoundTripMs=$clock.ElapsedMilliseconds;NativeScanMs=$res.data.elapsedMs;Entries=$res.data.total}
 } finally { Close-TestHost $p }
}
$version=(& $exe --version | Out-String).Trim()
if ($LASTEXITCODE -ne 0) { throw 'Could not read helper version.' }
$results = for ($i=0;$i -lt $Runs;$i++) { Measure-Request @{op='home'}; Measure-Request @{op='list';path=$Folder} }
if ($CsvPath) { $results | Export-Csv -LiteralPath $CsvPath -NoTypeInformation -Encoding UTF8 -NoClobber }
$results | Format-Table -AutoSize
$results | Group-Object Operation | ForEach-Object { $m = $_.Group | Measure-Object -Property RoundTripMs -Average -Minimum -Maximum;  $ordered = @($_.Group | Sort-Object RoundTripMs | ForEach-Object { $_.RoundTripMs }); $n = $ordered.Count; $p50 = $ordered[[int]([Math]::Ceiling($n * 0.5) - 1)]; $p95 = $ordered[[int]([Math]::Ceiling($n * 0.95) - 1)]; [pscustomobject]@{Operation=$_.Name;MeanMs=[math]::Round($m.Average,1);P50Ms=$p50;P95Ms=$p95;MinMs=$m.Minimum;MaxMs=$m.Maximum} } | Format-Table -AutoSize
Write-Host 'Native helper only; excludes browser rendering and does not measure RAM or copy throughput.'
