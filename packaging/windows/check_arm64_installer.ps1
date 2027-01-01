# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2023- Mapiah Ltda
#
# Checks an installer for 64-bit ARM of build\windows-installer: installs it,
# checks that it gets the Visual C++ runtime from Microsoft only when it is
# missing, and that its programs and libraries are for ARM, starts Mapiah and
# uninstalls it. It installs and removes programs, and changes the registry: run
# it only in a disposable Windows on ARM, as the windows.yml workflow does.
param(
  [Parameter(Mandatory)] [string] $Title,
  [Parameter(Mandatory)] [string] $Prefix
)

$ErrorActionPreference = 'Stop'

$arm64Machine = 0xAA64
$secondsRunning = 15
$silent = @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART')
$folder = Join-Path $env:ProgramFiles $Title
$log = Join-Path $env:RUNNER_TEMP 'mapiah-setup.log'
$runtimeKey = 'HKLM:\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\arm64'
$uninstallKey = "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\${Title}_is1"

function Assert([bool] $condition, [string] $message) {
  if (-not $condition) {
    throw "FAILED: $message"
  }

  Write-Host "ok: $message"
}

function Invoke-Program([string] $path, [string[]] $arguments = @()) {
  $process = Start-Process $path -ArgumentList ($silent + $arguments) -Wait -PassThru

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

$installer = $installers[0].FullName

# As on a computer without the runtime.
if (Test-Path $runtimeKey) {
  Set-ItemProperty $runtimeKey -Name 'Installed' -Value 0
}

Invoke-Program $installer "/LOG=`"$log`""
$runtimeLines = @(Select-String -Path $log -Pattern 'Visual C\+\+ runtime' | ForEach-Object { $_.Line })
$runtimeLines | Write-Host
Assert ([bool] ($runtimeLines -match 'ended with the code (0|1638|3010)$')) 'the missing runtime is downloaded and installed'

# Microsoft's installer may leave the value as it is when it finds its files.
Set-ItemProperty $runtimeKey -Name 'Installed' -Value 1

Invoke-Program $installer "/LOG=`"$log`""
Assert ([bool] (Select-String -Path $log -Pattern 'runtime is already installed' -Quiet)) 'the runtime is not downloaded again'

Assert (Test-Path "$folder\mapiah.exe") "$Title is installed in $folder"
Assert (Test-Path $uninstallKey) "$Title is a 64-bit installation"

foreach ($name in 'flutter_windows.dll', 'data\app.so') {
  Assert (Test-Path "$folder\$name") "$name is installed"
}

# The GPL doesn't allow Mapiah to bring them: see mapiah.iss.
$runtimeFiles = @(Get-ChildItem $folder -Recurse -Include 'msvcp*.dll', 'vcruntime*.dll', 'concrt*.dll')
Assert ($runtimeFiles.Count -eq 0) 'the DLLs of the Visual C++ runtime are not in the installer'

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
