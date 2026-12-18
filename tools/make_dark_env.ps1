# Genera el entorno oscuro de mazmorra/bosque: suelo, muros, ruinas, puerta,
# brazeros, glow, vineta, hojas, goblin y Cranial Beast.
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File tools\make_dark_env.ps1

Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
$envDir = Join-Path $root 'assets\environment'
$uiDir = Join-Path $root 'assets\ui'
$gobDir = Join-Path $root 'assets\enemies\goblin'
$beastDir = Join-Path $root 'assets\enemies\beast'
New-Item -ItemType Directory -Path $envDir, $uiDir, $gobDir, $beastDir -Force | Out-Null

function C($r, $g, $b, $a = 255) {
    return [System.Drawing.Color]::FromArgb($a, [math]::Max(0, [math]::Min(255, [int]$r)), [math]::Max(0, [math]::Min(255, [int]$g)), [math]::Max(0, [math]::Min(255, [int]$b)))
}
function Px($bmp, $x, $y, $c) {
    $x = [int]$x; $y = [int]$y
    if ($x -ge 0 -and $x -lt $bmp.Width -and $y -ge 0 -and $y -lt $bmp.Height) { $bmp.SetPixel($x, $y, $c) }
}
function Rect($bmp, $x0, $y0, $x1, $y1, $c) {
    for ($y = [int]$y0; $y -le [int]$y1; $y++) { for ($x = [int]$x0; $x -le [int]$x1; $x++) { Px $bmp $x $y $c } }
}
function Ell($bmp, $cx, $cy, $rx, $ry, $c) {
    for ($y = [int]($cy - $ry); $y -le [int]($cy + $ry); $y++) {
        for ($x = [int]($cx - $rx); $x -le [int]($cx + $rx); $x++) {
            $dx = ($x - $cx) / [double]$rx; $dy = ($y - $cy) / [double]$ry
            if (($dx * $dx) + ($dy * $dy) -le 1.0) { Px $bmp $x $y $c }
        }
    }
}
function In-Ell($x, $y, $cx, $cy, $rx, $ry) {
    $dx = ($x - $cx) / [double]$rx
    $dy = ($y - $cy) / [double]$ry
    return (($dx * $dx) + ($dy * $dy)) -le 1.0
}
function Save-Bmp($bmp, $file) {
    $bmp.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Output ("OK " + $file)
}

# ---------------------------------------------------------------- SUELO OSCURO
function Save-FloorDark($file) {
    $W = 384; $H = 256
    $bmp = New-Object System.Drawing.Bitmap $W, $H
    for ($y = 0; $y -lt $H; $y++) {
        for ($x = 0; $x -lt $W; $x++) {
            $n = ((($x * 7 + $y * 13) % 5) - 2) + ((([int]($x / 8) * 5 + [int]($y / 8) * 3) % 5) - 2)
            $bmp.SetPixel($x, $y, (C (34 + $n) (25 + $n) (40 + $n)))
        }
    }
    $rand = New-Object System.Random 31
    for ($i = 0; $i -lt 340; $i++) {
        $px = $rand.Next(4, $W - 4); $py = $rand.Next(4, $H - 4); $ww = $rand.Next(1, 3); $hh = $rand.Next(1, 3)
        $t = $rand.Next(0, 3)
        if ($t -eq 0) { $col = C 19 15 27 } elseif ($t -eq 1) { $col = C 66 54 64 } else { $col = C 92 80 82 }
        Rect $bmp $px $py ($px + $ww) ($py + $hh) $col
        if ($t -gt 0) { Px $bmp ($px + 1) $py (C 112 98 96) }
    }
    for ($i = 0; $i -lt 40; $i++) {
        $cxx = $rand.Next(12, $W - 12); $cyy = $rand.Next(12, $H - 12)
        for ($s = 0; $s -lt 10; $s++) {
            Px $bmp $cxx $cyy (C 15 11 21)
            $cxx += $rand.Next(-1, 2); $cyy += $rand.Next(0, 2)
        }
    }
    for ($i = 0; $i -lt 150; $i++) {
        $px = $rand.Next(4, $W - 5); $py = $rand.Next(4, $H - 5)
        if ($rand.Next(0, 4) -eq 0) { $col = C 86 145 86 } else { $col = C 46 92 60 }
        Rect $bmp $px $py ($px + 2) ($py + 1) $col
        Px $bmp ($px + 1) ($py + 2) (C 34 76 48)
    }
    for ($i = 0; $i -lt 180; $i++) {
        $px = $rand.Next(4, $W - 4); $py = $rand.Next(4, $H - 4)
        Rect $bmp $px $py ($px + 1) ($py + 1) (C 74 84 76)
    }
    Save-Bmp $bmp $file
}
Save-FloorDark (Join-Path $envDir 'floor_dark.png')

