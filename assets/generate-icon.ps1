# Hızlı Komut Paleti · klasik ve minimal >_ ikonu.
# Şeffaf arka plan, tek renk, 16–256 px çok çözünürlüklü ICO.
# Eski parlak/gradyanlı ikon üreticisinin yerine kullanılır.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$assets = Split-Path -Parent $MyInvocation.MyCommand.Path
$size = 1024
$bitmap = New-Object System.Drawing.Bitmap($size, $size, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb))
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$graphics.Clear([System.Drawing.Color]::Transparent)
$graphics.ScaleTransform(4.0, 4.0)

$blue = [System.Drawing.Color]::FromArgb(255,69,133,207)
$pen = New-Object System.Drawing.Pen($blue, 22)
$pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
$pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
$samples = @(16,24,32,48,64,128,256)
$encoded = New-Object 'System.Collections.Generic.List[byte[]]'

try {
    $points = [System.Drawing.PointF[]]@(
        (New-Object System.Drawing.PointF(71,82)),
        (New-Object System.Drawing.PointF(124,128)),
        (New-Object System.Drawing.PointF(71,174))
    )
    $graphics.DrawLines($pen, $points)
    $graphics.DrawLine($pen, 151,174,199,174)

    foreach($n in $samples) {
        $small = New-Object System.Drawing.Bitmap($n, $n, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb))
        $g = [System.Drawing.Graphics]::FromImage($small)
        $stream = New-Object System.IO.MemoryStream
        try {
            $g.Clear([System.Drawing.Color]::Transparent)
            $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
            $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
            $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
            $g.DrawImage($bitmap,0,0,$n,$n)
            $small.Save($stream,[System.Drawing.Imaging.ImageFormat]::Png)
            $blob=$stream.ToArray()
            $encoded.Add($blob)
            if($n -eq 256){[System.IO.File]::WriteAllBytes((Join-Path $assets 'launcher.png'),$blob)}
        } finally {
            $stream.Dispose()
            $g.Dispose()
            $small.Dispose()
        }
    }
    $out=[System.IO.File]::Create((Join-Path $assets 'launcher.ico'))
    try {
        $writer=New-Object System.IO.BinaryWriter($out)
        $writer.Write([uint16]0)
        $writer.Write([uint16]1)
        $writer.Write([uint16]$samples.Count)
        $offset=6+16*$samples.Count
        for($i=0;$i -lt $samples.Count;$i++) {
            $n=$samples[$i]
            $writer.Write([byte]($n%256))
            $writer.Write([byte]($n%256))
            $writer.Write([byte]0)
            $writer.Write([byte]0)
            $writer.Write([uint16]1)
            $writer.Write([uint16]32)
            $writer.Write([uint32]$encoded[$i].Length)
            $writer.Write([uint32]$offset)
            $offset+=$encoded[$i].Length
        }
        foreach($blob in $encoded){$writer.Write([byte[]]$blob)}
        $writer.Flush()
    } finally {$out.Dispose()}
} finally {
    $pen.Dispose()
    $graphics.Dispose()
    $bitmap.Dispose()
}
Write-Host "Minimal icon generated: $assets\launcher.ico and launcher.png"