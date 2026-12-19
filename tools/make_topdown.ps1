# Genera assets cenitales: heroe (4 direcciones), mago, suelo, shuriken y orbe.
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File tools\make_topdown.ps1

Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
$heroDir = Join-Path $root 'assets\characters\hero_top'
$mageDir = Join-Path $root 'assets\enemies\mage'
$floorDir = Join-Path $root 'assets\environment'
$projDir = Join-Path $root 'assets\projectiles'
New-Item -ItemType Directory -Path $heroDir, $mageDir, $floorDir, $projDir -Force | Out-Null

function C($r, $g, $b, $a = 255) {
    return [System.Drawing.Color]::FromArgb($a, [math]::Max(0, [math]::Min(255, [int]$r)), [math]::Max(0, [math]::Min(255, [int]$g)), [math]::Max(0, [math]::Min(255, [int]$b)))
}
function Px($bmp, $x, $y, $c) {
    $x = [int]$x; $y = [int]$y
    if ($x -ge 0 -and $x -lt $bmp.Width -and $y -ge 0 -and $y -lt $bmp.Height) { $bmp.SetPixel($x, $y, $c) }
}
function Rect($bmp, $x0, $y0, $x1, $y1, $c) {
    for ($y = $y0; $y -le $y1; $y++) { for ($x = $x0; $x -le $x1; $x++) { Px $bmp $x $y $c } }
}
function Ell($bmp, $cx, $cy, $rx, $ry, $c) {
    for ($y = [int]($cy - $ry); $y -le [int]($cy + $ry); $y++) {
        for ($x = [int]($cx - $rx); $x -le [int]($cx + $rx); $x++) {
            $dx = ($x - $cx) / [double]$rx
            $dy = ($y - $cy) / [double]$ry
            if (($dx * $dx) + ($dy * $dy) -le 1.0) { Px $bmp $x $y $c }
        }
    }
}

# ---------------------------------------------------------------- HEROE CENITAL
$FW = 48; $FH = 48; $CX = 24; $FEET = 43
$SKIN = C 235 224 212; $SKIN2 = C 180 165 160
$HAIR = C 28 32 54; $HAIR2 = C 18 20 36
$TUNIC = C 36 42 66; $TUNIC2 = C 52 62 98; $BELT = C 20 22 36
$BOOT = C 20 22 34; $CAPE = C 38 196 186
$STEEL = C 96 246 232; $STEEL2 = C 200 255 250; $GOLD = C 54 190 180
$DARK = C 12 14 24; $WHITE = C 240 255 252; $SLASH = C 130 250 240

