# Small disposable same-volume transfer benchmark. No real user files are selected.
param([ValidateRange(1,3)][int]$Runs=2,[ValidateRange(8,64)][int]$SizeMiB=32,[string]$CsvPath)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'NativeTestSupport.ps1')
$exe=Join-Path $env:LOCALAPPDATA 'ZenExplorer\ZenExplorerHost.exe'
$version=(& $exe --version | Out-String).Trim()
if ($LASTEXITCODE -ne 0 -or $version -ne '1.0.1') { throw 'Install the matching helper first.' }
$root=Join-Path ([IO.Path]::GetTempPath()) ('zen-transfer-benchmark-'+[Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $root | Out-Null
try {
 $source=Join-Path $root 'fixture.bin'
 $buffer=New-Object byte[] (1MB);$random=New-Object System.Random(1128)
 $fileStream=[IO.File]::Open($source,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
 try { for($i=0;$i -lt $SizeMiB;$i++) {$random.NextBytes($buffer);$fileStream.Write($buffer,0,$buffer.Length)} } finally {$fileStream.Dispose()}
 $expected=(Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash
 $results=for($i=0;$i -lt $Runs;$i++) {
  foreach($verify in @($false,$true)) {
   $dest=Join-Path $root ('dest-'+$i+'-'+$verify)
   New-Item -ItemType Directory -Path $dest | Out-Null
   $psi=New-Object Diagnostics.ProcessStartInfo
   $psi.FileName=$exe;$psi.UseShellExecute=$false;$psi.CreateNoWindow=$true;$psi.RedirectStandardInput=$true;$psi.RedirectStandardOutput=$true
   $clock=[Diagnostics.Stopwatch]::StartNew();$p=[Diagnostics.Process]::Start($psi)
   try {
    $request=@{op='copyStream';source=$source;path=$dest;verify=$verify;clientVersion=$version}
    $payload=[Text.Encoding]::UTF8.GetBytes(($request | ConvertTo-Json -Compress -Depth 5));$head=[BitConverter]::GetBytes([int]$payload.Length)
    $s=$p.StandardInput.BaseStream;$s.Write($head,0,4);$s.Write($payload,0,$payload.Length);$s.Flush()
    do { if($clock.Elapsed.TotalSeconds -gt 120){throw 'Disposable transfer benchmark exceeded 120 seconds.'};$response=Read-TestFrame $p 30 } while($response.eventType -eq 'progress')
    $elapsed=$clock.Elapsed.TotalMilliseconds
    if(!$response.ok){throw $response.error}
    $target=Join-Path $dest 'fixture.bin'
    if((Get-Item -LiteralPath $target).Length -ne ($SizeMiB*1MB) -or (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash -ne $expected){throw 'Benchmark copy integrity check failed.'}
    [pscustomobject]@{Version=$version;Run=$i+1;Verified=$verify;SizeMiB=$SizeMiB;ElapsedMs=[math]::Round($elapsed,2);EffectiveMiBPerSecond=[math]::Round($SizeMiB/[math]::Max(0.001,$elapsed/1000),2);HashMatch=$true}
   } finally { Close-TestHost $p }
   Remove-Item -LiteralPath $dest -Recurse -Force
  }
 }
 if($CsvPath){$results | Export-Csv -LiteralPath $CsvPath -NoTypeInformation -Encoding UTF8 -NoClobber}
 $results | Format-Table -AutoSize
 Write-Host 'Includes process startup and copy publication, excludes independent post-copy hash check. Small same-volume warm-cache workload; not sustained physical disk or cross-drive throughput.'
} finally { Remove-Item -LiteralPath $root -Recurse -Force }
