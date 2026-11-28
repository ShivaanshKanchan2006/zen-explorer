# Build the companion and optionally its per-user Inno Setup installer. No install or elevation.
param([switch]$Setup,[string]$IsccPath)
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
$version=(Get-Content -Raw -LiteralPath (Join-Path $root 'extension\manifest.json') | ConvertFrom-Json).version
if ($version -notmatch '^\d+\.\d+\.\d+$') { throw 'Invalid version.' }
$framework=Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319'
if (!(Test-Path (Join-Path $framework 'csc.exe'))) { $framework=Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319' }
$csc=Join-Path $framework 'csc.exe'
if (!(Test-Path $csc)) { throw 'Windows .NET Framework compiler missing.' }
$dist=Join-Path $root 'dist'; New-Item -ItemType Directory -Force -Path $dist | Out-Null
$exe=Join-Path $dist 'ZenExplorerHost.exe'
$refs=@('System.Web.Extensions.dll','Microsoft.VisualBasic.dll','System.Windows.Forms.dll','System.Drawing.dll','System.Core.dll','System.Xml.dll','System.IO.Compression.dll','System.IO.Compression.FileSystem.dll') | ForEach-Object { '/reference:'+(Join-Path $framework $_) }
& $csc /nologo /target:exe /optimize+ /platform:anycpu /codepage:65001 "/out:$exe" @refs (Join-Path $root 'native\Host.cs')
if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath $exe)) { throw 'Native compilation failed.' }
$actual=(& $exe --version | Out-String).Trim()
if ($LASTEXITCODE -ne 0 -or $actual -ne $version) { throw 'Native version mismatch.' }
$hash=(Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash
if ($Setup) {
 if (!$IsccPath) { $cmd=Get-Command ISCC.exe -ErrorAction SilentlyContinue; if ($cmd) { $IsccPath=$cmd.Source } else { $IsccPath=Join-Path ${env:ProgramFiles(x86)} 'Inno Setup 6\ISCC.exe' } }
 if (!(Test-Path -LiteralPath $IsccPath)) { throw 'Install Inno Setup 6 on the build machine or pass -IsccPath.' }
 & $IsccPath "/DAppVersion=$version" "/DHostSha256=$hash" (Join-Path $PSScriptRoot 'Companion.iss')
 if ($LASTEXITCODE -ne 0) { throw 'Installer compilation failed.' }
 if (!(Test-Path -LiteralPath (Join-Path $dist "ZenExplorer-Companion-v$version.exe"))) { throw 'Installer not found.' }
}
Write-Host "Built v$version. Host SHA-256: $hash"
