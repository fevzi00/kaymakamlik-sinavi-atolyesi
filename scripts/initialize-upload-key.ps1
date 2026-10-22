param([string]$Keytool = 'C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe')

# Generates local signing artifacts only. Never prints passwords, replaces an
# existing key/config, installs an application or uploads anything to Google.
$ErrorActionPreference = 'Stop'
$repoDirectory = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$privateDirectory = Join-Path $repoDirectory '.local/android-signing'
$keyFile = Join-Path $privateDirectory 'kaymakam-upload.jks'
$configFile = Join-Path $repoDirectory 'apps/kaymakam_app/android/key.properties'
if (-not (Test-Path -LiteralPath $Keytool -PathType Leaf)) { throw 'keytool bulunamadi.' }
if ((Test-Path -LiteralPath $keyFile) -or (Test-Path -LiteralPath $configFile) -or (Test-Path -LiteralPath $privateDirectory)) {
    throw 'Imza dosyasi veya ozel klasor zaten var. Guvenlik icin uzerine yazilmadi.'
}
Push-Location $repoDirectory
try {
    foreach ($relative in @('.local/android-signing/kaymakam-upload.jks', 'apps/kaymakam_app/android/key.properties')) {
        & git check-ignore --quiet -- $relative
        if ($LASTEXITCODE -ne 0) { throw 'Imza dosyalari Git disinda degil. Islem durduruldu.' }
    }
} finally { Pop-Location }

$ownerSid = [Security.Principal.WindowsIdentity]::GetCurrent().User
$systemSid = [Security.Principal.SecurityIdentifier]::new('S-1-5-18')
New-Item -ItemType Directory -Path $privateDirectory | Out-Null
$folderAcl = [Security.AccessControl.DirectorySecurity]::new()
$folderAcl.SetOwner($ownerSid)
$folderAcl.SetAccessRuleProtection($true, $false)
foreach ($sid in @($ownerSid, $systemSid)) {
    $folderAcl.AddAccessRule([Security.AccessControl.FileSystemAccessRule]::new($sid, 'FullControl', 'ContainerInherit,ObjectInherit', 'None', 'Allow'))
}
Set-Acl -LiteralPath $privateDirectory -AclObject $folderAcl

# Random credentials are generated here, not in source or command-line arguments.
$randomBytes = New-Object byte[] 36
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
$rng.GetBytes($randomBytes)
$rng.Dispose()
$generatedPassword = [Convert]::ToBase64String($randomBytes)
$env:KAYMAKAM_UPLOAD_KEY_PASSWORD = $generatedPassword
try {
    # Reserve a new config without overwrite and restrict access before writing.
    $stream = [IO.File]::Open($configFile, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
    $stream.Dispose()
    $fileAcl = [Security.AccessControl.FileSecurity]::new()
    $fileAcl.SetOwner($ownerSid)
    $fileAcl.SetAccessRuleProtection($true, $false)
    foreach ($sid in @($ownerSid, $systemSid)) {
        $fileAcl.AddAccessRule([Security.AccessControl.FileSystemAccessRule]::new($sid, 'FullControl', 'Allow'))
    }
    Set-Acl -LiteralPath $configFile -AclObject $fileAcl
    # Persist the generated credential before keytool, so interruption cannot
    # leave a generated keystore whose password is lost. Partial setup fails closed.
    $config = @(
        'applicationId=com.serenaedtech.kaymakam',
        ('storeFile=' + $keyFile.Replace('\', '/')),
        'keyAlias=kaymakam-upload',
        ('storePassword=' + $generatedPassword),
        ('keyPassword=' + $generatedPassword)
    ) -join "`n"
    [IO.File]::WriteAllText($configFile, $config + "`n", [Text.UTF8Encoding]::new($false))
    & $Keytool -genkeypair -keystore $keyFile -storetype JKS -alias kaymakam-upload -keyalg RSA -keysize 3072 -validity 10000 -dname 'CN=Kaymakam Upload' -storepass:env KAYMAKAM_UPLOAD_KEY_PASSWORD -keypass:env KAYMAKAM_UPLOAD_KEY_PASSWORD
    if ($LASTEXITCODE -ne 0) { throw 'Anahtar olusturulamadi. Kismi dosyalar korunuyor; otomatik tekrar uretim yapmayin.' }
    Write-Output 'Upload anahtari ve imza yapilandirmasi olusturuldu. Parolalar yazdirilmadi. Iki dosyayi guvenli ve ayri bir yerde yedekleyin.'
} finally {
    [Environment]::SetEnvironmentVariable('KAYMAKAM_UPLOAD_KEY_PASSWORD', $null, 'Process')
    $generatedPassword = $null
    $config = $null
    [Array]::Clear($randomBytes, 0, $randomBytes.Length)
}
