# Checks the bucket helpers: powershell -NoProfile -File scripts/downloads-lib.tests.ps1 (exit code 1 on a failure).
. (Join-Path $PSScriptRoot 'downloads-lib.ps1')

$failures = 0
function Check([string] $name, $actual, $expected) {
    $a = ($actual | ForEach-Object { "$_" }) -join ','
    $e = ($expected | ForEach-Object { "$_" }) -join ','
    if ($a -ne $e) {
        Write-Host "FAIL $name`n  expected: $e`n  actual:   $a"
        $script:failures++
    } else {
        Write-Host "ok   $name"
    }
}

Check 'keeps the newest five' (Select-OldVersions -Versions '0.1.0', '0.2.0', '0.10.0', '0.6.0', '0.4.0', '0.3.0', '0.5.0' -Keep 5 -Current '0.10.0') @('0.2.0', '0.1.0')
Check 'sorts by number, not text' (Select-OldVersions -Versions '0.9.0', '0.10.0' -Keep 1 -Current '0.10.0') @('0.9.0')
Check 'a suffix comes before the final version' (Select-OldVersions -Versions '1.0.0', '1.0.0-rc.1', '0.12.0' -Keep 1 -Current '1.0.0') @('1.0.0-rc.1', '0.12.0')
Check 'never deletes the current version' (Select-OldVersions -Versions '2.0.0', '1.0.0' -Keep 1 -Current '1.0.0') @()
Check 'reads only the plugin''s versions from keys' (Get-KeyVersions -Keys 'simhub/latest.json', 'simhub/0.1.0/PaceLaps-SimHub-0.1.0.zip', 'simhub/0.1.0/PaceLaps-SimHub-0.1.0.zip.sha256', 'simhub/1.0.0-rc.1/x.zip', 'agent/0.14.1/x.zip') @('0.1.0', '1.0.0-rc.1')

$sample = @"
# Changelog

Intro text, not a release.

## Unreleased

- Not yet out.

## 0.2.0 $([char]0x2013) 2026-12-10

- One.
- Two.

## 0.1.0 - 2026-12-04

- First.
"@
$parsed = ConvertFrom-Changelog -Text $sample
Check 'reads the releases, newest first, without Unreleased' ($parsed | ForEach-Object { $_.version }) @('0.2.0', '0.1.0')
Check 'reads the changes under each release' $parsed[0].changes @('One.', 'Two.')
Check 'takes a hyphen as well as an en dash' $parsed[1].changes @('First.')
$real = @(ConvertFrom-Changelog -Text (Get-Content (Join-Path (Split-Path -Parent $PSScriptRoot) 'CHANGELOG.md') -Raw -Encoding UTF8))
Check 'CHANGELOG.md: every release has changes' (@($real | Where-Object { $_.changes.Count -eq 0 }).Count) @(0)

if ($failures -gt 0) {
    exit 1
}