function Draw-Hero($dir, $phase, $mode) {
    $bmp = New-Object System.Drawing.Bitmap $FW, $FH
    $bob = 0
    if ($phase -eq 1 -or $phase -eq 3) { $bob = -1 }

    # Capa / bufanda cian por detras
    if ($dir -eq 'up') {
        Rect $bmp 14 22 33 41 $CAPE
        Rect $bmp 15 39 32 42 $STEEL
    } elseif ($dir -eq 'down') {
        Rect $bmp 11 26 15 39 $CAPE
        Rect $bmp 32 26 36 39 $CAPE
    } else {
        Rect $bmp 9 24 15 40 $CAPE
        Rect $bmp 9 38 15 41 $STEEL
    }

    # Piernas
    if ($dir -eq 'side') {
        $o = 1
        if ($phase -eq 1) { $o = 3 } elseif ($phase -eq 3) { $o = -1 }
        Rect $bmp 20 35 23 43 $BOOT
        Rect $bmp (25 + $o) 35 (28 + $o) 43 $BOOT
    } else {
        $o = 0
        if ($phase -eq 1) { $o = -1 } elseif ($phase -eq 3) { $o = 1 }
        Rect $bmp 18 35 (21 + $o) 43 $BOOT
        Rect $bmp (26 - $o) 35 29 43 $BOOT
    }

    # Cuerpo
    Ell $bmp $CX (30 + $bob) 10 9 $TUNIC
    Rect $bmp 17 (32 + $bob) 31 (34 + $bob) $BELT
    Ell $bmp $CX (28 + $bob) 7 6 $TUNIC2

    # Brazos
    if ($dir -eq 'side') {
        Rect $bmp 29 (25 + $bob) 33 (31 + $bob) $SKIN
        Rect $bmp 29 (25 + $bob) 33 (27 + $bob) $TUNIC
    } else {
        $swing = 0
        if ($phase -eq 1) { $swing = -1 } elseif ($phase -eq 3) { $swing = 1 }
        Rect $bmp 13 (25 + $bob + $swing) 16 (31 + $bob + $swing) $SKIN
        Rect $bmp 32 (25 + $bob - $swing) 35 (31 + $bob - $swing) $SKIN
    }

    # Cabeza
    if ($dir -eq 'up') {
        Ell $bmp $CX (16 + $bob) 9 9 $HAIR
        Ell $bmp $CX (18 + $bob) 7 6 $HAIR2
    } else {
        Ell $bmp $CX (16 + $bob) 9 9 $SKIN
        Ell $bmp $CX (13 + $bob) 9 6 $HAIR
        Rect $bmp 15 (12 + $bob) 17 (21 + $bob) $HAIR
        Rect $bmp 31 (12 + $bob) 33 (21 + $bob) $HAIR
        Px $bmp 22 (7 + $bob) $HAIR; Px $bmp 26 (7 + $bob) $HAIR
        if ($dir -eq 'side') {
            Rect $bmp 15 (14 + $bob) 23 (21 + $bob) $HAIR
            Rect $bmp 27 (17 + $bob) 29 (19 + $bob) $DARK
            Px $bmp 27 (17 + $bob) $WHITE
            Rect $bmp 28 (21 + $bob) 30 (22 + $bob) $SKIN2
        } else {
            Rect $bmp 19 (17 + $bob) 21 (19 + $bob) $DARK
            Rect $bmp 27 (17 + $bob) 29 (19 + $bob) $DARK
            Px $bmp 19 (17 + $bob) $WHITE
            Px $bmp 27 (17 + $bob) $WHITE
            Rect $bmp 23 (21 + $bob) 25 (22 + $bob) $SKIN2
        }
    }

    # Espada y ataque
    if ($mode -eq 'atk') {
        # Arco de golpe
        $a0 = 35; $a1 = 145
        if ($dir -eq 'up') { $a0 = 215; $a1 = 325 }
        if ($dir -eq 'side') { $a0 = -55; $a1 = 55 }
        for ($i = 0; $i -le 24; $i++) {
            $ang = ($a0 + ($a1 - $a0) * $i / 24.0) * [math]::PI / 180.0
            $x = $CX + [math]::Cos($ang) * 17
            $y = (24 + $bob) + [math]::Sin($ang) * 17
            Px $bmp $x $y $WHITE
            Px $bmp ($x + 1) $y $SLASH
            Px $bmp $x ($y + 1) $SLASH
        }
        # Espada extendida
        if ($dir -eq 'up') { Rect $bmp 23 2 25 11 $STEEL; Rect $bmp 22 11 26 13 $GOLD }
        elseif ($dir -eq 'side') { Rect $bmp 37 22 46 24 $STEEL; Rect $bmp 35 21 37 25 $GOLD }
        else { Rect $bmp 23 36 25 46 $STEEL; Rect $bmp 22 34 26 36 $GOLD }
    } else {
        if ($dir -eq 'side') {
            Rect $bmp 35 20 36 34 $STEEL
            Rect $bmp 34 33 38 35 $GOLD
        } else {
            Rect $bmp 35 18 36 33 $STEEL
            Rect $bmp 34 32 38 34 $GOLD
        }
    }
    return $bmp
}

function Save-HeroSheet($dir, $file) {
    $modes = @(
        @{Phase=0; Mode='idle'},
        @{Phase=1; Mode='walk'}, @{Phase=2; Mode='walk'}, @{Phase=3; Mode='walk'}, @{Phase=0; Mode='walk'},
        @{Phase=0; Mode='atk'}, @{Phase=0; Mode='atk'}
    )
    $sheet = New-Object System.Drawing.Bitmap ($FW * $modes.Count), $FH
    for ($i = 0; $i -lt $modes.Count; $i++) {
        $frame = Draw-Hero $dir $modes[$i].Phase $modes[$i].Mode
        for ($y = 0; $y -lt $FH; $y++) {
            for ($x = 0; $x -lt $FW; $x++) {
                $c = $frame.GetPixel($x, $y)
                if ($c.A -gt 0) { $sheet.SetPixel(($i * $FW) + $x, $y, $c) }
            }
        }
        $frame.Dispose()
    }
    $sheet.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
    $sheet.Dispose()
    Write-Output ("OK " + $file)
}

