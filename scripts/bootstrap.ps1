$ErrorActionPreference='Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
New-Item -ItemType Directory -Force .deps | Out-Null
$archive=Join-Path $PWD '.deps/gua-godot-addon-v1.5.4.zip'
if (!(Test-Path $archive)) {
  Invoke-WebRequest 'https://github.com/gua-project/gua/releases/download/gua-v1.5.4/gua-godot-addon-v1.5.4.zip' -OutFile $archive
}
if ((Get-FileHash $archive).Hash -ne 'BB5091FE455E6C8C877DBA5876451699881B0D310AE518ACBD468C6DCEA5ED56') { throw 'Gua hash mismatch' }
Expand-Archive $archive .deps/gua -Force
Copy-Item .deps/gua/addons . -Recurse -Force

& "$PSScriptRoot/verify-gua.ps1"
