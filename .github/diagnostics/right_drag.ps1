# TEMPORARY Windows right-drag diagnostic. Starts Mapiah, then drives the
# real mouse with SendInput-level calls (mouse_event), so the events go
# through Flutter's Windows embedder like a user's, and takes screenshots.
param(
  [Parameter(Mandatory = $true)][string]$Exe,
  [Parameter(Mandatory = $true)][string]$Th2,
  [Parameter(Mandatory = $true)][string]$OutDir
)

$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$scriptLog = Join-Path $OutDir 'script.log'

Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class Win {
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint flags, int dx, int dy, uint data, UIntPtr extra);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int cmd);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT rect);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
}
'@

$MOVE = 0x0001; $RIGHTDOWN = 0x0008; $RIGHTUP = 0x0010
$LEFTDOWN = 0x0002; $LEFTUP = 0x0004

function Log([string]$m) {
  $line = "$(Get-Date -Format o) $m"
  Write-Host $line
  Add-Content -Path $scriptLog -Value $line
}

function Shot([string]$name) {
  $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
  $bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size)
  $bmp.Save((Join-Path $OutDir "$name.png"), [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose()
  Log "screenshot $name"
}

function Move-Relative([int]$dx, [int]$dy, [int]$steps, [int]$delayMs) {
  for ($i = 0; $i -lt $steps; $i++) {
    [Win]::mouse_event($MOVE, $dx, $dy, 0, [UIntPtr]::Zero)
    Start-Sleep -Milliseconds $delayMs
  }
}

function Center-Cursor {
  [Win]::SetCursorPos($script:cx, $script:cy) | Out-Null
  Start-Sleep -Milliseconds 300
}

function Close-Menu {
  # Escape closes Mapiah's auto-dismiss overlays.
  [System.Windows.Forms.SendKeys]::SendWait('{ESC}')
  Start-Sleep -Milliseconds 800
}

Log "starting $Exe $Th2"
$proc = Start-Process -FilePath $Exe -ArgumentList "`"$Th2`"" -PassThru
$deadline = (Get-Date).AddSeconds(90)
while (($proc.MainWindowHandle -eq [IntPtr]::Zero) -and ((Get-Date) -lt $deadline)) {
  Start-Sleep -Milliseconds 500
  $proc.Refresh()
}
if ($proc.MainWindowHandle -eq [IntPtr]::Zero) { Shot 'no-window'; throw 'Mapiah window did not appear' }

$hwnd = $proc.MainWindowHandle
[Win]::ShowWindow($hwnd, 3) | Out-Null   # SW_MAXIMIZE
[Win]::SetForegroundWindow($hwnd) | Out-Null
Start-Sleep -Seconds 8                   # let the file load and render
$r = New-Object Win+RECT
[Win]::GetWindowRect($hwnd, [ref]$r) | Out-Null
$script:cx = [int](($r.Left + $r.Right) / 2)
$script:cy = [int](($r.Top + $r.Bottom) / 2)
Log "window rect $($r.Left),$($r.Top),$($r.Right),$($r.Bottom) center $cx,$cy"
Shot '00-start'

# Dismiss the first-start "Help improve Mapiah" dialog: "No thanks".
[Win]::SetCursorPos(664, 502) | Out-Null
Start-Sleep -Milliseconds 300
[Win]::mouse_event($LEFTDOWN, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 80
[Win]::mouse_event($LEFTUP, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 1500
Shot '00b-after-consent'

# Focus the canvas with a left click on an empty spot first.
Center-Cursor
[Win]::mouse_event($LEFTDOWN, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 80
[Win]::mouse_event($LEFTUP, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 800
Close-Menu

$scenarios = @(
  @{ name = '01-long-fast-drag';  steps = 60;  dx = 5; dy = 2; delay = 8;  pauseBeforeUp = 0 },
  @{ name = '02-long-slow-drag';  steps = 120; dx = 2; dy = 1; delay = 25; pauseBeforeUp = 0 },
  @{ name = '03-drag-then-hold';  steps = 60;  dx = 5; dy = 0; delay = 8;  pauseBeforeUp = 700 },
  @{ name = '04-plain-right-click'; steps = 0; dx = 0; dy = 0; delay = 0;  pauseBeforeUp = 80 }
)

foreach ($s in $scenarios) {
  Center-Cursor
  Log "SCENARIO $($s.name) begin"
  [Win]::mouse_event($RIGHTDOWN, 0, 0, 0, [UIntPtr]::Zero)
  Start-Sleep -Milliseconds 60
  Move-Relative $s.dx $s.dy $s.steps $s.delay
  if ($s.pauseBeforeUp -gt 0) { Start-Sleep -Milliseconds $s.pauseBeforeUp }
  [Win]::mouse_event($RIGHTUP, 0, 0, 0, [UIntPtr]::Zero)
  Log "SCENARIO $($s.name) released"
  Start-Sleep -Milliseconds 1500
  Shot $s.name
  Close-Menu
}

Log 'closing Mapiah'
Stop-Process -Id $proc.Id -Force
