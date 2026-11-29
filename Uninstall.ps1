$ErrorActionPreference = 'Stop'
$dest = Join-Path $env:LOCALAPPDATA 'ZenExplorer'
$manifest = Join-Path $dest 'com.zenexplorer.local.json'
$registryPath='Software\Mozilla\NativeMessagingHosts\com.zenexplorer.local'
$views=@([Microsoft.Win32.RegistryView]::Registry32)
if ([Environment]::Is64BitOperatingSystem) { $views += [Microsoft.Win32.RegistryView]::Registry64 }
# Do not alter registrations that point somewhere else.
foreach ($view in $views) {
 $base=[Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::CurrentUser,$view)
 try { $key=$base.OpenSubKey($registryPath); if ($key) { try { $value=$key.GetValue(''); if ($value -and $value -ne $manifest) { throw 'A different native registration exists. Inspect it before uninstalling.' } } finally { $key.Dispose() } } } finally { $base.Dispose() }
}
$exe=Join-Path $dest 'ZenExplorerHost.exe'
if (Test-Path -LiteralPath $exe) { Remove-Item -LiteralPath $exe }
foreach ($view in $views) {
 $base=[Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::CurrentUser,$view)
 try { $key=$base.OpenSubKey($registryPath,$true); if ($key) { try { if ($key.GetValue('') -eq $manifest) { $key.DeleteValue('',$false) }; $empty=($key.ValueCount -eq 0 -and $key.SubKeyCount -eq 0) } finally { $key.Dispose() }; if ($empty) { $base.DeleteSubKey($registryPath,$false) } } } finally { $base.Dispose() }
}
if (Test-Path -LiteralPath $manifest) { Remove-Item -LiteralPath $manifest }
Write-Host 'Companion removed. Remove the extension in the browser. Optional es.exe was left untouched.'
