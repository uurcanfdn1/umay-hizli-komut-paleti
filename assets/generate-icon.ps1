# Uygulamaya ait özgün ikon. Harici resim dosyası veya ikon paketi gerekmez.
# Windows PowerShell 5.1 / System.Drawing: PNG + çok çözünürlüklü ICO üretir.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$assets = Split-Path -Parent $MyInvocation.MyCommand.Path
$size = 768
$bitmap = New-Object System.Drawing.Bitmap($size, $size, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb))
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$graphics.ScaleTransform($size / 512.0, $size / 512.0)

function Rounded-Rectangle([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $path.AddArc($x, $y, $d, $d, 180, 90)
    $path.AddArc(($x+$w-$d), $y, $d, $d, 270, 90)
    $path.AddArc(($x+$w-$d), ($y+$h-$d), $d, $d, 0, 90)
    $path.AddArc($x, ($y+$h-$d), $d, $d, 90, 90)
    $path.CloseFigure()
    return $path
}

try {
    $tile = Rounded-Rectangle 15 15 482 482 109
    $bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.PointF(0,0)),
        (New-Object System.Drawing.PointF(512,512)),
        ([System.Drawing.Color]::FromArgb(255,21,28,48)),
        ([System.Drawing.Color]::FromArgb(255,11,13,28))
    )
    $graphics.FillPath($bg, $tile)
    $graphics.SetClip($tile)

    # İnce renkli yüzey ışığı. Ortadaki komut işaretini boğmayacak kadar hafif.
    $glow = New-Object System.Drawing.Drawing2D.PathGradientBrush((Rounded-Rectangle -80 -170 450 420 150))
    $glow.CenterColor = [System.Drawing.Color]::FromArgb(75,52,115,237)
    $glow.SurroundColors = @([System.Drawing.Color]::FromArgb(0,52,115,237))
    $graphics.FillRectangle($glow, 0, 0, 410, 280)

    # Komut paleti simgesi: büyük keskin chevron ve terminal imleci.
    $strokeShadow = New-Object System.Drawing.Pen(([System.Drawing.Color]::FromArgb(110,8,11,25)), 37)
    $strokeShadow.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $strokeShadow.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $strokeShadow.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $graphics.DrawLines($strokeShadow, [System.Drawing.PointF[]]@(
        (New-Object System.Drawing.PointF(145,183)),
        (New-Object System.Drawing.PointF(236,256)),
        (New-Object System.Drawing.PointF(145,329))
    ))

    $chevron = New-Object System.Drawing.Pen(([System.Drawing.Color]::FromArgb(255,109,174,255)), 32)
    $chevron.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $chevron.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $chevron.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $graphics.DrawLines($chevron, [System.Drawing.PointF[]]@(
        (New-Object System.Drawing.PointF(145,183)),
        (New-Object System.Drawing.PointF(236,256)),
        (New-Object System.Drawing.PointF(145,329))
    ))

    $cursorShadow = New-Object System.Drawing.Pen(([System.Drawing.Color]::FromArgb(100,8,11,25)), 38)
    $cursorShadow.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $cursorShadow.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $graphics.DrawLine($cursorShadow, 279, 329, 372, 329)
    $cursor = New-Object System.Drawing.Pen(([System.Drawing.Color]::FromArgb(255,185,159,255)), 32)
    $cursor.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $cursor.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $graphics.DrawLine($cursor, 279, 329, 372, 329)
    $graphics.ResetClip()
    $tileBorder = New-Object System.Drawing.Pen(([System.Drawing.Color]::FromArgb(120,114,124,163)), 3)
    $graphics.DrawPath($tileBorder, $tile)

    $sizes = @(16,24,32,48,64,128,256)
    $bytes = New-Object 'System.Collections.Generic.List[byte[]]'
    foreach ($n in $sizes) {
        $small = New-Object System.Drawing.Bitmap($n, $n, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb))
        $draw = [System.Drawing.Graphics]::FromImage($small)
        $draw.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
        $draw.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $draw.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
        $draw.DrawImage($bitmap, 0, 0, $n, $n)
        $draw.Dispose()
        $stream = New-Object System.IO.MemoryStream
        $small.Save($stream, [System.Drawing.Imaging.ImageFormat]::Png)
        $bytes.Add($stream.ToArray())
        if ($n -eq 256) { [System.IO.File]::WriteAllBytes((Join-Path $assets 'launcher.png'), $stream.ToArray()) }
        $stream.Dispose()
        $small.Dispose()
    }

    $out = [System.IO.File]::Create((Join-Path $assets 'launcher.ico'))
    try {
        $writer = New-Object System.IO.BinaryWriter($out)
        $writer.Write([uint16]0)
        $writer.Write([uint16]1)
        $writer.Write([uint16]$sizes.Count)
        $offset = 6 + 16 * $sizes.Count
        for ($i = 0; $i -lt $sizes.Count; $i++) {
            $n = $sizes[$i]
            $writer.Write([byte]($n % 256))
            $writer.Write([byte]($n % 256))
            $writer.Write([byte]0)
            $writer.Write([byte]0)
            $writer.Write([uint16]1)
            $writer.Write([uint16]32)
            $writer.Write([uint32]$bytes[$i].Length)
            $writer.Write([uint32]$offset)
            $offset += $bytes[$i].Length
        }
        foreach ($blob in $bytes) { $writer.Write([byte[]]$blob) }
        $writer.Flush()
    } finally { $out.Dispose() }
} finally {
    foreach ($item in @($tileBorder,$cursor,$cursorShadow,$chevron,$strokeShadow,$glow,$bg,$tile,$graphics,$bitmap)) {
        if ($null -ne $item) { $item.Dispose() }
    }
}
Write-Host "Icon assets: $assets\launcher.ico and launcher.png"
