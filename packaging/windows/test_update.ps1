# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2023- Mapiah Ltda
#
# Tests that the installers in build\windows-installer replace the Mapiah and
# the Mapiah Multiwindow of 1.7.0, whose installers were 32-bit ones, instead
# of leaving two copies. It installs and removes programs: run it only in a
# disposable Windows, as the windows.yml workflow does.
$ErrorActionPreference = 'Stop'

$oldVersion = 'v1.7.0'
$downloads = Join-Path $env:RUNNER_TEMP 'mapiah-old-installers'
$uninstallKey32 = 'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall'
$uninstallKey64 = 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall'

function Assert([bool] $condition, [string] $message) {
  if (-not $condition) {
    throw "FAILED: $message"
  }

  Write-Host "ok: $message"
}

function Invoke-Program([string] $path, [string[]] $arguments) {
  $process = Start-Process $path -ArgumentList $arguments -Wait -PassThru

  Assert ($process.ExitCode -eq 0) "$(Split-Path $path -Leaf) ended well"
}

function Test-Update([string] $title, [string] $prefix, [string] $oldFolder, [string] $newFolder, [bool] $isRunning) {
  Write-Host "== $title, from $oldFolder to $newFolder"

  $log = Join-Path $env:RUNNER_TEMP 'mapiah-setup.log'
  $silent = @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART')
  $newInstaller = (Get-ChildItem "build\windows-installer\$prefix-v*-windows-x64.exe").FullName

  Invoke-Program "$downloads\$prefix-$oldVersion-windows-x64.exe" ($silent + "/DIR=`"$oldFolder`"")
  Assert (Test-Path "$oldFolder\mapiah.exe") 'the old version is installed'
  Assert (Test-Path "$uninstallKey32\${title}_is1") 'the old version is a 32-bit installation'

  if ($isRunning) {
    Start-Process "$oldFolder\mapiah.exe"
    Start-Sleep -Seconds 5
    Assert ($null -ne (Get-Process mapiah -ErrorAction SilentlyContinue)) 'the old version is running'
  }

  try {
    Invoke-Program $newInstaller ($silent + "/LOG=`"$log`"")
    Assert (Test-Path "$newFolder\mapiah.exe") 'the new version is installed'
    Assert (Test-Path "$uninstallKey64\${title}_is1") 'the new version is a 64-bit installation'
    Assert (-not (Test-Path "$uninstallKey32\${title}_is1")) 'the old version is no longer listed'

    if ($oldFolder -ne $newFolder) {
      Assert (-not (Test-Path $oldFolder)) 'the old folder is gone'
    }

    if ($title -eq 'Mapiah') {
      $command = (Get-Item 'HKLM:\Software\Classes\Mapiah.th2\shell\open\command').GetValue('')
      Assert ($command -eq "`"$newFolder\mapiah.exe`" `"%1`"") '.th2 files open in the new version'
    }

    # A second update, now between 64-bit installers, stays in its folder.
    Invoke-Program $newInstaller $silent
    Assert (Test-Path "$newFolder\mapiah.exe") 'the new version is still in its folder'

    $uninstaller = (Get-Item "$uninstallKey64\${title}_is1").GetValue('UninstallString').Trim('"')
    Invoke-Program $uninstaller $silent
    Assert (-not (Test-Path "$newFolder\mapiah.exe")) 'the new version is removed'
  } catch {
    if (Test-Path $log) {
      Get-Content $log | Where-Object { $_ -notmatch 'Dest filename|Installing the file|Time stamp|Successfully installed|-- File entry' } | Select-Object -Last 120
    }

    throw
  }
}

New-Item -ItemType Directory -Force $downloads | Out-Null
gh release download $oldVersion --dir $downloads --pattern 'Mapiah-*-windows-x64.exe'
Assert ($LASTEXITCODE -eq 0) 'the old installers are downloaded'

$x86 = ${env:ProgramFiles(x86)}

Test-Update 'Mapiah' 'Mapiah' "$x86\Mapiah" "$env:ProgramFiles\Mapiah" $true
Test-Update 'Mapiah' 'Mapiah' 'C:\Caving\Mapiah' 'C:\Caving\Mapiah' $false
Test-Update 'Mapiah Multiwindow' 'Mapiah-multiwindow' "$x86\Mapiah Multiwindow" "$env:ProgramFiles\Mapiah Multiwindow" $false
