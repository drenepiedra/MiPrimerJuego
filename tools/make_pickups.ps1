# Genera los iconos de moneda y poción (16x16) en assets/pickups/.
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File tools\make_pickups.ps1

Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
$outDir = Join-Path $root 'assets\pickups'
New-Item -ItemType Directory -Path $outDir -Force | Out-Null

function C($r, $g, $b, $a = 255) { return [System.Drawing.Color]::FromArgb($a, $r, $g, $b) }

function New-Coin($file) {
    $bmp = New-Object System.Drawing.Bitmap 16, 16
    for ($y = 0; $y -lt 16; $y++) {
        for ($x = 0; $x -lt 16; $x++) {
            $dx = ($x - 7.5) / 7.0
            $dy = ($y - 7.5) / 7.0
            $d = ($dx * $dx) + ($dy * $dy)
            if ($d -le 1.0) {
                $col = C 245 196 55
                if ($d -gt 0.72) { $col = C 150 95 20 }
                elseif ($d -le 0.30 -and $x -lt 8 -and $y -lt 8) { $col = C 255 245 150 }
                elseif (([math]::Abs($x - 7.5) -le 1.2) -and $y -ge 5 -and $y -le 10) { $col = C 200 140 30 }
                $bmp.SetPixel($x, $y, $col)
            }
        }
    }
    $bmp.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Output ("OK " + $file)
}

function New-Potion($file) {
    $bmp = New-Object System.Drawing.Bitmap 16, 16
    # Corcho
    for ($y = 1; $y -le 3; $y++) { for ($x = 6; $x -le 9; $x++) { $bmp.SetPixel($x, $y, (C 150 100 60)) } }
    # Cuello de cristal
    for ($y = 4; $y -le 5; $y++) { for ($x = 6; $x -le 9; $x++) { $bmp.SetPixel($x, $y, (C 210 225 235)) } }
    # Cuerpo
    for ($y = 6; $y -le 14; $y++) {
        $half = 4
        if ($y -le 8) { $half = 3 }
        for ($x = (7 - $half); $x -le (8 + $half); $x++) {
            $col = C 210 225 235
            if ($x -eq (7 - $half) -or $x -eq (8 + $half) -or $y -eq 14) { $col = C 140 160 175 }
            elseif ($y -ge 8 -and $y -le 13) { $col = C 220 45 65 }
            $bmp.SetPixel($x, $y, $col)
        }
    }
    # Brillo
    $bmp.SetPixel(5, 9, (C 255 170 180))
    $bmp.SetPixel(5, 10, (C 255 200 205))
    $bmp.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Output ("OK " + $file)
}

New-Coin (Join-Path $outDir 'coin.png')
New-Potion (Join-Path $outDir 'potion.png')
Write-Output 'PICKUPS OK'