# ---------------------------------------------------------------- MURO OSCURO
function Save-WallDark($file) {
    $W = 64; $H = 64
    $bmp = New-Object System.Drawing.Bitmap $W, $H
    $rand = New-Object System.Random 41
    for ($y = 0; $y -lt $H; $y++) { for ($x = 0; $x -lt $W; $x++) { $bmp.SetPixel($x, $y, (C 12 12 20)) } }
    for ($row = 0; $row -lt 8; $row++) {
        $off = 0; if ($row % 2 -eq 1) { $off = 8 }
        for ($col = -1; $col -lt 5; $col++) {
            $x0 = $col * 16 + $off; $y0 = $row * 8
            $base = 28 + $rand.Next(0, 12)
            $br = $base; $bg = $base + 4; $bb = $base + 14
            for ($yy = 1; $yy -le 6; $yy++) {
                for ($xx = 1; $xx -le 14; $xx++) {
                    $px = $x0 + $xx; $py = $y0 + $yy
                    if ($px -lt 0 -or $px -ge $W) { continue }
                    $v = $rand.Next(-3, 4)
                    $col2 = C ($br + $v) ($bg + $v) ($bb + $v)
                    if ($yy -eq 1) { $col2 = C ($br + 18) ($bg + 18) ($bb + 20) }
                    if ($yy -eq 6) { $col2 = C ($br - 12) ($bg - 12) ($bb - 10) }
                    $bmp.SetPixel($px, $py, $col2)
                }
            }
            if ($rand.Next(0, 4) -eq 0) {
                $mx = $x0 + $rand.Next(2, 10); $my = $y0 + $rand.Next(1, 4)
                for ($k = 0; $k -lt 5; $k++) {
                    Px $bmp ($mx + ($k % 3)) ($my + [int][math]::Floor($k / 3)) (C 52 104 64)
                }
            }
        }
    }
    Save-Bmp $bmp $file
}
Save-WallDark (Join-Path $envDir 'wall_dark.png')

# ---------------------------------------------------------------- RUINAS DE PIEDRA
function Save-RuinTexture($file) {
    $W = 128; $H = 128
    $bmp = New-Object System.Drawing.Bitmap $W, $H
    $rand = New-Object System.Random 53
    for ($y = 0; $y -lt $H; $y++) { for ($x = 0; $x -lt $W; $x++) { $bmp.SetPixel($x, $y, (C 20 24 22)) } }
    for ($ty = 0; $ty -lt 4; $ty++) {
        for ($tx = 0; $tx -lt 4; $tx++) {
            $x0 = $tx * 32; $y0 = $ty * 32
            $br = 66 + $rand.Next(0, 16); $bg = 76 + $rand.Next(0, 14); $bb = 66 + $rand.Next(0, 12)
            for ($yy = 2; $yy -le 29; $yy++) {
                for ($xx = 2; $xx -le 29; $xx++) {
                    $v = $rand.Next(-4, 5)
                    $col = C ($br + $v) ($bg + $v) ($bb + $v)
                    if ($yy -eq 2 -or $xx -eq 2) { $col = C ($br + 22) ($bg + 22) ($bb + 20) }
                    if ($yy -eq 29 -or $xx -eq 29) { $col = C ($br - 20) ($bg - 20) ($bb - 18) }
                    $bmp.SetPixel($x0 + $xx, $y0 + $yy, $col)
                }
            }
            for ($c = 0; $c -lt 2; $c++) {
                $cx = $x0 + $rand.Next(6, 26); $cy = $y0 + $rand.Next(6, 26)
                for ($s = 0; $s -lt 7; $s++) {
                    Px $bmp $cx $cy (C 34 40 36)
                    $cx += $rand.Next(-2, 3); $cy += $rand.Next(-1, 3)
                }
            }
            if ($rand.Next(0, 10) -lt 6) {
                $mx = $x0 + $rand.Next(3, 24); $my = $y0 + $rand.Next(3, 24)
                for ($k = 0; $k -lt 10; $k++) {
                    Px $bmp ($mx + $rand.Next(-3, 4)) ($my + $rand.Next(-2, 3)) (C 52 106 66)
                }
            }
        }
    }
    Save-Bmp $bmp $file
}
Save-RuinTexture (Join-Path $envDir 'ruin_texture.png')

