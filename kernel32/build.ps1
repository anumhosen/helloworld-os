$ErrorActionPreference = 'Stop'

$toolDir = 'C:\Program Files\mingw64\bin'
$nasm = 'C:\Program Files\mingw64\bin\nasm.exe'
$clang = Join-Path $toolDir 'clang.exe'
$linker = Join-Path $toolDir 'ld.lld.exe'
$objcopy = Join-Path $toolDir 'llvm-objcopy.exe'

foreach ($tool in @($nasm, $clang, $linker, $objcopy)) {
    if (-not (Test-Path $tool)) { throw "Required build tool not found: $tool" }
}

Set-Location $PSScriptRoot
$buildDir = Join-Path $PSScriptRoot 'build'
New-Item -ItemType Directory -Force -Path $buildDir | Out-Null

$commonFlags = @(
    '--target=i386-unknown-none-elf',
    '-ffreestanding',
    '-fno-builtin',
    '-fno-stack-protector',
    '-fno-pic',
    '-fno-pie',
    '-fno-asynchronous-unwind-tables',
    '-fno-unwind-tables',
    '-mno-sse',
    '-mno-mmx',
    '-O2',
    '-Wall',
    '-Wextra',
    '-Iinclude',
    '-c'
)

$cSources = @(
    @{ Source = 'kernel\kernel.c'; Object = 'kernel.o' },
    @{ Source = 'kernel\shell.c'; Object = 'shell.o' },
    @{ Source = 'arch\x86\idt.c'; Object = 'idt.o' },
    @{ Source = 'arch\x86\pic.c'; Object = 'pic.o' },
    @{ Source = 'drivers\screen\vga.c'; Object = 'vga.o' },
    @{ Source = 'drivers\timer\pit.c'; Object = 'pit.o' },
    @{ Source = 'drivers\keyboard\keyboard.c'; Object = 'keyboard.o' },
    @{ Source = 'drivers\terminal\terminal.c'; Object = 'terminal.o' }
)

foreach ($source in $cSources) {
    $objectPath = Join-Path $buildDir $source.Object
    & $clang @commonFlags $source.Source '-o' $objectPath
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

& $nasm -f elf32 'kernel\entry.asm' '-o' (Join-Path $buildDir 'entry.o')
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

& $nasm -f elf32 'arch\x86\isr.asm' '-o' (Join-Path $buildDir 'isr.o')
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$elfPath = Join-Path $buildDir 'kernel.elf'
& $linker '-m' 'elf_i386' '-T' 'kernel\linker.ld' '--nostdlib' '-o' $elfPath `
    (Join-Path $buildDir 'entry.o') `
    (Join-Path $buildDir 'isr.o') `
    (Join-Path $buildDir 'kernel.o') `
    (Join-Path $buildDir 'shell.o') `
    (Join-Path $buildDir 'idt.o') `
    (Join-Path $buildDir 'pic.o') `
    (Join-Path $buildDir 'vga.o') `
    (Join-Path $buildDir 'pit.o') `
    (Join-Path $buildDir 'keyboard.o') `
    (Join-Path $buildDir 'terminal.o')
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$kernelPath = Join-Path $buildDir 'kernel.bin'
& $objcopy '-O' 'binary' $elfPath $kernelPath
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

& $nasm -f bin 'boot\stage1.asm' '-o' (Join-Path $buildDir 'stage1.bin')
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$sectorSize = 512
$loadSectors = 15
$boot = [System.IO.File]::ReadAllBytes((Join-Path $buildDir 'stage1.bin'))
$kernel = [System.IO.File]::ReadAllBytes($kernelPath)

if ($boot.Length -ne $sectorSize -or $boot[510] -ne 0x55 -or $boot[511] -ne 0xAA) {
    throw 'Stage 1 must be a 512-byte boot sector ending in 55 AA.'
}
if ($kernel.Length -eq 0 -or $kernel.Length -gt ($sectorSize * $loadSectors)) {
    throw "Kernel size must be between 1 and $($sectorSize * $loadSectors) bytes."
}

$image = New-Object byte[] ($sectorSize * (1 + $loadSectors))
[Array]::Copy($boot, 0, $image, 0, $boot.Length)
[Array]::Copy($kernel, 0, $image, $boot.Length, $kernel.Length)
$imagePath = Join-Path $PSScriptRoot 'kernel32.img'
[System.IO.File]::WriteAllBytes($imagePath, $image)

Get-Item $kernelPath, $elfPath, $imagePath | Select-Object Name, Length
