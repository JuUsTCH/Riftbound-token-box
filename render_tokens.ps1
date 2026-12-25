# OpenSCAD executable path (change this if it's not in your PATH)
$openScadPath = "openscad"

# Check if openscad is available in PATH, otherwise try default install location
try {
    $null = Get-Command $openScadPath -ErrorAction Stop
}
catch {
    $openScadPath = "C:\Program Files\OpenSCAD (Nightly)\openscad.exe"
    if (-not (Test-Path $openScadPath)) {
        Write-Host "Warning: Could not find OpenSCAD. Please add it to your PATH or edit the `$openScadPath variable in this script." -ForegroundColor Yellow
    }
}

# Determine script directory
$baseDir = Split-Path -Parent $MyInvocation.MyCommand.Path
if ([string]::IsNullOrEmpty($baseDir)) {
    $baseDir = (Get-Location).Path
}

$iconsDir = Join-Path $baseDir "images\icons"
$outDir = Join-Path $baseDir "3d"

# Create 3d output folder
if (-not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
}

$svgFiles = Get-ChildItem -Path $iconsDir -Filter "*.svg"

if ($svgFiles.Count -eq 0) {
    Write-Host "No SVG files found in $iconsDir"
    exit
}

foreach ($svg in $svgFiles) {
    # Extract short name (e.g., buff-token)
    $tokenName = $svg.BaseName
    
    # Create a subfolder for this token
    $tokenDir = Join-Path $outDir $tokenName
    if (-not (Test-Path $tokenDir)) {
        New-Item -ItemType Directory -Force -Path $tokenDir | Out-Null
    }
    
    # Paths to output STLs
    $bodyStl = Join-Path $tokenDir "${tokenName}_body.stl"
    $iconStl = Join-Path $tokenDir "${tokenName}_icon.stl"
    
    # We must format the relative path for OpenSCAD (it prefers forward slashes)
    $relSvgPath = "images/icons/$($svg.Name)"
    
    Write-Host "Rendering $tokenName ..."
    
    # Set the current directory to where token.scad is located so relative paths work properly
    Set-Location -Path $baseDir
    
    # Render Body
    Write-Host "  -> Generating body STL"
    $argBody = "-o `"$bodyStl`" -D `"image_file=\`"$relSvgPath\`"`" -D `"part=\`"body\`"`" token.scad"
    Start-Process -FilePath $openScadPath -ArgumentList $argBody -Wait -NoNewWindow
    
    # Render Icon
    Write-Host "  -> Generating icon STL"
    $argIcon = "-o `"$iconStl`" -D `"image_file=\`"$relSvgPath\`"`" -D `"part=\`"icon\`"`" token.scad"
    Start-Process -FilePath $openScadPath -ArgumentList $argIcon -Wait -NoNewWindow
}

Write-Host "All tokens rendered successfully! Check the '3d' folder for your STLs." -ForegroundColor Green
