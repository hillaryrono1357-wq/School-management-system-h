# Windows 10/11 native HTTPS setup. No mkcert or OpenSSL required.
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (-not (Get-Command New-SelfSignedCertificate -ErrorAction SilentlyContinue)) {
    throw 'This setup requires Windows 10/11 with Windows PowerShell 5.1 and the PKI module.'
}
if (-not (Get-Command Export-PfxCertificate -ErrorAction SilentlyContinue)) { throw 'Windows PKI certificate tools are unavailable.' }
$addresses = @(Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -ne '127.0.0.1' -and $_.IPAddress -notlike '169.254.*' } | Select-Object -ExpandProperty IPAddress -Unique)
if ($addresses.Count -eq 0) { throw 'Connect the host to the school router first.' }
Write-Host 'Host LAN addresses:' ($addresses -join ', ')
Write-Host 'Reserve a fixed host IP in the router.'
New-Item -ItemType Directory -Force -Path 'tls' | Out-Null
$owner = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
& icacls.exe (Join-Path $PSScriptRoot 'tls') /inheritance:r /grant:r "${owner}:(OI)(CI)F" '*S-1-5-18:(OI)(CI)F' '*S-1-5-32-544:(OI)(CI)F' | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'Cannot secure the private certificate folder.' }
# Reuse the signing authority so phones need not install a new CA on every run.
$rootCert = $null
if (Test-Path 'tls/ca-thumbprint.txt') {
    $thumb = (Get-Content 'tls/ca-thumbprint.txt' -Raw).Trim()
    $rootCert = Get-Item "Cert:\CurrentUser\My\$thumb" -ErrorAction SilentlyContinue
    if (-not $rootCert -or -not $rootCert.HasPrivateKey -or $rootCert.NotAfter -le (Get-Date).AddDays(400)) {
        throw 'The saved CA is unavailable or expires soon. Run setup under the original Windows account. Do not remove the CA files unless you intend to install a new CA on all devices.'
    }
}
if (-not $rootCert) {
    $rootCert = New-SelfSignedCertificate -Type Custom -Subject "CN=RonoTech School Local CA $([guid]::NewGuid().ToString('N').Substring(0,8))" -CertStoreLocation 'Cert:\CurrentUser\My' -Provider 'Microsoft Software Key Storage Provider' -KeyAlgorithm RSA -KeyLength 3072 -HashAlgorithm SHA256 -KeyExportPolicy NonExportable -KeyUsage CertSign,CRLSign,DigitalSignature -TextExtension @('2.5.29.19={critical}{text}ca=1&pathlength=0') -NotAfter (Get-Date).AddYears(5)
    Set-Content 'tls/ca-thumbprint.txt' $rootCert.Thumbprint -Encoding ASCII
}
Export-Certificate -Cert $rootCert -FilePath (Join-Path $PSScriptRoot 'tls/RonoTech-Root-CA.crt') -Type CERT -Force | Out-Null
Import-Certificate -FilePath (Join-Path $PSScriptRoot 'tls/RonoTech-Root-CA.crt') -CertStoreLocation 'Cert:\CurrentUser\Root' | Out-Null
$sanParts = @('DNS=localhost',"DNS=$env:COMPUTERNAME",'IPAddress=127.0.0.1','IPAddress=::1') + @($addresses | ForEach-Object { "IPAddress=$_" })
$leaf = New-SelfSignedCertificate -Type Custom -Subject 'CN=RonoTech School HTTPS' -Signer $rootCert -CertStoreLocation 'Cert:\CurrentUser\My' -Provider 'Microsoft Software Key Storage Provider' -KeyAlgorithm RSA -KeyLength 2048 -HashAlgorithm SHA256 -KeyExportPolicy Exportable -KeyUsage DigitalSignature,KeyEncipherment -TextExtension @('2.5.29.19={critical}{text}ca=0','2.5.29.37={text}1.3.6.1.5.5.7.3.1',("2.5.29.17={text}" + ($sanParts -join '&'))) -NotAfter (Get-Date).AddDays(365)
$random = New-Object byte[] 32
$rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
$rng.GetBytes($random)
$rng.Dispose()
$password = [Convert]::ToBase64String($random)
$securePassword = ConvertTo-SecureString $password -AsPlainText -Force
Export-PfxCertificate -Cert $leaf -FilePath (Join-Path $PSScriptRoot 'tls/server-new.pfx') -Password $securePassword -ChainOption BuildChain -CryptoAlgorithmOption AES256_SHA256 -Force | Out-Null
# Validate the exported PFX before replacing the active files.
$check = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2
$check.Import((Join-Path $PSScriptRoot 'tls/server-new.pfx'),$password,[System.Security.Cryptography.X509Certificates.X509KeyStorageFlags]::DefaultKeySet)
if (-not $check.HasPrivateKey) { throw 'The exported server certificate has no private key.' }
$check.Dispose()
Set-Content 'tls/server-passphrase-new.txt' $password -Encoding ASCII -NoNewline
Move-Item 'tls/server-new.pfx' 'tls/server.pfx' -Force
Move-Item 'tls/server-passphrase-new.txt' 'tls/server-passphrase.txt' -Force
Write-Host ''
Write-Host 'SUCCESS: HTTPS certificates generated using Windows tools.' -ForegroundColor Green
Write-Host 'Restart START SCHOOL SYSTEM.bat under this same Windows account.'
Write-Host 'Phone certificate:' (Join-Path $PSScriptRoot 'tls/RonoTech-Root-CA.crt')
Write-Host 'Copy ONLY RonoTech-Root-CA.crt to phones. Keep the PFX and password private.'
Write-Host 'Use the host HTTPS LAN address and its actual port.'
