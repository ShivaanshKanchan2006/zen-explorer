# Isolated Windows CI only; never replace a personal clipboard.
$ErrorActionPreference='Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_OS -ne 'Windows') { throw 'CI-only test.' }
. (Join-Path $PSScriptRoot 'NativeTestSupport.ps1')
$exe=Join-Path $env:LOCALAPPDATA 'ZenExplorer\ZenExplorerHost.exe'
function Invoke-Extra([hashtable]$request,[switch]$Stream,[switch]$Cancel) {
 $psi=New-Object Diagnostics.ProcessStartInfo
 $psi.FileName=$exe;$psi.UseShellExecute=$false;$psi.CreateNoWindow=$true;$psi.RedirectStandardInput=$true;$psi.RedirectStandardOutput=$true
 $p=[Diagnostics.Process]::Start($psi)
 try {
  function Send([hashtable]$message) {
   $bytes=[Text.Encoding]::UTF8.GetBytes(($message|ConvertTo-Json -Compress -Depth 6))
   $s=$p.StandardInput.BaseStream;$h=[BitConverter]::GetBytes([int]$bytes.Length);$s.Write($h,0,4);$s.Write($bytes,0,$bytes.Length);$s.Flush()
  }
  Send $request
  if(!$Stream){$p.StandardInput.Close()}
  $sent=$false;$clock=[Diagnostics.Stopwatch]::StartNew()
  while($true){
   if($clock.Elapsed.TotalSeconds -gt 180){throw 'Extra test timeout'}
   $response=Read-TestFrame $p -TimeoutSeconds 30
   if($response.eventType -eq 'progress'){if($Cancel -and !$sent){Send @{op='cancel'};$sent=$true};continue}
   return $response
  }
 }finally{Close-TestHost $p}
}
function Require-Ok($result){if(!$result.ok){throw ('Native request failed: '+$result.error)};return $result.data}
function Check([bool]$condition,[string]$message){if(!$condition){throw $message}}
$root=Join-Path ([IO.Path]::GetTempPath()) ('zen-extra-'+[Guid]::NewGuid().ToString('N'))
$other=$null;$clipboardAvailable=$false
New-Item -ItemType Directory -Path $root | Out-Null
try {
 $a=Join-Path $root 'clipboard-a.txt';$b=Join-Path $root 'clipboard-b.txt'
 [IO.File]::WriteAllText($a,'clipboard fixture A');[IO.File]::WriteAllText($b,'clipboard fixture B')
 Add-Type -AssemblyName System.Windows.Forms
 try{[Windows.Forms.Clipboard]::SetText('Zen CI clipboard probe');$clipboardAvailable=([Windows.Forms.Clipboard]::GetText() -eq 'Zen CI clipboard probe')}catch{Write-Warning 'Clipboard unavailable in this runner session.'}
 if($clipboardAvailable){
  $null=Require-Ok (Invoke-Extra @{op='copyWindows';paths=@($a);move=$false})
  $copied=Require-Ok (Invoke-Extra @{op='readWindows'})
  Check ($copied.paths.Count -eq 1 -and $copied.paths[0] -eq $a -and !$copied.move) 'Copy clipboard format mismatch'
  $null=Require-Ok (Invoke-Extra @{op='copyWindows';paths=@($a);move=$true})
  $cut=Require-Ok (Invoke-Extra @{op='readWindows'})
  Check ($cut.move -and $cut.paths[0] -eq $a -and $cut.sequence) 'Cut clipboard format mismatch'
  $null=Require-Ok (Invoke-Extra @{op='copyWindows';paths=@($b);move=$true})
  $stale=Require-Ok (Invoke-Extra @{op='clearMovedClipboard';sequence=$cut.sequence})
  Check (!$stale.cleared) 'Stale token cleared newer clipboard'
  $new=Require-Ok (Invoke-Extra @{op='readWindows'})
  Check ($new.paths[0] -eq $b -and $new.move) 'New clipboard content lost'
  $clear=Require-Ok (Invoke-Extra @{op='clearMovedClipboard';sequence=$new.sequence})
  Check $clear.cleared 'Current clipboard did not clear'
  Check (!(Invoke-Extra @{op='readWindows'}).ok) 'Cleared clipboard still returned files'
  [Windows.Forms.Clipboard]::SetText('Zen CI plain text')
  Check (!(Invoke-Extra @{op='readWindows'}).ok) 'Plain text accepted as file clipboard'
  Write-Host 'PASS: real Windows clipboard formats, stale token, clear and text rejection.'
 }else{Write-Host 'SKIP: Windows clipboard inaccessible in runner session.'}
 $sourceDrive=[IO.Path]::GetPathRoot($root).TrimEnd('\')
 $volumes=@(Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3')
 $sourceVolume=$volumes|Where-Object DeviceID -eq $sourceDrive|Select-Object -First 1
 if($sourceVolume -and $sourceVolume.VolumeSerialNumber){
  foreach($volume in $volumes){
   if($volume.DeviceID -eq $sourceDrive -or !$volume.VolumeSerialNumber -or $volume.VolumeSerialNumber -eq $sourceVolume.VolumeSerialNumber -or $volume.FreeSpace -lt 256MB){continue}
   $candidate=Join-Path ($volume.DeviceID+'\') ('zen-extra-'+[Guid]::NewGuid().ToString('N'))
   try{New-Item -ItemType Directory -Path $candidate -ErrorAction Stop|Out-Null;$other=$candidate;break}catch{continue}
  }
 }
 if($other){
  $move=Join-Path $root 'cross.txt';$target=Join-Path $other 'cross.txt'
  [IO.File]::WriteAllText($move,'cross-volume fixture');$hash=(Get-FileHash -LiteralPath $move).Hash
  $m=Require-Ok (Invoke-Extra @{op='moveStream';source=$move;path=$other} -Stream)
  Check ($m.ok -and !(Test-Path -LiteralPath $move) -and (Get-FileHash -LiteralPath $target).Hash -eq $hash) 'Cross-volume move content/source mismatch'
  [IO.File]::WriteAllText($move,'preserve me')
  $collision=Invoke-Extra @{op='moveStream';source=$move;path=$other} -Stream
  Check (!$collision.ok -and [IO.File]::ReadAllText($move) -eq 'preserve me' -and (Get-FileHash -LiteralPath $target).Hash -eq $hash) 'Cross-volume collision modified files'
  $m=Require-Ok (Invoke-Extra @{op='moveStream';source=$move;path=$other;keepBoth=$true} -Stream)
  Check ($m.ok -and !(Test-Path -LiteralPath $move) -and [IO.File]::ReadAllText((Join-Path $other 'cross (2).txt')) -eq 'preserve me') 'Cross-volume keep both failed'
  $folder=Join-Path $root 'tree';[IO.Directory]::CreateDirectory((Join-Path $folder 'nested'))|Out-Null
  [IO.File]::WriteAllText((Join-Path $folder 'nested\child.txt'),'folder fixture')
  $m=Require-Ok (Invoke-Extra @{op='move';paths=@($folder);path=$other})
  Check ($m.results[0].ok -and !(Test-Path -LiteralPath $folder) -and [IO.File]::ReadAllText((Join-Path $other 'tree\nested\child.txt')) -eq 'folder fixture') 'Cross-volume directory move failed'
  $big=Join-Path $root 'cancel-cross.bin';$stream=[IO.File]::Create($big);try{$stream.SetLength(64MB)}finally{$stream.Dispose()}
  $hash=(Get-FileHash -LiteralPath $big).Hash
  $m=Invoke-Extra @{op='moveStream';source=$big;path=$other} -Stream -Cancel
  $final=Join-Path $other 'cancel-cross.bin'
  if($m.cancelled){Check ((Test-Path -LiteralPath $big) -and !(Test-Path -LiteralPath $final) -and (Get-FileHash -LiteralPath $big).Hash -eq $hash) 'Cancelled cross-volume move lost or published data'}
  elseif($m.ok -and $m.data.ok){Check (!(Test-Path -LiteralPath $big) -and (Get-FileHash -LiteralPath $final).Hash -eq $hash) 'Completed cross-volume move content mismatch';Write-Host 'Cancellation arrived after completion (valid race).'}
  else{throw ('Cross-volume cancellation failed: '+$m.error)}
  Check (@(Get-ChildItem -LiteralPath $other -Force|Where-Object Name -like '.zen-*').Count -eq 0) 'Cross-volume staging residue'
  Write-Host 'PASS: distinct fixed volumes, move, collision, keep both, directory move and cancellation outcome.'
 }else{Write-Host 'SKIP: no second writable fixed volume with distinct serial number.'}
}finally{
 if($clipboardAvailable){try{[Windows.Forms.Clipboard]::Clear()}catch{}}
 if($other -and (Test-Path -LiteralPath $other)){Remove-Item -LiteralPath $other -Recurse -Force}
 if(Test-Path -LiteralPath $root){Remove-Item -LiteralPath $root -Recurse -Force}
}
