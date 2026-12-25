$ErrorActionPreference = 'Stop'

$toolDir = 'C:\Program Files\mingw64\bin'
$gcc = Join-Path $toolDir 'gcc.exe'
$nasm = Join-Path $toolDir 'nasm.exe'

if (-not (Test-Path $gcc)) { throw "MinGW GCC not found: $gcc" }
if (-not (Test-Path $nasm)) { throw "NASM not found: $nasm" }

Set-Location $PSScriptRoot

& $gcc -m16 -Os -ffreestanding -fno-pic -fno-pie -fno-stack-protector -fno-builtin -S main.c -o main.s
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

& $nasm -f bin main.asm -o helloworld.img
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Get-Item main.c, main.s, main.asm, helloworld.img |
    Select-Object Name, Length
