# RegisterFileType.ps1
# Registers .vert files so double-clicking them opens SmartGraph.
# Run once after building the project.
#
# Usage:
#   .\RegisterFileType.ps1
#   .\RegisterFileType.ps1 -ExePath "C:\some\other\SmartGraph.exe"
#
# To undo the registration run:
#   .\RegisterFileType.ps1 -Unregister

param(
    [string]$ExePath    = "",
    [switch]$Unregister = $false
)

$ProgId = "SmartGraph.VertexFile"

if ($Unregister) {
    Remove-Item -Path "HKCU:\Software\Classes\.vert"  -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -Path "HKCU:\Software\Classes\$ProgId" -Recurse -Force -ErrorAction SilentlyContinue
    # Notify the shell
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class Shell { [DllImport("shell32.dll")] public static extern void SHChangeNotify(int e, int f, IntPtr a, IntPtr b); }
"@ -ErrorAction SilentlyContinue
    [Shell]::SHChangeNotify(0x08000000, 0, [IntPtr]::Zero, [IntPtr]::Zero)
    Write-Host "File type .vert unregistered."
    exit 0
}

# Resolve exe path
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
if ($ExePath -eq "") {
    $ExePath = Join-Path $ScriptDir "SmartGraph.exe"
}
if (-not (Test-Path $ExePath)) {
    Write-Error "SmartGraph.exe not found at: $ExePath`nBuild the project first, then run this script."
    exit 1
}

$IconPath = Join-Path (Split-Path -Parent $ExePath) "SmartGraph_FileIcon.ico"

# ── Generate file icon ────────────────────────────────────────────────────────
Add-Type -AssemblyName System.Drawing