function Save-RuinPatch($file) {
    $W = 192; $H = 128
    $bmp = New-Object System.Drawing.Bitmap $W, $H
    $rand = New-Object System.Random 61
    $ellipses = @(
        @(70, 64, 62, 40), @(128, 52, 52, 34), @(108, 92, 62, 26), @(46, 46, 30, 22), @(154, 86, 28, 22)
    )
    for ($y = 0; $y -lt $H; $y++) {
        for ($x = 0; $x -lt $W; $x++) {
            $inside = (In-Ell $x $y 70 64 62 40) -or (In-Ell $x $y 128 52 52 34) -or (In-Ell $x $y 108 92 62 26) -or (In-Ell $x $y 46 46 30 22) -or (In-Ell $x $y 154 86 28 22)
            if (-not $inside) { continue }
            $tx = [int][math]::Floor($x / 16); $ty = [int][math]::Floor($y / 16)
            $lx = $x % 16; $ly = $y % 16
            if ($lx -lt 1 -or $ly -lt 1) { $bmp.SetPixel($x, $y, (C 20 26 22)); continue }
            $h = (($tx * 7 + $ty * 11) % 5)
            $br = 62 + $h * 3; $bg = 72 + $h * 3; $bb = 62 + $h * 2
            $col = C $br $bg $bb
            if ($ly -eq 1 -or $lx -eq 1) { $col = C ($br + 20) ($bg + 20) ($bb + 18) }
            if ($ly -eq 15 -or $lx -eq 15) { $col = C ($br - 18) ($bg - 18) ($bb - 16) }
            $bmp.SetPixel($x, $y, $col)
        }
    }
    for ($i = 0; $i -lt 120; $i++) {
        $px = $rand.Next(8, 184); $py = $rand.Next(8, 120)
        if ($bmp.GetPixel($px, $py).A -gt 0) {
            $col = C (52 + $rand.Next(0, 40)) (106 + $rand.Next(0, 50)) 66
            Px $bmp $px $py $col
            if ($rand.Next(0, 2) -eq 0) { Px $bmp ($px + 1) $py $col }
        }
    }
    Save-Bmp $bmp $file
}
# ruin_patch.png se genera con tools/make_ruin_patch.gd

# ---------------------------------------------------------------- HOJA
$leaf = New-Object System.Drawing.Bitmap 8, 8
Rect $leaf 2 3 5 4 (C 78 150 86); Rect $leaf 3 2 4 5 (C 100 180 100)
Px $leaf 1 4 (C 60 120 70); Px $leaf 6 3 (C 60 120 70); Px $leaf 3 3 (C 150 225 130)
Save-Bmp $leaf (Join-Path $envDir 'leaf.png')

# ---------------------------------------------------------------- PUERTA DE REJAS
$door = New-Object System.Drawing.Bitmap 120, 56
Rect $door 0 0 119 55 (C 8 8 16)
Rect $door 0 0 4 55 (C 62 72 96); Rect $door 115 0 119 55 (C 62 72 96)
Rect $door 0 0 119 3 (C 62 72 96); Rect $door 0 52 119 55 (C 62 72 96)
Rect $door 0 0 119 0 (C 104 118 146); Rect $door 0 0 0 55 (C 104 118 146)
Rect $door 8 6 111 25 (C 30 66 56)
Rect $door 10 8 109 23 (C 150 220 175)
for ($yy = 8; $yy -le 23; $yy++) { Px $door 10 $yy (C 186 244 200); Px $door 109 $yy (C 110 176 150) }
foreach ($gx in @(18, 50, 82)) { foreach ($gy in @(10, 17)) { Rect $door $gx $gy ($gx + 11) ($gy + 5) (C 26 52 46) } }
for ($bx = 10; $bx -le 104; $bx += 19) {
    Rect $door $bx 29 ($bx + 5) 51 (C 64 74 98)
    Rect $door $bx 29 $bx 51 (C 104 118 148)
    Rect $door ($bx + 5) 29 ($bx + 5) 51 (C 34 40 58)
}
Rect $door 5 39 114 42 (C 50 58 80); Rect $door 5 39 114 39 (C 84 96 124)
Save-Bmp $door (Join-Path $envDir 'grate_door.png')

