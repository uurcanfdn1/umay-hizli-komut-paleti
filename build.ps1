$ErrorActionPreference = 'Stop'

$project = Split-Path -Parent $MyInvocation.MyCommand.Path
$drive = @('R','S','T','V','W') | Where-Object { -not (Test-Path "${_}:\") } | Select-Object -First 1
if (-not $drive) { throw 'Gecici derleme icin uygun surucu harfi bulunamadi.' }

$vswhere = 'C:\Program Files (x86)\Microsoft Visual Studio\Installer\vswhere.exe'
if (-not (Test-Path $vswhere)) { throw 'Visual Studio C++ Build Tools kurulu olmali.' }
$vs = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
if (-not $vs) { throw 'Visual Studio C++ derleyicisi bulunamadi.' }
$vcvars = Join-Path $vs 'VC\Auxiliary\Build\vcvars64.bat'
if (-not (Test-Path $vcvars)) { throw 'vcvars64.bat bulunamadi.' }

& subst.exe "${drive}:" $project
if ($LASTEXITCODE -ne 0) { throw 'Sanal derleme surucusu olusturulamadi.' }
try {
    $command = 'call "' + $vcvars + '" >nul && cd /d ' + $drive + ':\ && cargo +stable-x86_64-pc-windows-msvc build --release --target-dir ' + $drive + ':\target-msvc'
    & cmd.exe /c $command
    if ($LASTEXITCODE -ne 0) { throw 'Release derlemesi basarisiz oldu.' }
    $compiled = "${drive}:\target-msvc\release\hizli-komut-paleti.exe"
    if (-not (Test-Path $compiled)) { throw 'Derlenen EXE bulunamadi.' }
    Copy-Item -LiteralPath $compiled -Destination (Join-Path $project 'HizliKomutPaleti.exe') -Force
    Write-Host "Tamamlandi: $(Join-Path $project 'HizliKomutPaleti.exe')"
}
finally {
    & subst.exe "${drive}:" /D
}
