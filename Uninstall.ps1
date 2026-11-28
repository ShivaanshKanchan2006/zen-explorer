$ErrorActionPreference = 'Stop'
foreach ($view in @([Microsoft.Win32.RegistryView]::Registry32,[Microsoft.Win32.RegistryView]::Registry64)) {
 if ($view -eq [Microsoft.Win32.RegistryView]::Registry64 -and ![Environment]::Is64BitOperatingSystem) { continue }
 $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::CurrentUser,$view)
 try { $base.DeleteSubKeyTree('Software\Mozilla\NativeMessagingHosts\com.zenexplorer.local',$false) } finally { $base.Dispose() }
}
$dest = Join-Path $env:LOCALAPPDATA 'ZenExplorer'
foreach ($name in @('ZenExplorerHost.exe','com.zenexplorer.local.json')) { $p = Join-Path $dest $name; if (Test-Path $p) { Remove-Item -LiteralPath $p } }
Write-Host 'Helper removed. Remove the temporary extension in about:debugging. Any optional es.exe was left untouched.'
