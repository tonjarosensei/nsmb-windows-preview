[CmdletBinding()]
param(
 [Parameter(Mandatory)][string]$RomPath, [Parameter(Mandatory)][string]$SourceZip,
 [Parameter(Mandatory)][string]$WorkDirectory, [Parameter(Mandatory)][string]$CompilerBin,
 [Parameter(Mandatory)][string]$NinjaExe, [Parameter(Mandatory)][string]$PythonExe,
 [Parameter(Mandatory)][string]$SdlRoot, [Parameter(Mandatory)][string]$TomlHeader,
 [ValidateRange(1,16)][int]$Jobs=4
)
$ErrorActionPreference='Stop'
function FilePath([string]$p) {
 $i=Get-Item -LiteralPath $p
 if($i -isnot [IO.FileInfo]) { throw "Expected a file: $p" }
 $i.FullName
}
function RequireHash([string]$p,[string]$expected) {
 $stream=[IO.File]::OpenRead($p)
 try {
   $hash=[Security.Cryptography.SHA256]::Create()
   try { $actual=([BitConverter]::ToString($hash.ComputeHash($stream))).Replace('-','') }
   finally { $hash.Dispose() }
 } finally { $stream.Dispose() }
 if($actual -cne $expected) { throw "Unexpected SHA-256 for $p" }
}
function Run([string]$exe,[string[]]$argsList) {
 & $exe @argsList
 if($LASTEXITCODE -ne 0) { throw "Native build step failed ($LASTEXITCODE): $exe" }
}
$RomPath=FilePath $RomPath
$SourceZip=FilePath $SourceZip
$NinjaExe=FilePath $NinjaExe
$PythonExe=FilePath $PythonExe
$TomlHeader=FilePath $TomlHeader
$CompilerBin=(Get-Item -LiteralPath $CompilerBin).FullName
$SdlRoot=(Get-Item -LiteralPath $SdlRoot).FullName
$cmake=FilePath (Join-Path $CompilerBin 'cmake.exe')
$gcc=FilePath (Join-Path $CompilerBin 'gcc.exe')
$gxx=FilePath (Join-Path $CompilerBin 'g++.exe')
$sdlDir=Join-Path $SdlRoot 'lib/cmake/SDL3'
$null=FilePath (Join-Path $sdlDir 'SDL3Config.cmake')
$sdlDll=FilePath (Join-Path $SdlRoot 'bin/SDL3.dll')
RequireHash $RomPath '9F67FEF1B4C73E966767F6153431ADA3751DC1B0DA2C70F386C14A5E3017F354'
RequireHash $SourceZip '73F9EC72A4953681CBB9785CB34CF4C71A33CD59F52EC69244B13727E3FB5015'
RequireHash $TomlHeader '6B5172AD4DD6519AEC67B919181FA7A38A2234131E5B2AFA232DFE444819783E'
$work=$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($WorkDirectory)
if(Test-Path -LiteralPath $work) { throw 'Choose a new build folder; existing work will not be overwritten.' }
Run $PythonExe @('-B','-c','import ndspy; assert ndspy.VERSION == (4,2,0), ndspy.VERSION')
Write-Host '[1/5] Extracting checksum-verified source'
Expand-Archive -LiteralPath $SourceZip -DestinationPath $work -ErrorAction Stop
$root=Join-Path $work 'newM-DS-recomp-d6199db8ff47dcb1889be00ca27c8b7dbd5ac2ed'
$framework=Join-Path $root 'ndsrecomp'
$compilerBuild=Join-Path $root 'build-banks'
$runnerBuild=Join-Path $root 'build-runner'
$gen=Join-Path $framework 'generated'
$gameBanks=Join-Path $root 'generated/recomp'
$oldPath=$env:PATH
try {
 $env:PATH="$CompilerBin;$env:SystemRoot\System32;$env:SystemRoot"
 $common=@('-G','Ninja',"-DCMAKE_MAKE_PROGRAM=$NinjaExe","-DCMAKE_C_COMPILER=$gcc",
     "-DCMAKE_CXX_COMPILER=$gxx","-DPython3_EXECUTABLE=$PythonExe",
     "-DNDSRECOMP_TOMLPP_HEADER=$TomlHeader",'-DNDSRECOMP_COMPILER_CACHE=OFF','-DCMAKE_BUILD_TYPE=Release')
 Write-Host '[2/5] Translating stock ARM7 and ARM9 code'
 Run $cmake (@('-S',$root,'-B',$compilerBuild,"-DNSMB_ROM=$RomPath",'-DNSMB_BUILD_LAUNCHER=OFF')+$common)
 Run $cmake @('--build',$compilerBuild,'--target','nsmb_generate_banks','--parallel',"$Jobs")
 $null=FilePath (Join-Path $gameBanks 'nsmb_arm9_dispatch.c')
 $null=FilePath (Join-Path $gameBanks 'nsmb_arm7_dispatch.c')
 Write-Host '[3/5] Generating banks for the vendored FreeBIOS replacement'
 $bios=Join-Path $work 'freebios'
 New-Item -ItemType Directory -Path $bios | Out-Null
 $embedded=Get-Content -LiteralPath (Join-Path $framework 'vendor/freebios/freebios_images.cpp') -Raw
 $recompiler=FilePath (Join-Path $compilerBuild 'ndsrecomp-recompiler/nds_recompile.exe')
 foreach($cpu in 9,7) {
   $m=[regex]::Match($embedded,('nds_freebios'+$cpu+'\[\d+\] = \{(.*?)\};'),[Text.RegularExpressions.RegexOptions]::Singleline)
   if(!$m.Success) { throw "Vendored FreeBIOS ARM$cpu image missing" }
   [byte[]]$bytes=[regex]::Matches($m.Groups[1].Value,'0x([0-9a-fA-F]{2})') |
       ForEach-Object {[Convert]::ToByte($_.Groups[1].Value,16)}
   if($bytes.Length -ne (@{9=4096;7=16384}[$cpu])) { throw "Wrong vendored FreeBIOS ARM$cpu image length" }
   $image=Join-Path $bios "freebios$cpu.bin"
   [IO.File]::WriteAllBytes($image,$bytes)
   Run $recompiler @('--config',(Join-Path $framework "bios/freebios$cpu.toml"),'--bin',$image,
       '--out',$gen,'--bank',"freebios_arm$cpu")
   $stub="arm"+$cpu+"_bios"
   Set-Content -LiteralPath (Join-Path $gen "$stub.c") -Encoding Ascii -Value '/* Direct boot excludes retail BIOS code. */'
   Set-Content -LiteralPath (Join-Path $gen ($stub+'_dispatch.c')) -Encoding Ascii -Value @(
       '#include "runtime_arm.h"',
       ('const NdsDispatchEntry g_dispatch_'+$stub+'[1] = { {0} };'),
       ('const unsigned g_dispatch_'+$stub+'_len = 0;')
   )
 }
 Write-Host '[4/5] Compiling the Windows game executable'
 Run $cmake (@('-S',(Join-Path $framework 'runner'),'-B',$runnerBuild,
     "-DNDS_TITLE_BANK_DIR=$gameBanks",'-DNDS_TITLE_ROM_SHA1=a22713711b5cd58dfbafc9688dadea66c59888ce',
     "-DSDL3_DIR=$sdlDir",'-DNDS_ENABLE_PCAP_BACKEND=OFF','-DNDS_ENABLE_COMPUTE_RENDERER=OFF','-DNDS_BOOTSTRAP_FIRMWARE=ON')+$common)
 Run $cmake @('--build',$runnerBuild,'--target','nds_runner','--parallel',"$Jobs")
 Write-Host '[5/5] Copying the executable and required runtime files'
 $game=Join-Path $work 'game'
 New-Item -ItemType Directory -Path $game | Out-Null
 Copy-Item -LiteralPath (FilePath (Join-Path $runnerBuild 'nds_runner.exe')) -Destination (Join-Path $game 'NewSuperMarioBros.exe')
 Copy-Item -LiteralPath $sdlDll,(Join-Path $root 'game.toml') -Destination $game
 Write-Host "Local executable: $(Join-Path $game 'NewSuperMarioBros.exe')"
 Write-Host 'Keep this local: the generated executable and build directory contain ROM-derived artifacts.'
} finally { $env:PATH=$oldPath }