Save-HeroSheet 'down' (Join-Path $heroDir 'down.png')
Save-HeroSheet 'up' (Join-Path $heroDir 'up.png')
Save-HeroSheet 'side' (Join-Path $heroDir 'side.png')

# ---------------------------------------------------------------- MAGO
$PURPLE = C 38 30 66; $PURPLE2 = C 66 52 108; $PURPLE3 = C 22 16 40
$CYAN = C 255 90 230; $WOOD = C 70 48 40; $FACED = C 10 8 16

function Draw-Mage($phase, $mode) {
    $bmp = New-Object System.Drawing.Bitmap 48, 48
    $bob = 0
    if ($phase -eq 1 -or $phase -eq 3) { $bob = -1 }
    if ($mode -eq 'hit') { $bob = 1 }
    $dead = $mode -eq 'dead'

    if ($dead) {
        Ell $bmp 24 42 17 4 $PURPLE3
        Ell $bmp 24 41 12 3 $PURPLE
        Px $bmp 18 41 $CYAN; Px $bmp 30 41 $CYAN
        return $bmp
    }

    # Manto
    Rect $bmp 12 (23 + $bob) 36 43 $PURPLE
    Ell $bmp 24 (27 + $bob) 12 10 $PURPLE
    Rect $bmp 12 (40 + $bob) 36 43 $PURPLE3
    Ell $bmp 24 (28 + $bob) 8 7 $PURPLE2

    # Capucha y cara
    Ell $bmp 24 (15 + $bob) 10 10 $PURPLE
    Ell $bmp 24 (17 + $bob) 6 6 $FACED
    Rect $bmp 20 (15 + $bob) 21 (17 + $bob) $CYAN
    Rect $bmp 27 (15 + $bob) 28 (17 + $bob) $CYAN
    Px $bmp 24 (10 + $bob) $PURPLE3

    # Baston
    $staffX = 38
    $orbY = 12
    if ($mode -eq 'attack') { $orbY = 7; $bob = -2 }
    Rect $bmp $staffX (10 + $bob) ($staffX + 2) 43 $WOOD
    Ell $bmp ($staffX + 1) $orbY 4 4 $PURPLE3
    Ell $bmp ($staffX + 1) $orbY 3 3 $CYAN
    Px $bmp ($staffX + 1) ($orbY - 1) $WHITE
    if ($mode -eq 'attack') {
        Ell $bmp ($staffX + 1) $orbY 6 6 (C 255 90 230 70)
    }
    return $bmp
}

function Save-MageSheet($frames, $file) {
    $sheet = New-Object System.Drawing.Bitmap (48 * $frames.Count), 48
    for ($i = 0; $i -lt $frames.Count; $i++) {
        $frame = Draw-Mage $frames[$i].Phase $frames[$i].Mode
        for ($y = 0; $y -lt 48; $y++) {
            for ($x = 0; $x -lt 48; $x++) {
                $c = $frame.GetPixel($x, $y)
                if ($c.A -gt 0) { $sheet.SetPixel(($i * 48) + $x, $y, $c) }
            }
        }
        $frame.Dispose()
    }
    $sheet.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
    $sheet.Dispose()
    Write-Output ("OK " + $file)
}

$idleF = @(@{Phase=0;Mode='idle'},@{Phase=1;Mode='idle'},@{Phase=2;Mode='idle'},@{Phase=3;Mode='idle'},@{Phase=0;Mode='idle'},@{Phase=2;Mode='idle'})
Save-MageSheet $idleF (Join-Path $mageDir 'idle.png')
$attackF = @(@{Phase=0;Mode='attack'},@{Phase=0;Mode='attack'},@{Phase=0;Mode='attack'})
Save-MageSheet $attackF (Join-Path $mageDir 'attack.png')
$hitF = @(@{Phase=0;Mode='hit'},@{Phase=1;Mode='hit'})
Save-MageSheet $hitF (Join-Path $mageDir 'hit.png')
$deadF = @(@{Phase=0;Mode='dead'},@{Phase=0;Mode='dead'},@{Phase=0;Mode='dead'},@{Phase=0;Mode='dead'})
Save-MageSheet $deadF (Join-Path $mageDir 'dead.png')

