# Builds SerenityStudio.exe: Serenity Studio for Windows.
#
# Needs only Zig (https://ziglang.org), used as the C compiler.
#   src/          Studio itself (studio.c) and the openHorizon host (ohhost.c)
#   serenity/     the Serenity language
#   openhorizon/  the parts of openHorizon that Run uses: its desktop, RAM
#                 disk and library (from github.com/NumberizeGaming/openHorizon)
#   src/serenity-runtime.hzapp is the HorizonOS app that "Export app" fills in.
#
# Usage:  .\build.ps1 -Zig C:\path\zig.exe [-OutDir folder]
param([string]$Zig = "zig", [string]$OutDir = ".")
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
New-Item -ItemType Directory -Force build | Out-Null
$rt = (Resolve-Path "src/serenity-runtime.hzapp").Path -replace '\\', '/'
Set-Content build/runtime.c -Encoding ascii -Value ("__asm__(`".section .rdata,\`"dr\`"\n.balign 16\n.globl _g_ser_runtime\n_g_ser_runtime:\n.incbin \`"$rt\`"\n.globl _g_ser_runtime_end\n_g_ser_runtime_end:\n.text`");")
$flags = @("-target", "x86-windows-gnu", "-O2", "-Wall", "-Wno-unused-function", "-fno-sanitize=all", "-fno-builtin")
$hosted = $flags + @("-DOH_HOSTED", "-ffreestanding", "-Iopenhorizon/kernel", "-Iopenhorizon/shell", "-Iserenity")
$objs = @()
function Cc([string[]]$a, [string]$src, [string]$obj) {
    $ErrorActionPreference = "Continue"
    & $Zig cc @a -c $src -o $obj 2>&1 | ForEach-Object { Write-Host "$_" }
    if ($LASTEXITCODE -ne 0) { throw "$src failed" }
    $script:objs += $obj
}
Cc $hosted "openhorizon/kernel/lib.c" "build/lib.o"
Cc $hosted "openhorizon/kernel/fs.c" "build/fs.o"
Cc $hosted "openhorizon/shell/gui.c" "build/gui.o"
Cc $hosted "serenity/serenity.c" "build/serenity.o"
Cc $hosted "src/ohhost.c" "build/ohhost.o"
Cc ($flags + @("-Iserenity", "-Isrc")) "src/studio.c" "build/studio.o"
Cc $flags "build/runtime.c" "build/runtime.o"
$ErrorActionPreference = "Continue"
Push-Location src; & $Zig rc /fo ../build/studio.res studio.rc 2>&1 | ForEach-Object { Write-Host "$_" }; $rc = $LASTEXITCODE; Pop-Location
if ($rc -eq 0) { $objs += "build/studio.res" }
& $Zig cc -target x86-windows-gnu -O2 -o (Join-Path $OutDir "SerenityStudio.exe") @objs "-Wl,--subsystem,windows" -luser32 -lgdi32 -lcomdlg32 -lkernel32 2>&1 | ForEach-Object { Write-Host "$_" }
if ($LASTEXITCODE -ne 0) { throw "link failed" }
Write-Host ("SerenityStudio.exe: {0} KB" -f [math]::Round((Get-Item (Join-Path $OutDir "SerenityStudio.exe")).Length / 1024))
