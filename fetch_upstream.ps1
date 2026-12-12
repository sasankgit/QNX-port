# SPDX-License-Identifier: MPL-2.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$version = '2.7.3'
$expectedSha256 = '2E01A8B34EDBD4B3B6C180EBFACAA9514C1E42E54AD86B4DBC3FE717B0CC5B21'
$url = "https://codeload.github.com/libplctag/libplctag/zip/refs/tags/v$version"
$upstream = Join-Path $PSScriptRoot 'upstream'
$archive = Join-Path $upstream "libplctag-v$version.zip"

New-Item -ItemType Directory -Path $upstream -Force | Out-Null
if (Test-Path -LiteralPath $archive) {
    if ((Get-FileHash -LiteralPath $archive).Hash -ne $expectedSha256) {
        throw "Unexpected SHA-256 for $archive. Move it aside and run this script again."
    }
} else {
    $partial = "$archive.$([Guid]::NewGuid().ToString('N')).tmp"
    try {
        Invoke-WebRequest -Uri $url -OutFile $partial -UseBasicParsing
        if ((Get-FileHash -LiteralPath $partial).Hash -ne $expectedSha256) {
            throw "Unexpected SHA-256 for libplctag v$version from $url."
        }
        Move-Item -LiteralPath $partial -Destination $archive
    } finally {
        if (Test-Path -LiteralPath $partial) {
            Remove-Item -LiteralPath $partial
        }
    }
}

Write-Output $archive