# ---------------------------------------------------------------- BRAZERO / ORBE
$brz = New-Object System.Drawing.Bitmap 32, 32
Ell $brz 16 27 10 4 (C 20 16 26); Rect $brz 14 20 17 26 (C 26 22 34)
Ell $brz 16 14 8.5 8.5 (C 140 60 26)
Ell $brz 16 14 7.5 7.5 (C 255 140 40)
Ell $brz 15 13 5.8 5.8 (C 255 192 72)
Ell $brz 14 11 3.6 3.6 (C 255 236 144)
Rect $brz 12 9 14 11 (C 255 255 225)
Save-Bmp $brz (Join-Path $envDir 'brazier.png')

# ---------------------------------------------------------------- GLOW
$glow = New-Object System.Drawing.Bitmap 64, 64
for ($y = 0; $y -lt 64; $y++) {
    for ($x = 0; $x -lt 64; $x++) {
        $dx = ($x - 31.5) / 32.0; $dy = ($y - 31.5) / 32.0
        $d = [math]::Sqrt(($dx * $dx) + ($dy * $dy))
        $a = [math]::Max(0.0, 1.0 - $d); $a = $a * $a
        $glow.SetPixel($x, $y, (C 255 255 255 ([int]($a * 255))))
    }
}
Save-Bmp $glow (Join-Path $envDir 'glow.png')

# ---------------------------------------------------------------- VINETA
$vig = New-Object System.Drawing.Bitmap 320, 180
for ($y = 0; $y -lt 180; $y++) {
    for ($x = 0; $x -lt 320; $x++) {
        $nx = ($x - 159.5) / 160.0; $ny = ($y - 89.5) / 90.0
        $r = [math]::Sqrt(($nx * $nx) + ($ny * $ny))
        $t = [math]::Max(0.0, [math]::Min(1.0, ($r - 0.52) / 0.62))
        $a = $t * $t * (3.0 - 2.0 * $t)
        $vig.SetPixel($x, $y, (C 8 4 16 ([int]($a * 235))))
    }
}
Save-Bmp $vig (Join-Path $uiDir 'vignette.png')

# ---------------------------------------------------------------- GOBLIN
$G_DARK = C 16 44 26; $G_BODY = C 62 150 80; $G_LIGHT = C 110 200 112; $G_BELLY = C 150 222 130
$G_EYE = C 255 236 90; $G_PUP = C 16 28 16; $G_WHITE = C 245 255 235; $G_CLOTH = C 60 42 58

function Draw-Goblin($phase, $mode) {
    $bmp = New-Object System.Drawing.Bitmap 48, 48
    $dead = $mode -eq 'dead'
    $bob = 0
    if ($phase -eq 1 -or $phase -eq 3) { $bob = -1 }
    if ($mode -eq 'hit') { $bob = 1 }
    if ($dead) {
        Ell $bmp 24 42 17 4 $G_DARK
        Ell $bmp 24 41 15 3 $G_BODY
        Ell $bmp 18 41 5 2 $G_LIGHT
        Rect $bmp 8 40 11 43 $G_DARK; Rect $bmp 37 40 40 43 $G_DARK
        return $bmp
    }
    # Piernas
    Rect $bmp 18 37 22 43 $G_DARK; Rect $bmp 26 37 30 43 $G_DARK
    Rect $bmp 18 39 21 43 (C 40 70 50); Rect $bmp 27 39 30 43 (C 40 70 50)
    # Brazos y garras
    $sw = 0; if ($phase -eq 1) { $sw = -1 } elseif ($phase -eq 3) { $sw = 1 }
    Rect $bmp 8 (26 + $bob + $sw) 13 (35 + $bob + $sw) $G_DARK
    Rect $bmp 9 (27 + $bob + $sw) 12 (34 + $bob + $sw) $G_BODY
    Rect $bmp 34 (26 + $bob - $sw) 39 (35 + $bob - $sw) $G_DARK
    Rect $bmp 35 (27 + $bob - $sw) 38 (34 + $bob - $sw) $G_BODY
    Rect $bmp 9 (35 + $bob + $sw) 10 (37 + $bob + $sw) $G_WHITE
    Rect $bmp 37 (35 + $bob - $sw) 38 (37 + $bob - $sw) $G_WHITE
    # Cuerpo
    Ell $bmp 24 (31 + $bob) 12 10 $G_DARK
    Ell $bmp 24 (31 + $bob) 10.5 8.8 $G_BODY
    Ell $bmp 24 (33 + $bob) 7 6 $G_BELLY
    Rect $bmp 17 (34 + $bob) 31 (38 + $bob) $G_CLOTH
    # Orejas
    Rect $bmp 8 (15 + $bob) 12 (21 + $bob) $G_DARK
    Rect $bmp 9 (16 + $bob) 11 (20 + $bob) $G_BODY
    Rect $bmp 36 (15 + $bob) 39 (21 + $bob) $G_DARK
    Rect $bmp 37 (16 + $bob) 38 (20 + $bob) $G_BODY
    # Cabeza
    Ell $bmp 24 (18 + $bob) 13 11 $G_DARK
    Ell $bmp 24 (18 + $bob) 11.5 9.8 $G_BODY
    Ell $bmp 22 (14 + $bob) 5 3.5 $G_LIGHT
    # Ojos
    foreach ($ex in @(15, 27)) {
        Rect $bmp $ex (16 + $bob) ($ex + 5) (21 + $bob) $G_EYE
        Rect $bmp ($ex + 2) (17 + $bob) ($ex + 3) (20 + $bob) $G_PUP
        Px $bmp ($ex + 1) (17 + $bob) $G_WHITE
    }
    # Boca y colmillos
    Rect $bmp 20 (24 + $bob) 28 (25 + $bob) $G_DARK
    Px $bmp 21 (25 + $bob) $G_WHITE; Px $bmp 26 (26 + $bob) $G_WHITE
    return $bmp
}

