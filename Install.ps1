# Installs only the local native messaging helper for the current Windows user.
param([string]$PrebuiltHost,[string]$PrebuiltSha256)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$expectedVersion = (Get-Content -LiteralPath (Join-Path $root 'extension\manifest.json') -Raw | ConvertFrom-Json).version
if ($expectedVersion -notmatch '^\d+\.\d+\.\d+$') { throw 'Invalid extension version in manifest.' }
$dest = Join-Path $env:LOCALAPPDATA 'ZenExplorer'
New-Item -ItemType Directory -Force -Path $dest | Out-Null
$framework = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319'
if (!(Test-Path (Join-Path $framework 'csc.exe'))) { $framework = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319' }
$csc = Join-Path $framework 'csc.exe'
if (!$PrebuiltHost -and !(Test-Path $csc)) { throw 'The Windows .NET Framework 4.x C# compiler was not found. Enable/install .NET Framework 4.8 and retry.' }
$source = Join-Path $root 'native\Host.cs'
$exe = Join-Path $dest 'ZenExplorerHost.exe'
$refs = @('System.Web.Extensions.dll','Microsoft.VisualBasic.dll','System.Windows.Forms.dll','System.Drawing.dll','System.Core.dll','System.Xml.dll','System.IO.Compression.dll','System.IO.Compression.FileSystem.dll') | ForEach-Object { '/reference:' + (Join-Path $framework $_) }
$tag = [Guid]::NewGuid().ToString('N')
$tempExe = Join-Path $dest ('ZenExplorerHost-build-' + $tag + '.exe')
$manifest = Join-Path $dest 'com.zenexplorer.local.json'
$tempManifest = Join-Path $dest ('native-manifest-' + $tag + '.tmp')
$backupExe = $tempExe + '.previous'
$backupManifest = $tempManifest + '.previous'
$registryPath = 'Software\Mozilla\NativeMessagingHosts\com.zenexplorer.local'
$views = @([Microsoft.Win32.RegistryView]::Registry32)
if ([Environment]::Is64BitOperatingSystem) { $views += [Microsoft.Win32.RegistryView]::Registry64 }
# Snapshot both registry views before any mutation (some Windows versions share them).
$registryBefore = @()
$registryTouched = $false; $exeChanged = $false; $manifestChanged = $false
$committed = $false; $rollbackFailed = $false
try {
 if ($PrebuiltHost) {
  if ($PrebuiltSha256 -notmatch '^[a-fA-F0-9]{64}$') { throw 'A valid expected SHA-256 is required for a prebuilt companion.' }
  if ((Get-FileHash -LiteralPath $PrebuiltHost -Algorithm SHA256).Hash -ne $PrebuiltSha256) { throw 'Prebuilt companion checksum mismatch.' }
  [IO.File]::Copy($PrebuiltHost,$tempExe,$false)
  if ((Get-FileHash -LiteralPath $tempExe -Algorithm SHA256).Hash -ne $PrebuiltSha256) { throw 'Staged companion checksum mismatch.' }
 } else {
  & $csc /nologo /target:exe /optimize+ /platform:anycpu /codepage:65001 "/out:$tempExe" @refs $source
  if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath $tempExe)) { throw 'Native helper compilation failed. Previous helper was not replaced.' }
 }
 $actualVersion = (& $tempExe --version | Out-String).Trim()
 if ($LASTEXITCODE -ne 0 -or $actualVersion -ne $expectedVersion) { throw "Built helper version mismatch ($actualVersion vs $expectedVersion). Previous helper was not replaced." }
 $payload = @{name='com.zenexplorer.local';description='Zen Explorer local Windows helper';path=$exe;type='stdio';allowed_extensions=@('zen-explorer@local.dev')} | ConvertTo-Json -Depth 4
 [IO.File]::WriteAllText($tempManifest,$payload,(New-Object System.Text.UTF8Encoding($false)))
 foreach ($view in $views) {
  $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::CurrentUser,$view)
  try {
   $key = $base.OpenSubKey($registryPath)
   $entry = @{View=$view; Exists=($null -ne $key); HasDefault=$false; Value=$null; Kind=$null}
   if ($null -ne $key) { try { if ($key.GetValueNames() -contains '') { $entry.HasDefault=$true; $entry.Value=$key.GetValue('', $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames); $entry.Kind=$key.GetValueKind('') } } finally { $key.Dispose() } }
   $registryBefore += $entry
  } finally { $base.Dispose() }
 }
 # Keep old files until BOTH registry writes and read-back checks succeed.
 if (Test-Path -LiteralPath $exe) { [IO.File]::Replace($tempExe,$exe,$backupExe) } else { [IO.File]::Move($tempExe,$exe) }
 $exeChanged = $true
 if (Test-Path -LiteralPath $manifest) { [IO.File]::Replace($tempManifest,$manifest,$backupManifest) } else { [IO.File]::Move($tempManifest,$manifest) }
 $manifestChanged = $true
 $registryTouched = $true
 foreach ($view in $views) {
  $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::CurrentUser,$view)
  try { $key = $base.CreateSubKey($registryPath); try { $key.SetValue('', $manifest, [Microsoft.Win32.RegistryValueKind]::String); if ($key.GetValue('') -ne $manifest) { throw 'Native host registration read-back failed.' } } finally { $key.Dispose() } } finally { $base.Dispose() }
 }
 $committed = $true
} catch {
 $failure = $_
 # Best-effort rollback on caught failures. Never delete unrelated registry values or optional es.exe.
 if ($registryTouched) { foreach ($entry in $registryBefore) {
  try {
   $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::CurrentUser,$entry.View)
   try {
    if ($entry.HasDefault) { $key=$base.CreateSubKey($registryPath); try { $key.SetValue('', $entry.Value, $entry.Kind) } finally { $key.Dispose() } }
    else { $key=$base.OpenSubKey($registryPath,$true); if ($null -ne $key) { try { $key.DeleteValue('', $false); $empty=($key.ValueCount -eq 0 -and $key.SubKeyCount -eq 0) } finally { $key.Dispose() }; if (!$entry.Exists -and $empty) { $base.DeleteSubKey($registryPath,$false) } } }
   } finally { $base.Dispose() }
  } catch { $rollbackFailed=$true; Write-Warning "Registry rollback failed: $_" }
 } }
 foreach ($pair in @(@{Changed=$manifestChanged; Path=$manifest; Backup=$backupManifest},@{Changed=$exeChanged; Path=$exe; Backup=$backupExe})) {
  if (!$pair.Changed) { continue }
  try {
   if (Test-Path -LiteralPath $pair.Backup) {
    if (Test-Path -LiteralPath $pair.Path) { $failedCopy=$pair.Backup+'.failed'; [IO.File]::Replace($pair.Backup,$pair.Path,$failedCopy); Remove-Item -LiteralPath $failedCopy -Force -ErrorAction SilentlyContinue }
    else { [IO.File]::Move($pair.Backup,$pair.Path) }
   }
   elseif (Test-Path -LiteralPath $pair.Path) { Remove-Item -LiteralPath $pair.Path -Force }
  } catch { $rollbackFailed=$true; Write-Warning "File rollback failed for $($pair.Path): $_" }
 }
 if ($rollbackFailed) { Write-Warning "Rollback incomplete. Previous backups, if present, remain at $backupExe and $backupManifest. Reinstall the previous release after closing Zen Explorer." }
 throw $failure
} finally {
 foreach ($p in @($tempExe,$tempManifest)) { if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue } }
 if ($committed) { foreach ($p in @($backupExe,$backupManifest)) { if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue } } }
}
Write-Host "Native helper $expectedVersion installed. No service or scheduled task was created." -ForegroundColor Green
if (!$PrebuiltHost) { Write-Host 'In Zen, open about:debugging#/runtime/this-firefox, click Load Temporary Add-on, and select:'; Write-Host (Join-Path $root 'extension\manifest.json') } else { Write-Host 'Return to Zen Explorer and check the connection.' }
Write-Host 'Optional: put official Everything es.exe in:' $dest
