# Builds a release ZIP for drivers: the two plugin DLLs, the three overlays, the install guide, the property list and
# the licence.
#   powershell -File scripts/package.ps1
# Needs SimHub installed (the plugin compiles against its DLLs) and the .NET SDK. Writes
# artifacts/PaceLaps-SimHub-<version>.zip (the version is in Directory.Build.props) and its checksum file
# (<sha256>  <file name>, as the agent's).
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

[xml]$props = Get-Content (Join-Path $root 'Directory.Build.props')
$version = ($props.Project.PropertyGroup | Where-Object { $_.Version } | Select-Object -First 1).Version
if (-not $version) { throw 'No <Version> in Directory.Build.props.' }
$name = "PaceLaps-SimHub-$version"

function Invoke-Step([string]$what, [scriptblock]$run) {
    Write-Host "== $what"
    & $run
    if ($LASTEXITCODE -ne 0) { throw "$what failed (exit $LASTEXITCODE)." }
}

Invoke-Step 'Tests' { dotnet test tests/PaceLaps.SimHub.Core.Tests -c Release --nologo -v quiet }
Invoke-Step 'Plugin' { dotnet build src/PaceLaps.SimHub -c Release --nologo -v quiet }
Invoke-Step 'Overlays' { dotnet run --project tools/PaceLaps.Overlays -c Release }

$out = Join-Path $root "src/PaceLaps.SimHub/bin/Release/net48"
$stage = Join-Path $root "artifacts/$name"
if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
New-Item -ItemType Directory -Force (Join-Path $stage 'Overlays') | Out-Null

foreach ($dll in 'PaceLaps.SimHub.dll', 'PaceLaps.SimHub.Core.dll') {
    $file = Join-Path $out $dll
    if (-not (Test-Path $file)) { throw "Missing $file." }
    Copy-Item $file $stage
}
$overlays = Get-ChildItem (Join-Path $root 'overlay/dist') -Filter '*.simhubdash'
if ($overlays.Count -ne 3) { throw "Expected 3 overlays in overlay/dist, found $($overlays.Count)." }
$overlays | Copy-Item -Destination (Join-Path $stage 'Overlays')
Copy-Item (Join-Path $root 'docs/install.md') (Join-Path $stage 'INSTALL.md')
Copy-Item (Join-Path $root 'docs/properties.md') (Join-Path $stage 'properties.md')
Copy-Item (Join-Path $root 'LICENSE') (Join-Path $stage 'LICENSE.txt')

$zip = Join-Path $root "artifacts/$name.zip"
if (Test-Path $zip) { Remove-Item -Force $zip }
# Not Compress-Archive: Windows PowerShell 5.1's writes backslashes into entry names, which other unzip tools misread.
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::Open($zip, [System.IO.Compression.ZipArchiveMode]::Create)
$base = (Resolve-Path $stage).Path.TrimEnd('\')
try {
    foreach ($file in Get-ChildItem $base -Recurse -File) {
        $entry = $file.FullName.Substring($base.Length + 1).Replace('\', '/')
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, $file.FullName, $entry, [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
    }
} finally {
    $archive.Dispose()
}
$hash = (Get-FileHash -Algorithm SHA256 $zip).Hash.ToLowerInvariant()
[IO.File]::WriteAllText("$zip.sha256", "$hash  $name.zip`n", (New-Object Text.UTF8Encoding $false))
Write-Host "Wrote $zip"
Write-Host "SHA-256 $hash"
