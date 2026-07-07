# Safavi Devleti mod deploy (requires Administrator)
$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$Version = (Get-Content (Join-Path $ProjectRoot "VERSION") -Raw).Trim()
$moduleDisplayName = "Safavi Devleti"
$modFolderName = "sefevi $Version"
$src = Join-Path $ProjectRoot "build\$modFolderName"
$destRoot = "C:\Program Files (x86)\Mount Blade Warband\Modules"
$dest = Join-Path $destRoot $modFolderName

if (-not (Test-Path $src)) {
    Write-Error "Build not found: $src`nRun .\build.ps1 first."
}

$scriptsTxt = Join-Path $src "scripts.txt"
if (-not (Test-Path $scriptsTxt)) {
    Write-Error "scripts.txt missing in build output. Run .\build.ps1 successfully first."
}
$scriptsSize = (Get-Item $scriptsTxt).Length
if ($scriptsSize -lt 100000) {
    Write-Error "scripts.txt looks truncated ($scriptsSize bytes). Fix build before deploy."
}

Write-Host "Deploying $modFolderName ($moduleDisplayName) to $dest ..."
if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
Copy-Item -Path $src -Destination $dest -Recurse -Force

Get-ChildItem -Path $destRoot -Directory -Filter "sefevi *" -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -ne $modFolderName } |
    ForEach-Object {
        Write-Host "Removing old mod: $($_.FullName)"
        Remove-Item -Recurse -Force $_.FullName -ErrorAction SilentlyContinue
    }

Write-Host "Done. Launcher'da '$moduleDisplayName' sec (klasor: $modFolderName)."
