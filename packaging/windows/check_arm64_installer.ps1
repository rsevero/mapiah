# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2023- Mapiah Ltda
#
# Checks an installer for 64-bit ARM of build\windows-installer: installs it,
# checks that its programs and libraries are for ARM and that the Visual C++
# runtime is with them, starts Mapiah and uninstalls it. It installs and removes
# programs: run it only in a disposable Windows on ARM, as the windows.yml
# workflow does.
param(
  [Parameter(Mandatory)] [string] $Title,
  [Parameter(Mandatory)] [string] $Prefix
)

$ErrorActionPreference = 'Stop'

$arm64Machine = 0xAA64
$secondsRunning = 15
$silent = @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART')
$folder = Join-Path $env:ProgramFiles $Title
$uninstallKey = "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\${Title}_is1"

function Assert([bool] $condition, [string] $message) {
  if (-not $condition) {
    throw "FAILED: $message"
  }

  Write-Host "ok: $message"
}

function Invoke-Program([string] $path) {
  $process = Start-Process $path -ArgumentList $silent -Wait -PassThru

  Assert ($process.ExitCode -eq 0) "$(Split-Path $path -Leaf) ended well"
}

# The architecture in the header of an .exe or .dll file.
function Get-Machine([string] $path) {
  $bytes = [IO.File]::ReadAllBytes($path)
  $header = [BitConverter]::ToInt32($bytes, 0x3C)

  return [BitConverter]::ToUInt16($bytes, $header + 4)
}

$installers = @(Get-ChildItem "build\windows-installer\$Prefix-v*-windows-arm64.exe")
Assert ($installers.Count -eq 1) "there is one installer of $Title"

Invoke-Program $installers[0].FullName
Assert (Test-Path "$folder\mapiah.exe") "$Title is installed in $folder"
Assert (Test-Path $uninstallKey) "$Title is a 64-bit installation"

foreach ($name in 'flutter_windows.dll', 'msvcp140.dll', 'vcruntime140.dll', 'data\app.so') {
  Assert (Test-Path "$folder\$name") "$name is installed"
}

# Not the uninstaller, unins000.exe, which is Inno Setup's.
$binaries = Get-ChildItem $folder -Recurse -Include '*.exe', '*.dll' -Exclude 'unins*'

foreach ($binary in $binaries) {
  Assert ((Get-Machine $binary.FullName) -eq $arm64Machine) "$($binary.Name) is for ARM"
}

$mapiah = Start-Process "$folder\mapiah.exe" -PassThru
Start-Sleep -Seconds $secondsRunning
$mapiah.Refresh()
Assert (-not $mapiah.HasExited) "$Title is running after $secondsRunning seconds"
Assert ($mapiah.MainWindowHandle -ne 0) "$Title has a window"
Stop-Process -Id $mapiah.Id -Force
$mapiah.WaitForExit()

$uninstaller = (Get-Item $uninstallKey).GetValue('UninstallString').Trim('"')
Invoke-Program $uninstaller
Assert (-not (Test-Path "$folder\mapiah.exe")) "$Title is removed"
