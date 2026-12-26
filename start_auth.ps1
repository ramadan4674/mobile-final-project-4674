$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
& $adb reverse tcp:9099 tcp:9099
if ($LASTEXITCODE) { throw 'Start one Android emulator first.' }
function Test-AuthPort {
  $client = [Net.Sockets.TcpClient]::new()
  try { $client.Connect('127.0.0.1',9099); return $true } catch { return $false } finally { $client.Dispose() }
}
if (!(Test-AuthPort)) {
  Start-Process -FilePath 'firebase.cmd' -WorkingDirectory $PSScriptRoot -WindowStyle Hidden -ArgumentList 'emulators:start --only auth --project demo-tech-store --config firebase.local.json'
  for ($i=0; $i -lt 30; $i++) {
    Start-Sleep -Seconds 1
    if (Test-AuthPort) { break }
  }
}
if (!(Test-AuthPort)) { throw 'Firebase Auth emulator failed to start.' }
Invoke-RestMethod 'http://127.0.0.1:9099/emulator/v1/projects/demo-tech-store/config' | Out-Null
