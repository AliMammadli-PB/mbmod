# Safavi mod build & deploy script for Mount & Blade: Warband
param(
    [switch]$SkipDeploy,
    [switch]$NoBump
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$VersionFile = Join-Path $ProjectRoot "VERSION"
$BuildRoot = Join-Path $ProjectRoot "build"
$BuildScript = Join-Path $ProjectRoot "source\scripts\py3_build.py"

$NativeCandidates = @(
    "C:\Program Files (x86)\Mount Blade Warband\Modules\Native",
    "C:\Program Files (x86)\Mount&Blade Warband\Modules\Native",
    "C:\Program Files\Mount&Blade Warband\Modules\Native",
    "C:\Program Files (x86)\Steam\steamapps\common\Mount&Blade Warband\Modules\Native",
    "D:\SteamLibrary\steamapps\common\Mount&Blade Warband\Modules\Native"
)

$DeployRoot = "C:\Program Files (x86)\Mount Blade Warband\Modules"
foreach ($c in $NativeCandidates) {
    if (Test-Path $c) {
        $VanillaPath = $c
        $DeployRoot = Split-Path $c -Parent
        break
    }
}

# Read and bump version
$version = (Get-Content $VersionFile -Raw).Trim()
if (-not $NoBump) {
    if ($version -match '^(\d+)\.(\d+)\.(\d+)$') {
        $major = [int]$Matches[1]
        $minor = [int]$Matches[2]
        $patch = [int]$Matches[3] + 1
        $version = "$major.$minor.$patch"
        Set-Content -Path $VersionFile -Value $version -NoNewline
    }
}

$moduleDisplayName = "Safavi Devleti"
$modFolderName = "sefevi $version"
$outDir = Join-Path $BuildRoot $modFolderName

Write-Host "Building $modFolderName ($moduleDisplayName) ..."

if (Test-Path $outDir) {
    Remove-Item -Recurse -Force $outDir
}
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

if (-not $VanillaPath -or -not (Test-Path $VanillaPath)) {
    Write-Warning "Warband Native module not found. Building txt-only output."
    Write-Warning "Install Mount & Blade: Warband, then re-run build.ps1 for a complete mod."
    python $BuildScript $outDir $moduleDisplayName
    if ($LASTEXITCODE -ne 0) {
        throw "Module compile failed (exit $LASTEXITCODE)."
    }
} else {
    Write-Host "Copying vanilla Native from $VanillaPath ..."
    Copy-Item -Path (Join-Path $VanillaPath "*") -Destination $outDir -Recurse -Force
    Write-Host "Compiling Safavi module system patches..."
    python $BuildScript $outDir $moduleDisplayName
    if ($LASTEXITCODE -ne 0) {
        throw "Module compile failed (exit $LASTEXITCODE). Deploy aborted."
    }
    $scriptsTxt = Join-Path $outDir "scripts.txt"
    if (-not (Test-Path $scriptsTxt)) {
        throw "scripts.txt missing after build. Deploy aborted."
    }
    $scriptsSize = (Get-Item $scriptsTxt).Length
    if ($scriptsSize -lt 100000) {
        throw "scripts.txt looks truncated ($scriptsSize bytes). Deploy aborted."
    }
    Write-Host ""
    Write-Host "NOTE: For bank/workshop menus, run full build with Python 2.7:"
    Write-Host "  cd source\Module_system 1.171"
    Write-Host "  Edit module_info.py export_dir -> build folder"
    Write-Host "  build_module.bat (as Administrator)"
}

Write-Host "Build output: $outDir"

# build/ icindeki eski sefevi surumlerini temizle
Get-ChildItem -Path $BuildRoot -Directory -Filter "sefevi *" -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -ne $modFolderName } |
    ForEach-Object {
        Write-Host "Removing old build: $($_.FullName)"
        Remove-Item -Recurse -Force $_.FullName -ErrorAction SilentlyContinue
    }

if (-not $SkipDeploy) {
    if (-not (Test-Path $DeployRoot)) {
        Write-Warning "Deploy path not found: $DeployRoot"
        Write-Host "Manually copy '$outDir' to your Warband Modules folder."
    } else {
        $deployDir = Join-Path $DeployRoot $modFolderName
        Write-Host "Deploying to $deployDir ..."
        try {
            if (Test-Path $deployDir) { Remove-Item -Recurse -Force $deployDir }
            Copy-Item -Path $outDir -Destination $deployDir -Recurse -Force
            Write-Host "Deployed successfully."

            # Eski sefevi surumlerini yeni surum kopyalandiktan sonra temizle
            Get-ChildItem -Path $DeployRoot -Directory -Filter "sefevi *" -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -ne $modFolderName } |
                ForEach-Object {
                    Write-Host "Removing old mod: $($_.FullName)"
                    Remove-Item -Recurse -Force $_.FullName -ErrorAction SilentlyContinue
                }
            Get-ChildItem -Path $DeployRoot -Directory -Filter "safavi v*" -ErrorAction SilentlyContinue |
                ForEach-Object {
                    Write-Host "Removing legacy mod: $($_.FullName)"
                    Remove-Item -Recurse -Force $_.FullName -ErrorAction SilentlyContinue
                }
        } catch {
            Write-Warning "Deploy failed (admin rights may be required): $_"
            Write-Host "Run deploy-admin.ps1 as Administrator."
        }
    }
}

Write-Host "Done. Folder: $modFolderName | Launcher: $moduleDisplayName"