function Write-Ico {
    param([System.Drawing.Bitmap]$Bmp, [string]$Path)

    $w = $Bmp.Width
    $h = $Bmp.Height

    # Lock bitmap pixels (BGRA, top-to-bottom)
    $rect = New-Object System.Drawing.Rectangle(0, 0, $w, $h)
    $bd   = $Bmp.LockBits($rect,
                [System.Drawing.Imaging.ImageLockMode]::ReadOnly,
                [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $stride = [Math]::Abs($bd.Stride)
    $buf    = New-Object byte[] ($h * $stride)
    [System.Runtime.InteropServices.Marshal]::Copy($bd.Scan0, $buf, 0, $buf.Length)
    $Bmp.UnlockBits($bd)

    # AND-mask: 1 bit/pixel, row padded to DWORD
    $maskRowBytes = [int]([Math]::Ceiling($w / 32.0)) * 4
    $maskSize     = $h * $maskRowBytes
    $imgSize      = $h * $w * 4
    $bmpDataSize  = 40 + $imgSize + $maskSize

    $fs = [System.IO.File]::Open($Path, [System.IO.FileMode]::Create)
    $bw = New-Object System.IO.BinaryWriter($fs)
    try {
        # ICONDIR
        $bw.Write([uint16]0); $bw.Write([uint16]1); $bw.Write([uint16]1)

        # ICONDIRENTRY
        $bw.Write([byte]$w);  $bw.Write([byte]$h)
        $bw.Write([byte]0);   $bw.Write([byte]0)
        $bw.Write([uint16]1); $bw.Write([uint16]32)
        $bw.Write([uint32]$bmpDataSize); $bw.Write([uint32]22)

        # BITMAPINFOHEADER
        $bw.Write([uint32]40)
        $bw.Write([int32]$w); $bw.Write([int32]($h * 2))
        $bw.Write([uint16]1); $bw.Write([uint16]32)
        $bw.Write([uint32]0); $bw.Write([uint32]$imgSize)
        $bw.Write([int32]0);  $bw.Write([int32]0)
        $bw.Write([uint32]0); $bw.Write([uint32]0)

        # Pixel rows – ICO/BMP stores bottom-to-top
        for ($y = $h - 1; $y -ge 0; $y--) {
            $bw.Write($buf, $y * $stride, $w * 4)
        }

        # AND mask – all zeros (alpha channel controls opacity)
        $bw.Write((New-Object byte[] $maskSize))
    }
    finally {
        $bw.Close(); $fs.Close()
    }
}

function New-GraphBitmap {
    param([int]$Size)

    $bmp = New-Object System.Drawing.Bitmap($Size, $Size,
               [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g   = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.Clear([System.Drawing.Color]::Transparent)

    # Scale factor relative to 48px reference size
    $s = $Size / 48.0

    # Dark-navy background circle
    $bgBrush = New-Object System.Drawing.SolidBrush(
        [System.Drawing.Color]::FromArgb(255, 25, 35, 58))
    $g.FillEllipse($bgBrush, [int](1*$s), [int](1*$s),
                   [int](46*$s), [int](46*$s))
    $bgBrush.Dispose()

    # Node centres (triangle layout)
    $cx = $Size / 2.0
    $n1 = [System.Drawing.PointF]::new($cx,         [float](10*$s))   # top
    $n2 = [System.Drawing.PointF]::new([float](12*$s), [float](37*$s))  # bottom-left
    $n3 = [System.Drawing.PointF]::new([float](36*$s), [float](37*$s))  # bottom-right

    # Edge lines
    $edgePen = New-Object System.Drawing.Pen(
        [System.Drawing.Color]::FromArgb(160, 180, 210, 255), [float](1.5*$s))
    $g.DrawLine($edgePen, $n1, $n2)
    $g.DrawLine($edgePen, $n1, $n3)
    $g.DrawLine($edgePen, $n2, $n3)
    $edgePen.Dispose()

    # Nodes
    $nr        = [float](5.5 * $s)   # node radius
    $nodeBrush = New-Object System.Drawing.SolidBrush(
        [System.Drawing.Color]::FromArgb(255, 30, 120, 215))
    $nodePen   = New-Object System.Drawing.Pen(
        [System.Drawing.Color]::FromArgb(220, 255, 255, 255), [float](1.2*$s))

    foreach ($pt in @($n1, $n2, $n3)) {
        $g.FillEllipse($nodeBrush, $pt.X - $nr, $pt.Y - $nr, $nr*2, $nr*2)
        $g.DrawEllipse($nodePen,   $pt.X - $nr, $pt.Y - $nr, $nr*2, $nr*2)
    }

    $nodeBrush.Dispose(); $nodePen.Dispose(); $g.Dispose()
    return $bmp
}

# Generate two sizes and pick the larger for the .ico
$bmp32 = New-GraphBitmap -Size 32
$bmp48 = New-GraphBitmap -Size 48

# Save as 48px icon (simpler single-image ICO)
Write-Ico -Bmp $bmp48 -Path $IconPath
$bmp32.Dispose(); $bmp48.Dispose()

Write-Host "Icon saved: $IconPath"

# ── Register file type in HKCU (no admin required) ───────────────────────────
$OpenCmd = "`"$ExePath`" `"%1`""

# .vert → ProgID
New-Item -Path "HKCU:\Software\Classes\.vert" -Force | Out-Null
Set-ItemProperty "HKCU:\Software\Classes\.vert" "(default)" $ProgId
Set-ItemProperty "HKCU:\Software\Classes\.vert" "Content Type" "application/x-smartgraph"

# ProgID root
New-Item -Path "HKCU:\Software\Classes\$ProgId" -Force | Out-Null
Set-ItemProperty "HKCU:\Software\Classes\$ProgId" "(default)" "SmartGraph Graph File"

# Default icon
New-Item -Path "HKCU:\Software\Classes\$ProgId\DefaultIcon" -Force | Out-Null
Set-ItemProperty "HKCU:\Software\Classes\$ProgId\DefaultIcon" "(default)" $IconPath

# Open verb (parent before child to avoid -Force overwriting child keys)
New-Item -Path "HKCU:\Software\Classes\$ProgId\shell\open" -Force | Out-Null
Set-ItemProperty "HKCU:\Software\Classes\$ProgId\shell\open" "FriendlyAppName" "SmartGraph"

New-Item -Path "HKCU:\Software\Classes\$ProgId\shell\open\command" -Force | Out-Null
Set-ItemProperty "HKCU:\Software\Classes\$ProgId\shell\open\command" "(default)" $OpenCmd

# Notify Explorer so icons refresh immediately
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class Shell {
    [DllImport("shell32.dll")]
    public static extern void SHChangeNotify(int wEventId, int uFlags, IntPtr dwItem1, IntPtr dwItem2);
}
"@ -ErrorAction SilentlyContinue
[Shell]::SHChangeNotify(0x08000000, 0, [IntPtr]::Zero, [IntPtr]::Zero)

Write-Host ""
Write-Host "Done! .vert files are now associated with SmartGraph."
Write-Host "Double-clicking a .vert file will open it directly in SmartGraph."
Write-Host ""
Write-Host "To undo: .\RegisterFileType.ps1 -Unregister"
