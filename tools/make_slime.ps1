# Genera las hojas del slime (idle, hit, dead) en assets/enemies/slime/.
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File tools\make_slime.ps1

Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
$outDir = Join-Path $root 'assets\enemies\slime'
New-Item -ItemType Directory -Path $outDir -Force | Out-Null

$FW = 48
$FH = 32
$CX = 24
$BOTTOM = 31

function C($r, $g, $b, $a = 255) {
    return [System.Drawing.Color]::FromArgb($a, [math]::Max(0, [math]::Min(255, [int]$r)), [math]::Max(0, [math]::Min(255, [int]$g)), [math]::Max(0, [math]::Min(255, [int]$b)))
}

function Inside-Blob($x, $y, $w, $h) {
    if ($y -gt $BOTTOM -or $y -lt ($BOTTOM - $h)) { return $false }
    $dx = ($x - $CX) / ($w / 2.0)
    $dy = ($y - $BOTTOM) / [double]$h
    return (($dx * $dx) + ($dy * $dy)) -le 1.0
}

function New-Sheet($file, $frames) {
    $bmp = New-Object System.Drawing.Bitmap ($FW * $frames.Count), $FH
    for ($i = 0; $i -lt $frames.Count; $i++) {
        $f = $frames[$i]
        $w = [double]$f.W
        $h = [double]$f.H
        $top = $BOTTOM - $h
        $dead = [bool]$f.Dead
        $squash = [bool]$f.Squash
        for ($y = 0; $y -lt $FH; $y++) {
            for ($x = 0; $x -lt $FW; $x++) {
                $gx = $i * $FW + $x
                if (-not (Inside-Blob $x $y $w $h)) { continue }

                $edge = $false
                foreach ($d in @(@(1,0),@(-1,0),@(0,1),@(0,-1))) {
                    if (-not (Inside-Blob ($x + $d[0]) ($y + $d[1]) $w $h)) { $edge = $true; break }
                }

                if ($edge) {
                    $bmp.SetPixel($gx, $y, (C 14 46 24))
                    continue
                }

                $t = 0.0
                if ($h -gt 0) { $t = ($y - $top) / $h }
                $r = 100 + 80 * (1.0 - $t)
                $g = 222 + 30 * (1.0 - $t)
                $b = 55 + 55 * (1.0 - $t)
                if ($dead) { $r -= 30; $g -= 70; $b -= 20 }

                # Brillo superior izquierdo
                $hx = $CX - $w * 0.22
                $hy = $top + $h * 0.32
                $hdx = ($x - $hx) / ($w * 0.22)
                $hdy = ($y - $hy) / ($h * 0.18)
                if (-not $dead -and (($hdx * $hdx) + ($hdy * $hdy)) -le 1.0) {
                    $bmp.SetPixel($gx, $y, (C 218 255 160))
                    continue
                }

                $bmp.SetPixel($gx, $y, (C $r $g $b))

                # Ojos
                if (-not $dead -and -not $squash) {
                    $eyeY = [int]($top + $h * 0.34)
                    foreach ($ex in @(($CX - 7), ($CX + 3))) {
                        for ($ey = 0; $ey -lt 5; $ey++) {
                            for ($exx = 0; $exx -lt 4; $exx++) {
                                $bmp.SetPixel($gx - $x + $ex + $exx, $eyeY + $ey, (C 250 255 120))
                            }
                        }
                        for ($ey = 1; $ey -lt 4; $ey++) {
                            for ($exx = 1; $exx -lt 3; $exx++) {
                                $bmp.SetPixel($gx - $x + $ex + $exx, $eyeY + $ey, (C 16 30 18))
                            }
                        }
                        $bmp.SetPixel($gx - $x + $ex + 1, $eyeY + 1, (C 255 255 255))
                    }
                    $mouthY = [int]($top + $h * 0.68)
                    $bmp.SetPixel($gx - $x + ($CX - 2), $mouthY, (C 18 44 22))
                    $bmp.SetPixel($gx - $x + ($CX - 1), $mouthY + 1, (C 18 44 22))
                    $bmp.SetPixel($gx - $x + $CX, $mouthY + 1, (C 18 44 22))
                    $bmp.SetPixel($gx - $x + ($CX + 1), $mouthY, (C 18 44 22))
                }
            }
        }
    }
    $bmp.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Output ("OK " + $file)
}

$idle = @(
    @{W=30;H=20}, @{W=32;H=17}, @{W=28;H=22}, @{W=30;H=19}, @{W=33;H=16}, @{W=31;H=19}
)
New-Sheet (Join-Path $outDir 'idle.png') $idle

$hit = @(
    @{W=36;H=10;Squash=$true}, @{W=38;H=7;Squash=$true}, @{W=35;H=9;Squash=$true}
)
New-Sheet (Join-Path $outDir 'hit.png') $hit

$dead = @(
    @{W=34;H=9;Dead=$true;Squash=$true},
    @{W=38;H=7;Dead=$true;Squash=$true},
    @{W=42;H=5;Dead=$true;Squash=$true},
    @{W=44;H=4;Dead=$true;Squash=$true},
    @{W=46;H=3;Dead=$true;Squash=$true},
    @{W=46;H=2;Dead=$true;Squash=$true}
)
New-Sheet (Join-Path $outDir 'dead.png') $dead

Write-Output 'SLIME OK'
