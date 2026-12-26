$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
if (-not (Get-Command firebase.cmd -ErrorAction SilentlyContinue)) {
  npm.cmd install -g firebase-tools
  if ($LASTEXITCODE) { throw 'Firebase CLI installation failed' }
}
firebase.cmd login
if ($LASTEXITCODE) { throw 'Sign in to Firebase first' }
dart pub global activate flutterfire_cli
if ($LASTEXITCODE) { throw 'FlutterFire installation failed' }
dart pub global run flutterfire_cli:flutterfire configure --platforms=android,web --android-package-name=com.ramadan4674.techstore
if ($LASTEXITCODE) { throw 'Firebase configuration incomplete' }
Write-Host 'Enable Email/Password and Google in Firebase Authentication. Register Android SHA-1 for Google and run configure again.'

