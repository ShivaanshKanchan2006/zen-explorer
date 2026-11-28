# Shared helpers for DISPOSABLE test fixtures and read-only benchmarks only.
# Never use this watchdog to kill real file transfers or unrelated helper processes.
# Process.StandardInput uses Console.InputEncoding in .NET Framework. A UTF-8 BOM
# before the binary length prefix corrupts native messaging on some CI shells.
[Console]::InputEncoding = New-Object System.Text.UTF8Encoding($false)
function Read-TestBytes([IO.Stream]$Stream, [int]$Count, [Diagnostics.Stopwatch]$Clock, [int]$TimeoutMs) {
 $buffer = New-Object byte[] $Count
 $offset=0
 while ($offset -lt $Count) {
  $remaining = $TimeoutMs - [int]$Clock.ElapsedMilliseconds
  if ($remaining -le 0) { throw 'Native test response timed out.' }
  $task=$Stream.ReadAsync($buffer,$offset,$Count-$offset)
  if (!$task.Wait($remaining)) { throw 'Native test response timed out.' }
  $got=$task.Result
  if ($got -le 0) { throw 'Native test response ended prematurely.' }
  $offset+=$got
 }
 return ,$buffer
}
function Read-TestFrame([Diagnostics.Process]$Process, [ValidateRange(1,600)][int]$TimeoutSeconds=90) {
 $clock=[Diagnostics.Stopwatch]::StartNew(); $ms=$TimeoutSeconds*1000
 $stream=$Process.StandardOutput.BaseStream
 $header=Read-TestBytes $stream 4 $clock $ms
 $length=[BitConverter]::ToInt32($header,0)
 if ($length -lt 1 -or $length -gt 1000000) { throw 'Invalid native test response length.' }
 $payload=Read-TestBytes $stream $length $clock $ms
 $text=(New-Object Text.UTF8Encoding($false,$true)).GetString($payload)
 $result=$text | ConvertFrom-Json
 if ($null -eq $result) { throw 'Empty native test response.' }
 return $result
}
function Close-TestHost([Diagnostics.Process]$Process) {
 if ($null -eq $Process) { return }
 try {
  try { $Process.StandardInput.Close() } catch {}
  if (!$Process.WaitForExit(5000)) {
   Write-Warning 'Test helper did not exit promptly; stopping only the process started by this disposable test.'
   $Process.Kill()
   if (!$Process.WaitForExit(5000)) { throw 'Test helper still running; inspect the disposable fixture manually.' }
  }
 } finally { $Process.Dispose() }
}
