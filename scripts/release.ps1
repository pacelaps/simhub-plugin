# Releases the plugin: builds the ZIP on this PC (it needs SimHub's DLLs, which GitHub's machines don't have), tags
# the version and creates the GitHub release with the ZIP and its checksum. The release starts
# .github/workflows/downloads.yml, which publishes it on downloads.pacelaps.com.
#   powershell -File scripts/release.ps1
# Before: give `## Unreleased` in CHANGELOG.md the version from Directory.Build.props and the date, commit, push.
# Versions below 1.0 and versions with a suffix are prereleases. Needs git, the GitHub CLI (signed in), SimHub and
# minisign (winget install jedisct1.minisign): the ZIP is signed here, with the key in $HOME\.minisign\pacelaps.key
# (or $env:MINISIGN_KEY; it asks for the key's password), and checked against minisign.pub before anything is pushed.
# The key pair, once: minisign -G -p minisign.pub -s $HOME\.minisign\pacelaps.key (the same key as the agent's).
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
. (Join-Path $PSScriptRoot 'downloads-lib.ps1')

[xml]$props = Get-Content (Join-Path $root 'Directory.Build.props')
$version = ($props.Project.PropertyGroup | Where-Object { $_.Version } | Select-Object -First 1).Version
if ($version -notmatch '^\d+\.\d+\.\d+(-[0-9A-Za-z.]+)?$') { throw "Version '$version' is not like 1.2.3" }
$tag = "v$version"

function Invoke-Git {
    $out = & git @args 2>&1
    if ($LASTEXITCODE -ne 0) { throw "git $($args -join ' ') failed: $out" }
    return $out
}

if ((Invoke-Git branch --show-current) -ne 'main') { throw 'Release from main.' }
if (Invoke-Git status --porcelain) { throw 'The working tree has changes: commit them first.' }
Invoke-Git fetch -q origin | Out-Null
if ((Invoke-Git rev-parse HEAD) -ne (Invoke-Git rev-parse origin/main)) { throw 'main is not the same as origin/main: push or pull first.' }
if (Invoke-Git tag --list $tag) { throw "$tag exists already: raise the version in Directory.Build.props." }

$releases = @(ConvertFrom-Changelog -Text (Get-Content (Join-Path $root 'CHANGELOG.md') -Raw -Encoding UTF8))
if (-not ($releases | Where-Object { $_.version -eq $version })) {
    throw "CHANGELOG.md has no entry '## $version - <date>'."
}

& (Join-Path $PSScriptRoot 'package.ps1')
$zip = Join-Path $root "artifacts/PaceLaps-SimHub-$version.zip"
foreach ($file in $zip, "$zip.sha256") {
    if (-not (Test-Path $file)) { throw "$file is missing." }
}
$public = Join-Path $root 'minisign.pub'
$key = if ($env:MINISIGN_KEY) { $env:MINISIGN_KEY } else { Join-Path $HOME '.minisign\pacelaps.key' }
if (-not (Get-Command minisign -ErrorAction SilentlyContinue)) { throw 'minisign is not on the PATH.' }
if (-not (Test-Path $public)) { throw 'minisign.pub is missing: create the key pair once (see the top of this script).' }
if (-not (Test-Path $key)) { throw "The secret key $key is missing (MINISIGN_KEY names another file)." }
& minisign -S -s $key -m $zip -t "PaceLaps-SimHub-$version.zip"
if ($LASTEXITCODE -ne 0) { throw 'minisign could not sign (wrong password?).' }
Assert-Signature -File $zip -PublicKey $public

Invoke-Git tag -a $tag -m "SimHub plugin $version" | Out-Null
Invoke-Git push -q origin $tag | Out-Null

$flags = @()
if ($version.StartsWith('0.') -or $version.Contains('-')) { $flags += '--prerelease' }
$notes = 'Unzip it and follow INSTALL.md. Unblock the ZIP first (Properties, Unblock): SimHub may not load a blocked plugin. Check the signature of the ZIP with minisign and minisign.pub (pacelaps.com/download).'
& gh release create $tag $zip "$zip.sha256" "$zip.minisig" --title "SimHub plugin $version" --notes $notes @flags
if ($LASTEXITCODE -ne 0) { throw "gh release create failed; the tag $tag is pushed. Create the release by hand or delete the tag." }
Write-Host "Released $tag. The Downloads workflow publishes it on downloads.pacelaps.com."
