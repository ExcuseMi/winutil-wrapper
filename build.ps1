# build.ps1 - Build standalone exe that runs Chris Titus Tech Winutil (stable + dev) with reusable self-signed certificate

# -----------------------------
# Configuration
# -----------------------------
$TargetDir  = Join-Path -Path $PSScriptRoot -ChildPath "target"
$CertDir    = Join-Path -Path $PSScriptRoot -ChildPath "cert"
$IconFile   = Join-Path -Path $PSScriptRoot -ChildPath "winutil.ico"
$CertName   = "ExcuseMi"
$CertFile   = Join-Path $CertDir "$CertName.pfx"
$CertPass   = "changeme"   # change this to something secure

# -----------------------------
# Ensure target and cert folders exist
# -----------------------------
foreach ($folder in @($TargetDir, $CertDir)) {
    if (-not (Test-Path $folder)) {
        New-Item -Path $folder -ItemType Directory | Out-Null
        Write-Host "Created folder: $folder" -ForegroundColor Green
    }
}

# -----------------------------
# Ensure ps2exe is installed
# -----------------------------
if (-not (Get-Module -ListAvailable -Name ps2exe)) {
    Write-Host "Installing ps2exe module..." -ForegroundColor Yellow
    Install-Module ps2exe -Scope CurrentUser -Force -AllowClobber
}

# -----------------------------
# Handle self-signed certificate
# -----------------------------
if (Test-Path $CertFile) {
    Write-Host "Using existing certificate: $CertFile" -ForegroundColor Green
} else {
    Write-Host "Creating new self-signed code signing certificate ($CertName)..." -ForegroundColor Yellow
    $cert = New-SelfSignedCertificate -Type CodeSigningCert -Subject "CN=$CertName" `
        -KeyUsage DigitalSignature -CertStoreLocation Cert:\CurrentUser\My

    # Export cert to PFX
    Write-Host "Exporting certificate to $CertFile ..." -ForegroundColor Yellow
    $secpasswd = ConvertTo-SecureString $CertPass -AsPlainText -Force
    Export-PfxCertificate -Cert $cert -FilePath $CertFile -Password $secpasswd | Out-Null
}

# -----------------------------
# Function to build an exe from a command
# -----------------------------
function Build-WinutilExe {
    param(
        [string]$OutputName,
        [string]$Command
    )

    $OutputFile = Join-Path $TargetDir $OutputName
    $TempScript = Join-Path $env:TEMP "$OutputName.ps1"

    Set-Content -Path $TempScript -Value $Command -Encoding UTF8

    Write-Host "Building $OutputName..." -ForegroundColor Cyan
    # Build EXE silently
    ps2exe.ps1 -inputFile $TempScript -outputFile $OutputFile -iconFile $IconFile -requireAdmin `
        -title "Winutil Wrapper" `
        -description "Wrapper for Chris Titus Tech Winutil" `
        -company $CertName | Out-Null
        Remove-Item $TempScript -Force

    Write-Host "$OutputName built and signed successfully." -ForegroundColor Green
    return $OutputFile
}

# -----------------------------
# Build stable and dev EXEs
# -----------------------------
Build-WinutilExe -OutputName "winutil.exe" -Command 'irm "https://christitus.com/win" | iex'
Build-WinutilExe -OutputName "winutil-dev.exe" -Command 'irm "https://christitus.com/windev" | iex'

Write-Host "Build complete! Executables created in $TargetDir" -ForegroundColor Green