function Save-Sheet($file, $frames, $fw, $fh, $drawer) {
    $sheet = New-Object System.Drawing.Bitmap ($fw * $frames.Count), $fh
    for ($i = 0; $i -lt $frames.Count; $i++) {
        $frame = & $drawer $frames[$i].Phase $frames[$i].Mode
        for ($y = 0; $y -lt $fh; $y++) {
            for ($x = 0; $x -lt $fw; $x++) {
                $c = $frame.GetPixel($x, $y)
                if ($c.A -gt 0) { $sheet.SetPixel(($i * $fw) + $x, $y, $c) }
            }
        }
        $frame.Dispose()
    }
    Save-Bmp $sheet $file
}

Save-Sheet (Join-Path $gobDir 'idle.png') @(@{Phase=0;Mode='idle'},@{Phase=1;Mode='idle'},@{Phase=2;Mode='idle'},@{Phase=3;Mode='idle'},@{Phase=0;Mode='idle'},@{Phase=2;Mode='idle'}) 48 48 ${function:Draw-Goblin}
Save-Sheet (Join-Path $gobDir 'hit.png') @(@{Phase=0;Mode='hit'},@{Phase=1;Mode='hit'}) 48 48 ${function:Draw-Goblin}
Save-Sheet (Join-Path $gobDir 'dead.png') @(@{Phase=0;Mode='dead'},@{Phase=0;Mode='dead'},@{Phase=0;Mode='dead'},@{Phase=0;Mode='dead'}) 48 48 ${function:Draw-Goblin}

# ---------------------------------------------------------------- CRANIAL BEAST
$B_DARK = C 16 44 24; $B_BODY = C 74 170 84; $B_LIGHT = C 112 212 108; $B_HI = C 156 236 130
$B_CREASE = C 28 78 42; $B_EYE = C 255 236 90; $B_PUP = C 14 24 14; $B_MAW = C 54 14 26; $B_TOOTH = C 240 255 230