# ---------------------------------------------------------------- SUELO
function Save-Floor($file) {
    $W = 128; $H = 128
    $bmp = New-Object System.Drawing.Bitmap $W, $H
    $rand = New-Object System.Random 11
    for ($y = 0; $y -lt $H; $y++) {
        for ($x = 0; $x -lt $W; $x++) {
            $tx = [int][math]::Floor($x / 32); $ty = [int][math]::Floor($y / 32)
            $edgeX = ($x % 32); $edgeY = ($y % 32)
            $base = 44 + (($tx * 7 + $ty * 5) % 7)
            $c = C $base ($base - 4) ($base + 8)
            if ($edgeX -lt 2 -or $edgeY -lt 2) { $c = C 24 21 30 }
            elseif ($edgeX -eq 30 -or $edgeY -eq 30) { $c = C 58 52 66 }
            $bmp.SetPixel($x, $y, $c)
        }
    }
    for ($i = 0; $i -lt 40; $i++) {
        $x = $rand.Next(4, 124); $y = $rand.Next(4, 124)
        $bmp.SetPixel($x, $y, (C 34 30 42))
    }
    $bmp.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Output ("OK " + $file)
}
Save-Floor (Join-Path $floorDir 'floor_stone.png')

# ---------------------------------------------------------------- PROYECTILES
function Save-Shuriken($file) {
    $bmp = New-Object System.Drawing.Bitmap 16, 16
    $core = C 238 255 252; $bright = C 110 250 238; $mid = C 40 180 175; $dark = C 16 80 90
    for ($i = 0; $i -lt 16; $i++) {
        Px $bmp 8 $i $bright; Px $bmp $i 8 $bright
        if ($i -ge 1 -and $i -le 14) {
            Px $bmp $i $i $mid; Px $bmp (15 - $i) $i $mid
        }
    }
    Px $bmp 8 0 $dark; Px $bmp 8 15 $dark; Px $bmp 0 8 $dark; Px $bmp 15 8 $dark
    Ell $bmp 8 8 3 3 $bright
    Ell $bmp 8 8 1.4 1.4 $core
    Px $bmp 7 7 $core; Px $bmp 8 7 $core; Px $bmp 7 8 $core; Px $bmp 8 8 $core
    $bmp.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Output ("OK " + $file)
}
Save-Shuriken (Join-Path $projDir 'shuriken.png')

function Save-Orb($file) {
    $bmp = New-Object System.Drawing.Bitmap 12, 12
    for ($y = 0; $y -lt 12; $y++) {
        for ($x = 0; $x -lt 12; $x++) {
            $d = [math]::Abs($x - 5.5) + [math]::Abs($y - 5.5)
            $c = $null
            if ($d -le 1.6) { $c = C 255 255 255 }
            elseif ($d -le 3.2) { $c = C 255 175 246 }
            elseif ($d -le 4.6) { $c = C 236 70 222 }
            elseif ($d -le 5.6) { $c = C 124 30 144 }
            if ($null -ne $c) { $bmp.SetPixel($x, $y, $c) }
        }
    }
    $bmp.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Output ("OK " + $file)
}
Save-Orb (Join-Path $projDir 'orb.png')

# Orbes de colores para los ataques de los nuevos jefes.
function Save-OrbColor($file, $r1, $g1, $b1, $r2, $g2, $b2, $r3, $g3, $b3, $r4, $g4, $b4) {
    $bmp = New-Object System.Drawing.Bitmap 12, 12
    $cLight = C $r1 $g1 $b1; $cMain = C $r2 $g2 $b2; $cDark = C $r3 $g3 $b3; $cCore = C $r4 $g4 $b4
    for ($y = 0; $y -lt 12; $y++) {
        for ($x = 0; $x -lt 12; $x++) {
            $d = [math]::Abs($x - 5.5) + [math]::Abs($y - 5.5)
            $c = $null
            if ($d -le 1.6) { $c = $cCore }
            elseif ($d -le 3.2) { $c = $cLight }
            elseif ($d -le 4.6) { $c = $cMain }
            elseif ($d -le 5.6) { $c = $cDark }
            if ($null -ne $c) { $bmp.SetPixel($x, $y, $c) }
        }
    }
    $bmp.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Output ("OK " + $file)
}
Save-OrbColor (Join-Path $projDir 'orb_violet.png') 220 186 255 156 86 255 72 28 140 255 255 255
Save-OrbColor (Join-Path $projDir 'orb_green.png') 178 255 158 62 226 96 16 104 40 242 255 242
Save-OrbColor (Join-Path $projDir 'orb_blue.png') 184 236 255 76 164 255 26 64 144 255 255 255
Save-OrbColor (Join-Path $projDir 'orb_fire.png') 255 220 130 255 122 32 140 34 10 255 252 225

Write-Output 'TOPDOWN ASSETS OK'
