& "$PSScriptRoot\start_auth.ps1"
if ($?) { Set-Location $PSScriptRoot; flutter run --dart-define=LOCAL_AUTH=true }
