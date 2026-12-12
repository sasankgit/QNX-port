# SPDX-License-Identifier: MPL-2.0
[CmdletBinding()]
param(
    [ValidateSet('x86_64', 'aarch64le')]
    [string] $Architecture = 'x86_64'
)

$ErrorActionPreference = 'Stop'
if (-not $env:QNX_HOST -or -not $env:QNX_TARGET) {
    throw 'Run qnxsdp-env.bat in Command Prompt before launching this script.'
}

$cmake = (Get-Command cmake.exe -CommandType Application).Source
$ninja = (Get-Command ninja.exe -CommandType Application).Source
$python = (Get-Command python.exe -CommandType Application).Source
$archive = & (Join-Path $PSScriptRoot 'fetch_upstream.ps1')
$patches = @(Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'patches') -Filter '*.patch' -File |
    Sort-Object Name)

# Reuse a patched tree only when the archive and every patch are identical.
$inputs = @($archive) + @($patches.FullName)
$digest = (Get-FileHash -LiteralPath $inputs).Hash -join ''
$sha256 = [Security.Cryptography.SHA256]::Create()
try {
    $revision = [BitConverter]::ToString(
        $sha256.ComputeHash([Text.Encoding]::ASCII.GetBytes($digest))
    ).Replace('-', '').Substring(0, 16).ToLowerInvariant()
} finally {
    $sha256.Dispose()
}

$output = Join-Path $PSScriptRoot "build/qnx-$Architecture"
$work = Join-Path $output $revision
$sourceRoot = Join-Path $work 'source'
$sourceName = (Split-Path -Leaf $archive) -replace '-v(?=\d)', '-' -replace '\.zip$', ''
$source = Join-Path $sourceRoot $sourceName
$build = Join-Path $work 'cmake'

if (-not (Test-Path -LiteralPath $source)) {
    New-Item -ItemType Directory -Path $work -Force | Out-Null
    $staging = Join-Path $work "source-$([Guid]::NewGuid().ToString('N'))"
    Expand-Archive -LiteralPath $archive -DestinationPath $staging
    $patchHelper = Join-Path $PSScriptRoot 'porting/apply_patches.py'
    & $python $patchHelper (Join-Path $staging $sourceName) $patches.FullName
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to apply libplctag patches. See $staging for the extracted source."
    }
    Move-Item -LiteralPath $staging -Destination $sourceRoot
}

$toolchain = Join-Path $PSScriptRoot 'cmake/qnx.cmake'
$platform = Join-Path $PSScriptRoot 'porting/libplctag-qnx.cmake'
& $cmake -S $source -B $build -G Ninja "-DCMAKE_MAKE_PROGRAM=$ninja" `
    "-DCMAKE_TOOLCHAIN_FILE=$toolchain" "-DQNX_ARCH=$Architecture" `
    "-DPLCTAG_QNX_PLATFORM=$platform" -DCMAKE_BUILD_TYPE=MinSizeRel `
    -DBUILD_EXAMPLES=OFF -DBUILD_TESTS=OFF -DUSE_MEM_SANITIZERS=OFF
if ($LASTEXITCODE -ne 0) { throw 'QNX CMake configuration failed.' }

& $cmake --build $build --target plctag_static plctag_dyn --parallel 4
if ($LASTEXITCODE -ne 0) { throw 'libplctag cross-build failed.' }

$artifacts = Join-Path $build 'bin_dist'
Write-Host "QNX $Architecture library artifacts in $artifacts"
Get-ChildItem -LiteralPath $artifacts | Select-Object Name, Length
