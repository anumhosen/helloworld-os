$ErrorActionPreference = 'Stop'

$toolDir = 'C:\Program Files\mingw64\bin'
$gcc = Join-Path $toolDir 'gcc.exe'
$nasm = Join-Path $toolDir 'nasm.exe'
if (-not (Test-Path $gcc)) { throw "MinGW GCC not found: $gcc" }
if (-not (Test-Path $nasm)) { throw "NASM not found: $nasm" }

Set-Location $PSScriptRoot

& $gcc -m16 -Os -ffreestanding -fno-pic -fno-pie -fno-stack-protector -fno-builtin -S main.c -o main.s
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

& $nasm -f bin main.asm -o keyboard-os.img
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$image = [System.IO.File]::ReadAllBytes((Join-Path $PSScriptRoot 'keyboard-os.img'))
if ($image.Length -ne 512 -or $image[510] -ne 0x55 -or $image[511] -ne 0xAA) {
    throw 'The output is not a valid 512-byte boot sector.'
}

Get-Item main.c, main.s, main.asm, keyboard-os.img | Select-Object Name, Length
