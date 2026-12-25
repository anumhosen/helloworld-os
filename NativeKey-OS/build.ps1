$ErrorActionPreference = 'Stop'

$nasm = 'C:\Program Files\mingw64\bin\nasm.exe'
if (-not (Test-Path $nasm)) { throw "NASM not found: $nasm" }

Set-Location $PSScriptRoot

& $nasm -f bin boot.asm -o boot.bin
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

& $nasm -f bin kernel.asm -o kernel.bin
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$sectorSize = 512
$stage2Sectors = 8
$boot = [System.IO.File]::ReadAllBytes((Join-Path $PSScriptRoot 'boot.bin'))
$kernel = [System.IO.File]::ReadAllBytes((Join-Path $PSScriptRoot 'kernel.bin'))

if ($boot.Length -ne $sectorSize -or $boot[510] -ne 0x55 -or $boot[511] -ne 0xAA) {
    throw 'The boot sector must be 512 bytes and end with the 55 AA signature.'
}
if ($kernel.Length -gt ($sectorSize * $stage2Sectors)) {
    throw "Kernel is too large; maximum stage-two size is $($sectorSize * $stage2Sectors) bytes."
}

$image = New-Object byte[] ($sectorSize * (1 + $stage2Sectors))
[Array]::Copy($boot, 0, $image, 0, $boot.Length)
[Array]::Copy($kernel, 0, $image, $boot.Length, $kernel.Length)
[System.IO.File]::WriteAllBytes((Join-Path $PSScriptRoot 'NativeKey-OS.img'), $image)

Get-Item boot.bin, kernel.bin, NativeKey-OS.img | Select-Object Name, Length
