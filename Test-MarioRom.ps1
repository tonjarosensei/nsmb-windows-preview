[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string] $RomPath
)
$ErrorActionPreference = 'Stop'
$item = Get-Item -LiteralPath $RomPath
if ($item -isnot [System.IO.FileInfo] -or $item.Extension -ine '.nds') {
    throw 'Select an extracted Nintendo DS .nds file.'
}
if ($item.Length -ne 33554432) {
    throw 'Expected an unmodified 32 MiB USA/Australia revision 0 cartridge dump.'
}
$sha1 = [System.Security.Cryptography.SHA1]::Create()
try {
    $stream = $item.OpenRead()
    try {
        $hash = [BitConverter]::ToString($sha1.ComputeHash($stream)).Replace('-', '')
    } finally { $stream.Dispose() }
} finally { $sha1.Dispose() }
if ($hash -cne 'A22713711B5CD58DFBAFC9688DADEA66C59888CE') {
    throw "Unsupported ROM revision or changed dump (SHA-1: $hash)."
}
Write-Output 'Verified: New Super Mario Bros. (USA, Australia), revision 0 (A2DE).'
