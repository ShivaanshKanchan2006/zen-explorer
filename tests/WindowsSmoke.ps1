# Run AFTER Install.ps1. Tests only files created in a unique temporary folder.
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'NativeTestSupport.ps1')
$exe = Join-Path $env:LOCALAPPDATA 'ZenExplorer\ZenExplorerHost.exe'
if (!(Test-Path $exe)) { throw 'Run Install.ps1 first.' }
function Invoke-Host([hashtable]$request) {
 $psi = New-Object Diagnostics.ProcessStartInfo
 $psi.FileName = $exe; $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true; $psi.RedirectStandardInput = $true; $psi.RedirectStandardOutput = $true
 $p = [Diagnostics.Process]::Start($psi)
 try {
  $payload = [Text.Encoding]::UTF8.GetBytes(($request | ConvertTo-Json -Compress -Depth 5))
  $s = $p.StandardInput.BaseStream; $prefix = [BitConverter]::GetBytes([int]$payload.Length); $s.Write($prefix,0,4); $s.Write($payload,0,$payload.Length); $s.Flush(); $p.StandardInput.Close()
  $res = Read-TestFrame $p
  if (!$res.ok) { throw ("Native operation {0}: {1}" -f $request.op,$res.error) }; $res.data
 } finally { Close-TestHost $p }
}
# A live port simulation: keep stdin open while receiving progress, optionally request cancellation.
function Invoke-StreamHost([hashtable]$request,[switch]$Cancel) {
 $psi = New-Object Diagnostics.ProcessStartInfo
 $psi.FileName=$exe; $psi.UseShellExecute=$false; $psi.CreateNoWindow=$true; $psi.RedirectStandardInput=$true; $psi.RedirectStandardOutput=$true
 $p=[Diagnostics.Process]::Start($psi)
 try {
  $stream=$p.StandardInput.BaseStream
  function Send-Message([hashtable]$message) {
   $data=[Text.Encoding]::UTF8.GetBytes(($message | ConvertTo-Json -Compress -Depth 5)); $prefix=[BitConverter]::GetBytes([int]$data.Length)
   $stream.Write($prefix,0,4);$stream.Write($data,0,$data.Length);$stream.Flush()
  }
  Send-Message $request
  $progressCount=0;$sent=$false;$totalClock=[Diagnostics.Stopwatch]::StartNew()
  while ($true) {
   if($totalClock.Elapsed.TotalSeconds -gt 300){throw 'Disposable streamed test exceeded five minutes.'}
   $response=Read-TestFrame $p
   if($response.eventType -eq 'progress') {
    $progressCount++; if($Cancel -and !$sent){Send-Message @{op='cancel'};$sent=$true};continue
   }
   return [pscustomobject]@{response=$response;progress=$progressCount}
  }
 } finally { Close-TestHost $p }
}
$root = Join-Path ([IO.Path]::GetTempPath()) ('zen-explorer-test-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $root | Out-Null
try {
 Write-Host 'CHECK: Home, helper version, path validation and basic listing'
 $homeResponse = Invoke-Host @{op='home'}; if ($homeResponse.version -ne '1.1.0') { throw 'Wrong helper version; run the new installer.' }
 $blocked=$false;try{$null=Invoke-Host @{op='home';clientVersion='0.0.0'}}catch{$blocked=$_.Exception.Message -match 'version mismatch'};if(!$blocked){throw 'Client/helper version mismatch not rejected.'}
 $blocked=$false;try{$null=Invoke-Host @{op='properties';path=(Join-Path $root 'CON.txt')}}catch{$blocked=$_.Exception.Message -match 'Reserved Windows file name'};if(!$blocked){throw 'Reserved device name not rejected.'}
 $null = Invoke-Host @{op='newFolder';path=$root;name='destination'}
 $file = Join-Path $root 'sample.txt'; [IO.File]::WriteAllText($file,'Zen Explorer smoke test')
 $listing = Invoke-Host @{op='list';path=$root;sort='name';hidden=$true}
 if ($listing.total -ne 2) { throw 'Listing test failed.' }
 $preview = Invoke-Host @{op='preview';path=$file}; if ($preview.data -ne 'Zen Explorer smoke test') { throw 'Preview test failed.' }
 Write-Host 'CHECK: Hashing and Office previews'
 # Hash streaming and Office preview fixture tests (all in temporary directory).
 $hash = Invoke-StreamHost @{op='hashFile';path=$file}
 if (!$hash.response.ok -or $hash.response.data.sha256 -ne (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()) { throw 'SHA-256 mismatch.' }
 Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
 function New-OfficeFixture([string]$filename,[hashtable]$parts) {
  $zip = [IO.Compression.ZipFile]::Open($filename,[IO.Compression.ZipArchiveMode]::Create)
  try { foreach($key in $parts.Keys) { $entry=$zip.CreateEntry($key); $writer=New-Object IO.StreamWriter($entry.Open());try{$writer.Write([string]$parts[$key])}finally{$writer.Dispose()} } } finally {$zip.Dispose()}
 }
 $docx=Join-Path $root 'fixture.docx';New-OfficeFixture $docx @{'word/document.xml'='<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body><w:p><w:r><w:t>First </w:t></w:r><w:r><w:t>Second</w:t></w:r></w:p></w:body></w:document>'}
 $pv=Invoke-Host @{op='preview';path=$docx};if($pv.data -notmatch 'First Second'){throw 'DOCX preview failed.'}
 $pptx=Join-Path $root 'fixture.pptx';New-OfficeFixture $pptx @{'ppt/slides/slide1.xml'='<p:sld xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"><a:p><a:r><a:t>Slide title</a:t></a:r></a:p></p:sld>'}
 $pv=Invoke-Host @{op='preview';path=$pptx};if($pv.data -notmatch 'Slide title'){throw 'PPTX preview failed.'}
 $xlsx=Join-Path $root 'fixture.xlsx';New-OfficeFixture $xlsx @{'xl/sharedStrings.xml'='<sst xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><si><t>Shared text</t></si></sst>'; 'xl/worksheets/sheet1.xml'='<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData><row r="1"><c r="A1" t="s"><v>0</v></c><c r="B1"><f>1+1</f><v>2</v></c></row></sheetData></worksheet>'}
 $pv=Invoke-Host @{op='preview';path=$xlsx};if($pv.data -notmatch 'Shared text' -or $pv.data -notmatch 'cached: 2'){throw 'XLSX preview failed.'}
 $bad=Join-Path $root 'unsafe.docx';New-OfficeFixture $bad @{'word/document.xml'='<!DOCTYPE x [<!ENTITY a SYSTEM "file:///C:/Windows/win.ini">]><w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:t>&a;</w:t></w:document>'}
 $blocked=$false;try{$null=Invoke-Host @{op='preview';path=$bad}}catch{$blocked=$true};if(!$blocked){throw 'DTD rejection failed.'}
 foreach($f in @($docx,$pptx,$xlsx,$bad)){Remove-Item -LiteralPath $f}
 Write-Host 'CHECK: Rename and undo'
 $rename = Invoke-Host @{op='rename';path=$file;name='renamed.txt'}
 if (!$rename.undo.identity) { throw 'Rename undo identity missing.' }
 $null = Invoke-Host @{op='undoMove';from=$rename.undo.from;to=$rename.undo.to;identity=$rename.undo.identity}
 if (!(Test-Path $file)) { throw 'Rename undo failed.' }
 $rename = Invoke-Host @{op='rename';path=$file;name='renamed.txt'}
 [IO.File]::WriteAllText($file,'collision')
 $blocked=$false;try {$null=Invoke-Host @{op='undoMove';from=$rename.undo.from;to=$rename.undo.to;identity=$rename.undo.identity}}catch{$blocked=$true}
 if (!$blocked -or [IO.File]::ReadAllText($file) -ne 'collision') {throw 'Undo collision protection failed.'}
 Remove-Item -LiteralPath $file
 $file = Join-Path $root 'renamed.txt'; $dest = Join-Path $root 'destination'
 Write-Host 'CHECK: Copy, move and destination conflicts'
 $copy = Invoke-Host @{op='copy';paths=@($file);path=$dest}; if (!$copy.results[0].ok -or !(Test-Path (Join-Path $dest 'renamed.txt'))) { throw 'Copy test failed.' }
 $collision = Invoke-Host @{op='copy';paths=@($file);path=$dest}; if ($collision.results[0].ok) { throw 'Collision protection test failed.' }
 $null = Invoke-Host @{op='newFolder';path=$root;name='move-target'}
 $target = Join-Path $root 'move-target'; $move = Invoke-Host @{op='move';paths=@($file);path=$target}; if (!$move.results[0].ok -or (Test-Path $file) -or !(Test-Path (Join-Path $target 'renamed.txt'))) { throw 'Move test failed.' }
 $copy2 = Invoke-Host @{op='copy';paths=@((Join-Path $target 'renamed.txt'));path=$dest;keepBoth=$true}; if (!$copy2.results[0].ok -or !(Test-Path (Join-Path $dest 'renamed (2).txt'))) { throw 'Keep both test failed.' }
 $null = Invoke-Host @{op='newFile';path=$root;name='empty.txt'}; if ((Get-Item (Join-Path $root 'empty.txt')).Length -ne 0) { throw 'New file test failed.' }
 $stamp = Invoke-Host @{op='stamp';path=$root}; if (!$stamp.stamp) { throw 'Folder stamp test failed.' }
 Write-Host 'CHECK: ZIP creation and extraction'
 $zip = Invoke-Host @{op='createZip';path=$root;paths=@($dest);name='test.zip'}
 if (!(Test-Path $zip.path)) { throw 'ZIP compression failed.' }
 $pv = Invoke-Host @{op='preview';path=$zip.path}; if ($pv.data -notmatch 'renamed.txt') { throw 'ZIP listing test failed.' }
 $ex = Invoke-Host @{op='extractZip';path=$root;archive=$zip.path;name='unpacked'}
 if ([IO.File]::ReadAllText((Join-Path $ex.path 'destination\renamed.txt')) -ne 'Zen Explorer smoke test') { throw 'ZIP extraction roundtrip failed.' }
 $blocked = $false; try { $null = Invoke-Host @{op='extractZip';path=$root;archive=$zip.path;name='unpacked'} } catch { $blocked = $true }; if (!$blocked) { throw 'ZIP overwrite protection failed.' }
 Add-Type -AssemblyName System.IO.Compression
 Add-Type -AssemblyName System.IO.Compression.FileSystem
 $badZip = Join-Path $root 'traversal.zip'; $z = [IO.Compression.ZipFile]::Open($badZip,[IO.Compression.ZipArchiveMode]::Create)
 try { $entry = $z.CreateEntry('../outside.txt'); $writer = New-Object IO.StreamWriter($entry.Open()); try {$writer.Write('bad')} finally {$writer.Dispose()} } finally {$z.Dispose()}
 $blocked = $false; try { $null = Invoke-Host @{op='extractZip';path=$root;archive=$badZip;name='blocked'} } catch { $blocked = $true }; if (!$blocked -or (Test-Path (Join-Path $root 'outside.txt')) -or (Test-Path (Join-Path $root 'blocked'))) { throw 'ZIP traversal protection failed.' }
 Write-Host 'CHECK: Streamed copies, ZIP extraction and cancellation'
 # Exercise streaming, compare actual contents, and verify target collision/cancellation behavior.
 $null=Invoke-Host @{op='newFolder';path=$root;name='stream-target'}
 $streamDest=Join-Path $root 'stream-target';$source=Join-Path $target 'renamed.txt'
 $streamed=Invoke-StreamHost @{op='copyStream';source=$source;path=$streamDest}
 if(!$streamed.response.ok -or !$streamed.progress -or (Get-FileHash $source).Hash -ne (Get-FileHash (Join-Path $streamDest 'renamed.txt')).Hash){throw 'Stream copy/hash test failed.'}
 $streamed=Invoke-StreamHost @{op='copyStream';source=$source;path=$streamDest};if($streamed.response.ok){throw 'Stream overwrite protection failed.'}
 $streamed=Invoke-StreamHost @{op='copyStream';source=$dest;path=$streamDest};if(!$streamed.response.ok -or !(Test-Path (Join-Path $streamDest 'destination\renamed.txt'))){throw 'Stream folder copy failed.'}
 $streamed=Invoke-StreamHost @{op='extractStream';archive=$zip.path;path=$root;name='stream-unpacked'};if(!$streamed.response.ok -or !$streamed.progress -or !(Test-Path (Join-Path $root 'stream-unpacked\destination\renamed.txt'))){throw 'Stream ZIP extraction failed.'}
 $big=Join-Path $root 'cancel.bin';$f=[IO.File]::Create($big);try{$f.SetLength(128MB)}finally{$f.Dispose()}
 $streamed=Invoke-StreamHost @{op='copyStream';source=$big;path=$streamDest} -Cancel
 $published=Join-Path $streamDest 'cancel.bin'
 if($streamed.response.cancelled){if(Test-Path $published){throw 'Cancelled copy published partial file.'}}
 elseif($streamed.response.ok){if((Get-Item $published).Length -ne (Get-Item $big).Length){throw 'Completed copy size mismatch.'};Write-Host 'Cancellation arrived after publication (valid race).'}
 else{throw $streamed.response.error}
 if(Get-ChildItem -LiteralPath $streamDest -Force | Where-Object {$_.Name -like '.zen-copy-*'}){throw 'Unexpected staging data.'}
 Write-Host 'CHECK: Streamed compression and nested search'
 # v0.8: streamed ZIP, collision protection, nested search and paging.
 $zipStream=Invoke-StreamHost @{op='compressStream';paths=@($dest);path=$root;name='stream-created.zip'}
 if(!$zipStream.response.ok -or !$zipStream.progress){throw 'Streamed compression failed.'}
 $zresult=Invoke-Host @{op='extractZip';archive=$zipStream.response.data.path;path=$root;name='stream-created-unpacked'}
 if((Get-FileHash (Join-Path $zresult.path 'destination\renamed.txt')).Hash -ne (Get-FileHash (Join-Path $dest 'renamed.txt')).Hash){throw 'Streamed ZIP roundtrip mismatch.'}
 $collision=Invoke-StreamHost @{op='compressStream';paths=@($dest);path=$root;name='stream-created.zip'};if($collision.response.ok){throw 'Stream ZIP overwrite protection failed.'}
 $cancelZip=Invoke-StreamHost @{op='compressStream';paths=@($big);path=$root;name='cancel-created.zip'} -Cancel
 if($cancelZip.response.cancelled){if(Test-Path (Join-Path $root 'cancel-created.zip')){throw 'Cancelled compression published a ZIP.'}}elseif(!$cancelZip.response.ok){throw $cancelZip.response.error}
 if(Get-ChildItem -LiteralPath $root -Force | Where-Object {$_.Name -like '.zen-zip-*.tmp'}){throw 'Unexpected compression staging file.'}
 $found=Invoke-Host @{op='folderSearch';path=$root;query='renamed';kind='file';hidden=$false}
 if($found.total -lt 1 -or @($found.items|Where-Object {$_.kind -ne 'file'}).Count){throw 'Nested file search failed.'}
 Write-Host 'CHECK: Expanded search and directory pagination'
 # v0.11: search snapshot exceeds one UI page but remains bounded. Temporary fixtures only.
 $searchRoot=Join-Path $root 'search-v011';New-Item -ItemType Directory -Path $searchRoot|Out-Null
 1..125 | ForEach-Object { [IO.File]::WriteAllText((Join-Path $searchRoot ('zen-snapshot-{0:D3}.txt' -f $_)),'test') }
 $snapshot=Invoke-Host @{op='folderSearch';path=$searchRoot;query='zen-snapshot-';kind='file';hidden=$false}
 if($snapshot.total -ne 125 -or $snapshot.partial -or @($snapshot.items).Count -ne 125){throw 'Expanded search snapshot failed.'}
 $only=Invoke-Host @{op='list';path=$root;kind='folder';offset=1000000};if($only.offset -gt $only.total -or @($only.items|Where-Object {$_.kind -ne 'folder'}).Count){throw 'Folder filter or page clamp failed.'}
 $undo=$move.results[0].undo;if(!$undo.identity){throw 'Move undo identity missing.'}
 $null=Invoke-Host @{op='undoMove';from=$undo.from;to=$undo.to;identity=$undo.identity};if(!(Test-Path $file)){throw 'Move undo failed.'}
 Write-Host 'CHECK: Native icons, watcher, Recycle Bin and folder statistics'
 Write-Host 'CHECK: fileIcons'
 $icons=Invoke-Host @{op='fileIcons';types=@('.txt','folder')};if(!$icons.icons.PSObject.Properties['.txt'].Value -or !$icons.icons.folder){throw 'Shell type icon lookup failed.'}
 Write-Host 'CHECK: watchFolder'
 $watch=Invoke-Host @{op='watchFolder';path=$root;timeout=250};if($watch.changed -ne $false -or !$watch.stamp){throw 'Idle folder watcher failed.'}
 Write-Host 'CHECK: list timing'
 $listing=Invoke-Host @{op='list';path=$root};if($null -eq $listing.elapsedMs){throw 'Missing native listing timing.'}
 Write-Host 'CHECK: recycleSummary'
 $summary=Invoke-Host @{op='recycleSummary'} # read-only; does not delete or restore anything
 if($null -eq $summary.count -or $null -eq $summary.bytes -or $summary.count -lt 0 -or $summary.bytes -lt 0){throw 'Recycle Bin summary returned invalid totals.'}
 Write-Host 'CHECK: recycleList'
 $bin=Invoke-Host @{op='recycleList';filter='';offset=0};if($null -eq $bin.total -or @($bin.items).Count -gt 100){throw 'Recycle Bin listing protocol failed.'}
 $statsRoot=Join-Path $root 'stats-test';New-Item -ItemType Directory -Path (Join-Path $statsRoot 'sub') -Force | Out-Null
 [IO.File]::WriteAllBytes((Join-Path $statsRoot 'a.bin'),[byte[]](1,2,3));[IO.File]::WriteAllBytes((Join-Path $statsRoot 'sub\b.bin'),[byte[]](4,5))
 Write-Host 'CHECK: folderStats'
 $stats=Invoke-Host @{op='folderStats';path=$statsRoot};if($stats.bytes -ne 5 -or $stats.files -ne 2 -or $stats.folders -ne 1 -or $stats.partial){throw 'Folder statistics failed.'}
 Write-Host 'CHECK: Duplicate detection, file attributes, GZIP and TAR'
 # v0.9: tests never invoke an actual recycle restore, which needs manual Windows validation.
 $test9=Join-Path $root 'v09';New-Item -ItemType Directory -Path $test9|Out-Null
 $a=Join-Path $test9 'a.txt';$b=Join-Path $test9 'b.txt';$c=Join-Path $test9 'c.txt'
 [IO.File]::WriteAllText($a,'same content');[IO.File]::Copy($a,$b);[IO.File]::WriteAllText($c,'diff content')
 $dupes=Invoke-StreamHost @{op='duplicateScan';path=$test9;hidden=$false}
 if(!$dupes.response.ok -or $dupes.response.data.matchedFiles -ne 2 -or @($dupes.response.data.groups).Count -ne 1){throw 'Duplicate scan failed.'}
 $flags=Invoke-Host @{op='fileFlags';path=$a}
 $null=Invoke-Host @{op='setFileFlags';path=$a;identity=$flags.identity;hidden=$true;readOnly=$true;wasHidden=$flags.hidden;wasReadOnly=$flags.readOnly}
 $after=Invoke-Host @{op='fileFlags';path=$a};if(!$after.hidden -or !$after.readOnly){throw 'File flags failed.'}
 $null=Invoke-Host @{op='setFileFlags';path=$a;identity=$after.identity;hidden=$false;readOnly=$false;wasHidden=$after.hidden;wasReadOnly=$after.readOnly}
 $blocked=$false;try{$null=Invoke-Host @{op='setFileFlags';path=$a;identity='invalid';hidden=$true;readOnly=$true;wasHidden=$false;wasReadOnly=$false}}catch{$blocked=$true};if(!$blocked){throw 'Stale file identity was accepted.'}
 $gz=Join-Path $test9 'sample.gz';$inputBytes=[Text.Encoding]::UTF8.GetBytes('gzip test bytes');$out=[IO.File]::Create($gz)
 try{$zip=New-Object IO.Compression.GZipStream($out,[IO.Compression.CompressionMode]::Compress);try{$zip.Write($inputBytes,0,$inputBytes.Length)}finally{$zip.Dispose()}}finally{$out.Dispose()}
 $g=Invoke-StreamHost @{op='extractGzip';archive=$gz;path=$test9;name='gzip-output.txt'};if(!$g.response.ok -or [IO.File]::ReadAllText($g.response.data.path) -ne 'gzip test bytes'){throw 'GZIP roundtrip failed.'}
 $collision=Invoke-StreamHost @{op='extractGzip';archive=$gz;path=$test9;name='gzip-output.txt'};if($collision.response.ok){throw 'GZIP overwrite guard failed.'}
 $bad=Join-Path $test9 'bad.gz';$raw=[IO.File]::ReadAllBytes($gz);$raw[$raw.Length-8]=$raw[$raw.Length-8] -bxor 1;[IO.File]::WriteAllBytes($bad,$raw)
 $corrupt=Invoke-StreamHost @{op='extractGzip';archive=$bad;path=$test9;name='bad-output'};if($corrupt.response.ok -or (Test-Path (Join-Path $test9 'bad-output'))){throw 'Corrupt GZIP published output.'}
 # Minimal USTAR header + 512-byte padded data + two 512-byte terminators.
 function Write-TestTar([string]$path,[string]$entry,[string]$type='0') {
  $header=New-Object byte[] 512;$ascii=[Text.Encoding]::ASCII
  function Set-TarField([int]$offset,[string]$value){$v=$ascii.GetBytes($value);[Array]::Copy($v,0,$header,$offset,$v.Length)}
  Set-TarField 0 $entry;Set-TarField 100 '0000644';Set-TarField 108 '0000000';Set-TarField 116 '0000000';Set-TarField 124 '00000000003';Set-TarField 136 '00000000000';Set-TarField 148 '        ';Set-TarField 156 $type;Set-TarField 257 'ustar';Set-TarField 263 '00'
  $sum=0;foreach($v in $header){$sum+=$v};Set-TarField 148 ([Convert]::ToString($sum,8).PadLeft(6,'0')+[char]0+' ')
  $body=New-Object byte[] 512;$body[0]=97;$body[1]=98;$body[2]=99;$end=New-Object byte[] 1024
  $f=[IO.File]::Create($path);try{$f.Write($header,0,$header.Length);$f.Write($body,0,$body.Length);$f.Write($end,0,$end.Length)}finally{$f.Dispose()}
 }
 $tar=Join-Path $test9 'sample.tar';Write-TestTar $tar 'nested/sample.txt'
 $t=Invoke-StreamHost @{op='extractTar';archive=$tar;path=$test9;name='tar-output'};if(!$t.response.ok -or [IO.File]::ReadAllText((Join-Path $t.response.data.path 'nested\sample.txt')) -ne 'abc'){throw 'USTAR extraction failed.'}
 $unsafe=Join-Path $test9 'unsafe.tar';Write-TestTar $unsafe '../escape.txt';$badTar=Invoke-StreamHost @{op='extractTar';archive=$unsafe;path=$test9;name='unsafe-output'};if($badTar.response.ok -or (Test-Path (Join-Path $test9 'unsafe-output')) -or (Test-Path (Join-Path $test9 'escape.txt'))){throw 'TAR traversal protection failed.'}
 $linkTar=Join-Path $test9 'link.tar';Write-TestTar $linkTar 'link' '2';$badLink=Invoke-StreamHost @{op='extractTar';archive=$linkTar;path=$test9;name='link-output'};if($badLink.response.ok -or (Test-Path (Join-Path $test9 'link-output'))){throw 'TAR link rejection failed.'}
 if(Get-ChildItem -LiteralPath $test9 -Force | Where-Object {$_.Name -like '.zen-tar-*' -or $_.Name -like '.zen-gzip-*'}){throw 'Unexpected archive staging residue.'}
 Write-Host 'CHECK: Directory snapshots and reserved filenames'
 # v0.12: bounded folder snapshots and reserved device-name validation.
 $snap=Join-Path $root 'snapshot12';[IO.Directory]::CreateDirectory($snap)|Out-Null
 1..125|ForEach-Object{[IO.File]::WriteAllText((Join-Path $snap ('snapshot-{0:D3}.txt' -f $_)), 'x')}
 $page=Invoke-Host @{op='list';path=$snap;offset=100};if($page.items.Count -ne 25 -or $page.snapshot){throw 'Ordinary paged listing failed.'}
 $snapshot=Invoke-Host @{op='list';path=$snap;snapshot=$true};if(!$snapshot.snapshot -or $snapshot.total -ne 125 -or $snapshot.items.Count -ne 125){throw 'Bounded directory snapshot failed.'}
 $blocked=$false;try{$null=Invoke-Host @{op='newFile';path=$snap;name=('COM'+[char]0x00B9+'.txt')}}catch{$blocked=$true};if(!$blocked){throw 'Reserved device filename was accepted.'}
 Write-Host 'PASS: bounded directory snapshot and device name validation.' -ForegroundColor Green
 Write-Host 'CHECK: Optional 7-Zip archive validation'
 # Optional real 7-Zip roundtrip and nonpublication on failure. No 7-Zip installation is performed.
 $seven=@($env:ProgramFiles,${env:ProgramFiles(x86)})|Where-Object{$_}|ForEach-Object{Join-Path $_ '7-Zip\7z.exe'}|Where-Object{Test-Path -LiteralPath $_}|Select-Object -First 1
 if($seven){
  $work=Join-Path $root 'seven12';$source=Join-Path $work 'source';[IO.Directory]::CreateDirectory((Join-Path $source 'nested'))|Out-Null
  [IO.File]::WriteAllText((Join-Path $source 'nested\hello.txt'),'7z staged extraction test');[IO.File]::WriteAllBytes((Join-Path $source 'empty.txt'),([byte[]]@()))
  $archive=Join-Path $work 'sample.7z';Push-Location $source;try{& $seven a -t7z -ms=off $archive '.\*' | Out-Null;if($LASTEXITCODE -ne 0){throw '7-Zip fixture creation failed.'}}finally{Pop-Location}
  $tested=Invoke-StreamHost @{op='testSeven';path=$archive};if(!$tested.response.ok -or !$tested.response.data.verified){throw '7-Zip integrity test failed.'}
  $extracted=Invoke-StreamHost @{op='extractSeven';archive=$archive;path=$work;name='extracted'};if(!$extracted.response.ok){throw ('7z extraction failed: '+$extracted.response.error)}
  if([IO.File]::ReadAllText((Join-Path $work 'extracted\nested\hello.txt')) -ne '7z staged extraction test' -or (Get-Item (Join-Path $work 'extracted\empty.txt')).Length -ne 0){throw '7z roundtrip contents differ.'}
  $collision=Invoke-StreamHost @{op='extractSeven';archive=$archive;path=$work;name='extracted'};if($collision.response.ok){throw '7z overwrite protection failed.'}
  $broken=Join-Path $work 'broken.7z';[IO.File]::WriteAllText($broken,'not an archive');$bad=Invoke-StreamHost @{op='extractSeven';archive=$broken;path=$work;name='broken-output'};if($bad.response.ok -or (Test-Path (Join-Path $work 'broken-output'))){throw 'Broken 7z published output.'}
  $stopped=Invoke-StreamHost @{op='extractSeven';archive=$archive;path=$work;name='cancelled-output'} -Cancel;if(!$stopped.response.ok -and (Test-Path (Join-Path $work 'cancelled-output'))){throw 'Failed/cancelled 7z published output.'}
  if(Get-ChildItem -LiteralPath $work -Force|Where-Object {$_.Name -like '.zen-seven-*'}){throw 'Unexpected 7z staging residue.'}
  Write-Host 'PASS: optional 7z verification, roundtrip, collision and corrupt archive protection; cancellation outcome checked.' -ForegroundColor Green
 }else{Write-Host 'SKIP: optional 7-Zip native tests (7-Zip not installed).'}
 Write-Host 'CHECK: Verified copy and progress-aware move'
 # v0.13: verified staged copy and native progress-aware move in isolated fixtures.
 $v13=Join-Path $root 'v13';$vd=Join-Path $v13 'destination';New-Item -ItemType Directory -Path $vd -Force | Out-Null
 $vf=Join-Path $v13 'verify.txt';[IO.File]::WriteAllText($vf,'Verified staged copy fixture')
 $copy=Invoke-StreamHost @{op='copyStream';source=$vf;path=$vd;verify=$true};$vc=Join-Path $vd 'verify.txt'
 if(!$copy.response.ok -or !(Test-Path -LiteralPath $vc) -or (Get-FileHash -LiteralPath $vf).Hash -ne (Get-FileHash -LiteralPath $vc).Hash){throw 'Verified copy failed.'}
 $collision=Invoke-StreamHost @{op='copyStream';source=$vf;path=$vd;verify=$true};if($collision.response.ok){throw 'Verified copy overwrite guard failed.'}
 $mf=Join-Path $v13 'move.txt';[IO.File]::WriteAllText($mf,'Move fixture');$mt=Join-Path $vd 'move.txt'
 $move=Invoke-StreamHost @{op='moveStream';source=$mf;path=$vd};if(!$move.response.ok -or !$move.response.data.ok -or (Test-Path -LiteralPath $mf) -or [IO.File]::ReadAllText($mt) -ne 'Move fixture'){throw 'Stream move failed.'}
 [IO.File]::WriteAllText($mf,'Keep original');$blocked=Invoke-StreamHost @{op='moveStream';source=$mf;path=$vd};if($blocked.response.ok -or [IO.File]::ReadAllText($mt) -ne 'Move fixture' -or [IO.File]::ReadAllText($mf) -ne 'Keep original'){throw 'Stream move collision protection failed.'}

 Write-Host 'CHECK: Folder comparison, creation history, shortcuts and compressed TAR'
 # v0.14: native feature-completion tests; isolated fixtures, no permanent deletion.
 $v14=Join-Path $root 'v14';$fa=Join-Path $v14 'a';$fb=Join-Path $v14 'b';[IO.Directory]::CreateDirectory($fa)|Out-Null;[IO.Directory]::CreateDirectory($fb)|Out-Null
 [IO.File]::WriteAllText((Join-Path $fa 'same.txt'),'abc');[IO.File]::WriteAllText((Join-Path $fb 'same.txt'),'abc');[IO.File]::WriteAllText((Join-Path $fa 'different.txt'),'aaa');[IO.File]::WriteAllText((Join-Path $fb 'different.txt'),'bbb');[IO.File]::WriteAllText((Join-Path $fa 'left.txt'),'left')
 $cmp=Invoke-StreamHost @{op='compareFolders';a=$fa;b=$fb};if(!$cmp.response.ok -or $cmp.response.data.matching -ne 1 -or $cmp.response.data.different -ne 1 -or $cmp.response.data.onlyA -ne 1 -or $cmp.response.data.onlyB -ne 0){throw 'Folder comparison failed.'}
 $creation=Invoke-Host @{op='newFile';path=$v14;name='created.txt'};if(!$creation.undo.identity -or !$creation.undo.remove){throw 'Missing creation receipt.'}
 [IO.File]::WriteAllText($creation.path,'changed');$blocked=$false;try{$null=Invoke-Host @{op='reverseCreation';path=$creation.path;identity=$creation.undo.identity;stamp=$creation.undo.stamp;attributes=$creation.undo.attributes;folder=$false;remove=$true}}catch{$blocked=$true};if(!$blocked -or [IO.File]::ReadAllText($creation.path) -ne 'changed'){throw 'Modified creation undo was not blocked.'}
 $blocked=$false;try{$null=Invoke-Host @{op='reverseCreation';path=$creation.path;folder=$false;remove=$false}}catch{$blocked=$true};if(!$blocked){throw 'Creation redo overwrite guard failed.'}
 $link=Invoke-Host @{op='createShortcut';source=$fa;path=$v14;name='fixture shortcut.lnk'};if(!(Test-Path -LiteralPath $link.path)){throw 'Shortcut missing.'};$ws=New-Object -ComObject WScript.Shell;$lnk=$ws.CreateShortcut($link.path);if($lnk.TargetPath -ne $fa){throw 'Wrong shortcut target.'}
 $tgz=Join-Path $v14 'fixture.tar.gz';$tarBytes=[IO.File]::ReadAllBytes($tar);$out=[IO.File]::Create($tgz);try{$gzWriter=New-Object IO.Compression.GZipStream($out,[IO.Compression.CompressionMode]::Compress);try{$gzWriter.Write($tarBytes,0,$tarBytes.Length)}finally{$gzWriter.Dispose()}}finally{$out.Dispose()}
 $combined=Invoke-StreamHost @{op='extractTarGzip';archive=$tgz;path=$v14;name='combined'};if(!$combined.response.ok -or [IO.File]::ReadAllText((Join-Path $v14 'combined\nested\sample.txt')) -ne 'abc'){throw 'Combined TAR.GZ roundtrip failed.'}
 $collision=Invoke-StreamHost @{op='extractTarGzip';archive=$tgz;path=$v14;name='combined'};if($collision.response.ok){throw 'Combined archive overwrite guard failed.'}
 if($seven){foreach($ext in @('xz','bz2')){$src=Join-Path $v14 'compression.txt';[IO.File]::WriteAllText($src,'single stream fixture');$archive=Join-Path $v14 ('compression.'+$ext);$type=if($ext -eq 'xz'){'xz'}else{'bzip2'};& $seven a ("-t"+$type) $archive $src|Out-Null;if($LASTEXITCODE -ne 0){throw 'Single-stream fixture creation failed.'};$decoded=Invoke-StreamHost @{op='extractSingleSeven';archive=$archive;path=$v14;name=('decoded.'+$ext)};if(!$decoded.response.ok -or [IO.File]::ReadAllText($decoded.response.data.path) -ne 'single stream fixture'){throw ('Single-stream roundtrip failed: '+$ext)}}}
 Write-Host 'PASS: folder comparison, creation receipt and mutation guards, shortcut, TAR.GZ and optional XZ/BZIP2 roundtrips.' -ForegroundColor Green
 Write-Host 'PASS: verified staged copy, no overwrite, native progress-aware same-volume move and collision protection.' -ForegroundColor Green
 Write-Host 'PASS: duplicate scan, file flags and stale identity guard, GZIP CRC and collision guard, USTAR extraction, traversal and link rejection.' -ForegroundColor Green
 Write-Host 'PASS: read-only Recycle Bin listing and recursive folder statistics.' -ForegroundColor Green
 Write-Host 'PASS: type icons, idle watcher, listing timing, streaming copy and ZIP, content hash, collision protection, cancellation outcome, rename and move undo, Recycle Bin summary.' -ForegroundColor Green
 Write-Host 'PASS: native protocol, home, list, preview, mkdir, rename, copy, collision protection, move, keep both, new file, stamp, ZIP roundtrip, ZIP collisions and traversal protection.' -ForegroundColor Green
} catch {
 Write-Host ('FAIL: '+$_.Exception.Message)
 Write-Host ('Test location: '+$_.InvocationInfo.PositionMessage)
 throw
} finally { Remove-Item -LiteralPath $root -Recurse -Force }