function Draw-Beast($phase, $mode) {
    $bmp = New-Object System.Drawing.Bitmap 96, 96
    $dead = $mode -eq 'dead'
    $bob = 0
    if ($phase -eq 1 -or $phase -eq 3) { $bob = -1 }
    if ($mode -eq 'hit') { $bob = 2 }
    if ($dead) {
        Ell $bmp 48 84 38 8 $B_DARK
        Ell $bmp 48 83 34 6 $B_BODY
        Ell $bmp 38 82 14 3 $B_LIGHT
        return $bmp
    }
    $open = ($mode -eq 'attack')

    # Garras laterales
    $clawY = 50 + $bob
    if ($open) { $clawY = 38 + $bob }
    foreach ($side in @(0, 1)) {
        $cx = 12; if ($side -eq 1) { $cx = 84 }
        Rect $bmp ($cx - 6) ($clawY - 2) ($cx + 6) ($clawY + 20) $B_DARK
        Rect $bmp ($cx - 4) ($clawY) ($cx + 4) ($clawY + 16) $B_BODY
        for ($t = 0; $t -lt 3; $t++) {
            $tx = $cx - 5 + $t * 5
            Rect $bmp $tx ($clawY + 16) ($tx + 2) ($clawY + 24) $B_DARK
            Rect $bmp $tx ($clawY + 16) ($tx + 1) ($clawY + 22) $B_TOOTH
        }
    }
    # Cuernos
    Rect $bmp 26 (18 + $bob) 31 (26 + $bob) $B_DARK
    Rect $bmp 65 (18 + $bob) 70 (26 + $bob) $B_DARK
    Px $bmp 26 (17 + $bob) $B_DARK; Px $bmp 70 (17 + $bob) $B_DARK

    # Cuerpo / cerebro
    Ell $bmp 48 (52 + $bob) 38 33 $B_DARK
    Ell $bmp 48 (52 + $bob) 36 31 $B_BODY
    Ell $bmp 35 (42 + $bob) 16 13 $B_LIGHT
    Ell $bmp 60 (40 + $bob) 17 13 $B_LIGHT
    Ell $bmp 36 (60 + $bob) 15 12 $B_BODY
    Ell $bmp 60 (61 + $bob) 15 12 $B_BODY
    Ell $bmp 48 (50 + $bob) 14 11 $B_BODY
    Ell $bmp 30 (38 + $bob) 6 4 $B_HI
    Ell $bmp 58 (34 + $bob) 6 4 $B_HI

    # Circunvoluciones
    for ($s = 0; $s -lt 4; $s++) {
        $sy = 34 + $s * 10 + $bob
        for ($k = 0; $k -lt 16; $k++) {
            $sx = 26 + $k * 3
            if ($k % 4 -eq 0) { Px $bmp $sx ($sy + 1) $B_CREASE }
            Px $bmp $sx $sy $B_CREASE
        }
    }
    for ($k = 0; $k -lt 12; $k++) { Px $bmp (48 + ($k % 2)) (30 + $k * 3 + $bob) $B_CREASE }
    for ($k = 0; $k -lt 8; $k++) { Px $bmp (36 + $k * 3) (44 + $k + $bob) $B_CREASE }

    # Ojos
    foreach ($ex in @(35, 54)) {
        Ell $bmp ($ex + 3) (47 + $bob) 5 5 $B_DARK
        Ell $bmp ($ex + 3) (47 + $bob) 4 4 $B_EYE
        Rect $bmp ($ex + 3) (46 + $bob) ($ex + 4) (49 + $bob) $B_PUP
        Px $bmp ($ex + 1) (45 + $bob) $B_TOOTH
    }

    # Boca
    if ($open) {
        Ell $bmp 48 (68 + $bob) 15 10 $B_DARK
        Ell $bmp 48 (68 + $bob) 12 8 $B_MAW
        for ($k = 0; $k -lt 5; $k++) {
            Px $bmp (39 + $k * 4) (61 + $bob) $B_TOOTH
            Rect $bmp (39 + $k * 4) 62 (40 + $k * 4) (64 + $bob) $B_TOOTH
            Px $bmp (40 + $k * 4) (74 + $bob) $B_TOOTH
        }
        Ell $bmp 48 (70 + $bob) 6 4 (C 190 255 170)
    } else {
        Rect $bmp 39 (65 + $bob) 57 (67 + $bob) $B_CREASE
        Px $bmp 40 (66 + $bob) $B_TOOTH; Px $bmp 55 (66 + $bob) $B_TOOTH
    }
    return $bmp
}

$beastFramesIdle = @(@{Phase=0;Mode='idle'},@{Phase=1;Mode='idle'},@{Phase=2;Mode='idle'},@{Phase=3;Mode='idle'})
Save-Sheet (Join-Path $beastDir 'idle.png') $beastFramesIdle 96 96 ${function:Draw-Beast}
Save-Sheet (Join-Path $beastDir 'attack.png') @(@{Phase=0;Mode='attack'},@{Phase=1;Mode='attack'},@{Phase=2;Mode='attack'}) 96 96 ${function:Draw-Beast}
Save-Sheet (Join-Path $beastDir 'hit.png') @(@{Phase=0;Mode='hit'},@{Phase=1;Mode='hit'}) 96 96 ${function:Draw-Beast}
Save-Sheet (Join-Path $beastDir 'dead.png') @(@{Phase=0;Mode='dead'},@{Phase=0;Mode='dead'},@{Phase=0;Mode='dead'},@{Phase=0;Mode='dead'}) 96 96 ${function:Draw-Beast}

Write-Output 'DARK ENV OK'
