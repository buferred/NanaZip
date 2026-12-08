# Installs the self-signed development certificate and the NanaZip MSIX bundle
# Run from the extracted workflow artifact:
#   powershell -ExecutionPolicy Bypass -File .\Install-NanaZip.ps1

$ErrorActionPreference = 'Stop'

$certificatePath = Join-Path $PSScriptRoot 'NanaZip_x64_Signing.cer'
if (-not (Test-Path -LiteralPath $certificatePath)) {
    throw "Signing certificate not found: $certificatePath"
}

$bundles = @(Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.msixbundle' -File -Recurse)
if ($bundles.Count -ne 1) {
    throw "Expected exactly one MSIX bundle under $PSScriptRoot; found $($bundles.Count)."
}
$bundle = $bundles[0]

Write-Host "Trusting the NanaZip development signing certificate for this Windows user..."
Import-Certificate -FilePath $certificatePath -CertStoreLocation 'Cert:\CurrentUser\TrustedPeople' | Out-Null

Write-Host "Installing $($bundle.Name)..."
Add-AppxPackage -Path $bundle.FullName

Write-Host 'NanaZip installation completed.'
