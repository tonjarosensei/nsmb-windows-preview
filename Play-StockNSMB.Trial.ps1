[CmdletBinding()]
param([string]$RomPath,[switch]$NoSave)
$ErrorActionPreference='Stop'
$root=$PSScriptRoot
$exe=Join-Path $root 'NewSuperMarioBros.exe'
$config=Join-Path $root 'game.toml'
foreach($p in @($exe,$config,(Join-Path $root 'SDL3.dll'))) {
 if(!(Test-Path -LiteralPath $p -PathType Leaf)){throw "Missing required game file: $p"}
}
if(!$RomPath){
 Add-Type -AssemblyName System.Windows.Forms
 $picker=New-Object Windows.Forms.OpenFileDialog
 $picker.Title='Select your unmodified New Super Mario Bros. cartridge dump'
 $picker.Filter='Nintendo DS cartridge dump (*.nds)|*.nds'
 try {
   if($picker.ShowDialog() -ne 'OK'){return}
   $RomPath=$picker.FileName
 } finally { $picker.Dispose() }
}
$rom=Get-Item -LiteralPath $RomPath
if($rom -isnot [IO.FileInfo] -or $rom.Length -ne 33554432){
 throw 'Use an unmodified 32 MiB USA/Australia revision 0 cartridge dump.'
}
$s=[IO.File]::OpenRead($rom.FullName)
try {
 $h=[Security.Cryptography.SHA256]::Create()
 try { $identity=([BitConverter]::ToString($h.ComputeHash($s))).Replace('-','') }
 finally { $h.Dispose() }
} finally { $s.Dispose() }
if($identity -cne '9F67FEF1B4C73E966767F6153431ADA3751DC1B0DA2C70F386C14A5E3017F354'){
 throw 'This build only supports the unmodified USA/Australia revision 0 A2DE ROM.'
}
$state=Join-Path $root 'userdata'
New-Item -ItemType Directory -Force -Path $state | Out-Null
$launchArgs=@($state,'--rom',$rom.FullName,'--config',$config,'--freebios',
    '--generated-firmware','--boot','direct','--interactive','--screen-layout','stacked',
    '--network','off','--wfc','off','--local-wireless','off',
    '--diagnostics','off','--no-coverage-manifest','--fps-limit','60')
if($NoSave){$launchArgs+=@('--no-save')}
else{$launchArgs+=@('--save-path',(Join-Path $state 'NewSuperMarioBros.sav'),
                   '--firmware-state-path',(Join-Path $state 'firmware.bin'))}
Push-Location -LiteralPath $state
try {
 & $exe @launchArgs
 if($LASTEXITCODE -ne 0){throw "New Super Mario Bros. exited with code $LASTEXITCODE"}
} finally { Pop-Location }
