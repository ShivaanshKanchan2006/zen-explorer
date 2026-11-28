# One consolidated local release check. Run after Install.cmd, with Zen Explorer tabs closed.
# All test mutations use unique disposable temp directories; no real user data is selected.
param([ValidateRange(3,30)][int]$Runs=7)
$ErrorActionPreference='Stop'
$packageRoot=Split-Path -Parent $PSScriptRoot
$expected=(Get-Content -LiteralPath (Join-Path $packageRoot 'extension\manifest.json') -Raw | ConvertFrom-Json).version
$exe=Join-Path $env:LOCALAPPDATA 'ZenExplorer\ZenExplorerHost.exe'
if (!(Test-Path -LiteralPath $exe)) { throw 'Run Install.cmd first.' }
$actual=(& $exe --version | Out-String).Trim()
if ($LASTEXITCODE -ne 0 -or $actual -ne $expected) { throw "Helper version $actual does not match package $expected. Install matching release first." }
$report=Join-Path $packageRoot ('ReleaseCheck-'+(Get-Date -Format 'yyyyMMdd-HHmmss')+'-'+[Guid]::NewGuid().ToString('N').Substring(0,8))
New-Item -ItemType Directory -Path $report | Out-Null
$results=New-Object 'System.Collections.Generic.List[object]'
$ps=Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
function Run-Check([string]$Name,[string]$Script,[string[]]$Extra=@()) {
 $log=Join-Path $report ($Name+'.log')
 $timer=[Diagnostics.Stopwatch]::StartNew()
 $status='FAIL';$code=-1
 try {
  # Native stderr must not prevent collection of the child exit code.
  $ErrorActionPreference='Continue'
  & $ps -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot $Script) @Extra 2>&1 | Tee-Object -FilePath $log | Out-Host
  $code=$LASTEXITCODE
  if ($code -eq 0) { $status='PASS' }
 } catch { $_ | Out-String | Add-Content -LiteralPath $log; Write-Warning $_.Exception.Message } finally { $ErrorActionPreference='Stop' }
 $results.Add([pscustomobject]@{Check=$Name;Status=$status;ExitCode=$code;Seconds=[math]::Round($timer.Elapsed.TotalSeconds,2)})
 return ($status -eq 'PASS')
}
Write-Host "Zen Explorer $expected release checks (disposable fixtures only)."
Write-Host 'Close existing Zen Explorer tabs before starting. Do not use important data to test new operations.'
$os=[Environment]::OSVersion.VersionString
@("Version: $expected","Windows: $os","64-bit OS: $([Environment]::Is64BitOperatingSystem)","PowerShell: $($PSVersionTable.PSVersion)","Runs per benchmark: $Runs","Date UTC: $([DateTime]::UtcNow.ToString('o'))") | Set-Content -LiteralPath (Join-Path $report 'environment.txt') -Encoding UTF8
$protocolPassed=Run-Check 'protocol' 'ProtocolSmoke.ps1'
$passed=$protocolPassed
foreach ($test in @(@{Name='read-session';File='ReadSessionSmoke.ps1'},@{Name='filesystem';File='WindowsSmoke.ps1'},@{Name='import';File='ImportSmoke.ps1'})) {
 if ($protocolPassed) { $ok=Run-Check $test.Name $test.File; if (!$ok) { $passed=$false } }
 else { $results.Add([pscustomobject]@{Check=$test.Name;Status='BLOCKED';ExitCode=$null;Seconds=$null}) }
}
if ($protocolPassed) { $ok=Run-Check 'transfer-benchmark' 'TransferBenchmark.ps1' @('-CsvPath',(Join-Path $report 'transfer-benchmark.csv'));if (!$ok) { $passed=$false } } else { $results.Add([pscustomobject]@{Check='transfer-benchmark';Status='BLOCKED';ExitCode=$null;Seconds=$null}) }
# Independent disposable fixtures can run after a filesystem assertion fails.
if ($protocolPassed) {
 $fixture=Join-Path ([IO.Path]::GetTempPath()) ('zen-benchmark-'+[Guid]::NewGuid().ToString('N'))
 try {
  New-Item -ItemType Directory -Path $fixture | Out-Null
  foreach ($count in @(25,1200)) {
   $name="benchmark-$count";$folder=Join-Path $fixture $name
   New-Item -ItemType Directory -Path $folder | Out-Null
   for ($i=0;$i -lt $count;$i++) { [IO.File]::WriteAllBytes((Join-Path $folder ('item-{0:D5}.txt' -f $i)),[byte[]]@()) }
   $ok=Run-Check $name 'Benchmark.ps1' @('-Folder',$folder,'-Runs',([string]$Runs),'-CsvPath',(Join-Path $report ($name+'.csv')),'-Label',$name)
   if (!$ok) { $passed=$false }
   $warmName="session-$count"
   $ok=Run-Check $warmName 'SessionBenchmark.ps1' @('-Folder',$folder,'-Runs',([string]$Runs),'-CsvPath',(Join-Path $report ($warmName+'.csv')),'-Label',$warmName)
   if (!$ok) { $passed=$false }
  }
 } catch { $passed=$false; $_ | Out-String | Set-Content -LiteralPath (Join-Path $report 'benchmark-fixture-error.log');Write-Warning $_.Exception.Message; $results.Add([pscustomobject]@{Check='benchmark-fixture';Status='FAIL';ExitCode=$null;Seconds=$null}) }
 finally { if (Test-Path -LiteralPath $fixture) { Remove-Item -LiteralPath $fixture -Recurse -Force } }
} else { foreach($name in @('benchmark-25','benchmark-1200','session-25','session-1200')){$results.Add([pscustomobject]@{Check=$name;Status='BLOCKED';ExitCode=$null;Seconds=$null})} }
$results | Export-Csv -LiteralPath (Join-Path $report 'summary.csv') -NoTypeInformation -Encoding UTF8
$results | Format-Table -AutoSize
Write-Host "Reports saved to: $report"
Write-Host 'Manual Zen checks, actual browser CPU/RAM, cross-drive acceptance, and signing remain separate. Review logs for private paths before sharing.'
if (!$passed) { exit 1 }
Write-Host 'Automated native checks passed. This is not full release approval; inspect optional skips and finish the manual checklist.' -ForegroundColor Green
