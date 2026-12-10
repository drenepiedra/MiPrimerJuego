# Genera la textura de ladrillos del castillo (assets/environment/brick_wall.png).
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File tools\make_brick_wall.ps1
# Requiere System.Drawing (Windows). El patron tilea sin costuras a 128x128.

Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
$outPath = Join-Path $root 'assets\environment\brick_wall.png'

$W = 128; $H = 128
$bmp = New-Object System.Drawing.Bitmap $W, $H
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.Clear([System.Drawing.Color]::FromArgb(255, 74, 56, 48))  # mortero

$palette = @(
    @(156, 71, 51), @(168, 79, 57), @(138, 60, 44),
    @(176, 88, 63), @(126, 53, 40), @(149, 66, 49)
)
$rand = New-Object System.Random 7
$rowH = 16; $brickW = 32; $mortar = 2

for ($row = 0; $row -lt ($H / $rowH); $row++) {
    $offset = 0
    if ($row % 2 -eq 1) { $offset = [int]($brickW / 2) }
    for ($col = -1; $col -lt ($W / $brickW) + 1; $col++) {
        $x0 = $col * $brickW + $offset
        $y0 = $row * $rowH
        $c = $palette[$rand.Next(0, $palette.Count)]
        $shade = $rand.Next(-10, 11)
        $r = [math]::Max(0, [math]::Min(255, $c[0] + $shade))
        $gg = [math]::Max(0, [math]::Min(255, $c[1] + $shade))
        $b = [math]::Max(0, [math]::Min(255, $c[2] + $shade))

        $brick = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, $r, $gg, $b))
        $rect = New-Object System.Drawing.Rectangle ($x0 + $mortar), ($y0 + $mortar), ($brickW - $mortar * 2), ($rowH - $mortar * 2)
        $g.FillRectangle($brick, $rect)
        $brick.Dispose()

        # Bisel: 1 px de luz arriba y 1 px de sombra abajo.
        $hi = [System.Drawing.Color]::FromArgb(255, [math]::Min(255, $r + 24), [math]::Min(255, $gg + 22), [math]::Min(255, $b + 20))
        $lo = [System.Drawing.Color]::FromArgb(255, [math]::Max(0, $r - 26), [math]::Max(0, $gg - 22), [math]::Max(0, $b - 18))
        $penHi = New-Object System.Drawing.Pen $hi, 1
        $penLo = New-Object System.Drawing.Pen $lo, 1
        $g.DrawLine($penHi, ($x0 + $mortar), ($y0 + $mortar), ($x0 + $brickW - $mortar - 1), ($y0 + $mortar))
        $g.DrawLine($penLo, ($x0 + $mortar), ($y0 + $rowH - $mortar - 1), ($x0 + $brickW - $mortar - 1), ($y0 + $rowH - $mortar - 1))
        $penHi.Dispose(); $penLo.Dispose()

        # Moteado sutil del ladrillo (solo dentro del lienzo).
        for ($n = 0; $n -lt 5; $n++) {
            $px = $rand.Next($x0 + $mortar + 1, $x0 + $brickW - $mortar - 1)
            $py = $rand.Next($y0 + $mortar + 1, $y0 + $rowH - $mortar - 1)
            if ($px -ge 0 -and $px -lt $W -and $py -ge 0 -and $py -lt $H) {
                $bmp.SetPixel($px, $py, [System.Drawing.Color]::FromArgb(255, [math]::Max(0, $r - 12), [math]::Max(0, $gg - 10), [math]::Max(0, $b - 8)))
            }
        }
    }
}

$g.Dispose()
$bmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Write-Output ("OK pared de ladrillos -> " + $outPath)
