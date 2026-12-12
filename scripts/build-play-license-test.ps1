param(
    [string]$Flutter = 'C:\dev\flutter\bin\flutter.bat',
    [string]$PublicConfigFile = "$PSScriptRoot/../env/kaymakam.supabase.local.json",
    [switch]$Live,
    [string]$ReviewAccessConfigFile = "$PSScriptRoot/../.local/store/review-access-public.json",
    [string]$PrivacyPolicyUrl = 'https://serena-kaymakam-gizlilik.greenrhea513.chatgpt.site/'
)

# Local preparation only: never uploads, activates products, edits remote secrets
# or reads signing passwords. Public config is allow-listed before compilation.
$ErrorActionPreference = 'Stop'
$workspace = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$appDirectory = Join-Path $workspace 'apps/kaymakam_app'
if ($Live) {
    $policyUri = $null
    if (-not [Uri]::TryCreate($PrivacyPolicyUrl, [UriKind]::Absolute, [ref]$policyUri) -or
        $policyUri.Scheme -ne 'https' -or $policyUri.IsLoopback -or $policyUri.UserInfo -or $policyUri.Fragment) {
        throw 'Canli paket icin herkese acik HTTPS gizlilik politikasi URL gerekli.'
    }
    $policyPage = Invoke-WebRequest -Uri $policyUri.AbsoluteUri -UseBasicParsing -TimeoutSec 20 -MaximumRedirection 0
    if ($policyPage.StatusCode -ne 200 -or $policyPage.Content -notmatch 'Serena Ed-Tech' -or
        $policyPage.Content -notmatch 'fevziucak.dev@gmail.com' -or $policyPage.Headers['Content-Type'] -notmatch 'text/html') {
        throw 'Herkese acik HTML gizlilik metni dogrulanamadi.'
    }
    $readiness = Invoke-RestMethod -Uri 'https://hblatgplacvdaaokxiwr.supabase.co/functions/v1/verify-play-purchase' -TimeoutSec 20
    if ($readiness.status -ne 'ready' -or $readiness.mode -ne 'live' -or $readiness.acceptsRealPurchases -ne $true -or
        $readiness.productId -ne 'ksatolye_full_access' -or $readiness.packageName -ne 'com.serenaedtech.kaymakam') {
        throw 'Sunucu canli satis icin hazir degil. Lisans testi paketini uretin.'
    }
}
$publicConfig = (Resolve-Path -LiteralPath $PublicConfigFile).Path
$config = Get-Content -Raw -LiteralPath $publicConfig | ConvertFrom-Json
$names = @($config.PSObject.Properties.Name)
if ($names.Count -ne 2 -or @($names | Where-Object { $_ -notin @('SUPABASE_URL','SUPABASE_PUBLISHABLE_KEY') }).Count -gt 0 -or
    $config.SUPABASE_URL -ne 'https://hblatgplacvdaaokxiwr.supabase.co' -or
    $config.SUPABASE_PUBLISHABLE_KEY -notmatch '^sb_publishable_[A-Za-z0-9_-]+$') {
    throw 'Yalniz dogru proje URL ve publishable anahtari iceren public ayar dosyasi kullanilabilir.'
}
if (-not (Test-Path -LiteralPath (Join-Path $appDirectory 'android/key.properties') -PathType Leaf)) {
    throw 'Yerel upload imza ayari bulunamadi. Yeni anahtar olusturmayin; mevcut ayari kullanin.'
}
$versionText = Get-Content -Raw -LiteralPath (Join-Path $appDirectory 'pubspec.yaml')
$version = [regex]::Match($versionText, '(?m)^version: (\d+\.\d+\.\d+)\+(\d+)\s*$')
if (-not $version.Success -or [int]$version.Groups[2].Value -lt 3) { throw 'Yeni paket icin en az surum kodu 3 gerekli.' }
$bundle = Join-Path $appDirectory 'build/app/outputs/bundle/release/app-release.aab'
if (Test-Path -LiteralPath $bundle -PathType Leaf) {
    $previousHash = (Get-FileHash -LiteralPath $bundle -Algorithm SHA256).Hash
    $archiveDirectory = Join-Path $workspace '.local/play-test-builds'
    $null = New-Item -ItemType Directory -Path $archiveDirectory -Force
    $previousCopy = Join-Path $archiveDirectory "previous-$previousHash.aab"
    if (-not (Test-Path -LiteralPath $previousCopy)) { Copy-Item -LiteralPath $bundle -Destination $previousCopy }
}
Push-Location $appDirectory
try {
    & $Flutter pub get
    if ($LASTEXITCODE -ne 0) { throw 'Flutter bagimlilik kontrolu basarisiz.' }
    & $Flutter analyze --no-pub
    if ($LASTEXITCODE -ne 0) { throw 'Kod analizi basarisiz.' }
    & $Flutter test --no-pub --reporter expanded
    if ($LASTEXITCODE -ne 0) { throw 'Uygulama testleri basarisiz; paket uretilmedi.' }
    $billingDefines = if ($Live) {
        @('--dart-define=PLAY_BILLING_LIVE_MODE=true', '--dart-define=PLAY_BILLING_TEST_MODE=false')
    } else { @('--dart-define=PLAY_BILLING_TEST_MODE=true', '--dart-define=PLAY_BILLING_LIVE_MODE=false') }
    $reviewDefines = @()
    if (Test-Path -LiteralPath $ReviewAccessConfigFile -PathType Leaf) {
        $reviewConfigPath = (Resolve-Path -LiteralPath $ReviewAccessConfigFile).Path
        $reviewConfig = Get-Content -Raw -LiteralPath $reviewConfigPath | ConvertFrom-Json
        if (@($reviewConfig.PSObject.Properties).Count -ne 1 -or
            $reviewConfig.PLAY_REVIEW_ACCESS_SHA256 -cnotmatch '^[0-9a-f]{64}$') {
            throw 'Gecersiz inceleme hash ayari; ozel kod dosyasini derlemeye vermeyin.'
        }
        $reviewDefines = @("--dart-define-from-file=$reviewConfigPath")
    }
    & $Flutter build appbundle --release --no-pub "--dart-define-from-file=$publicConfig" @reviewDefines @billingDefines --dart-define=DEMO_ACCESS_ENABLED=true
    if ($LASTEXITCODE -ne 0) { throw 'Imzali lisans testi paketi olusturulamadi.' }
    [xml]$manifest = Get-Content -Raw -LiteralPath 'build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml'
    $androidNs = 'http://schemas.android.com/apk/res/android'
    if ($manifest.manifest.package -ne 'com.serenaedtech.kaymakam' -or
        $manifest.manifest.GetAttribute('versionCode',$androidNs) -ne $version.Groups[2].Value -or
        $manifest.manifest.GetAttribute('versionName',$androidNs) -ne $version.Groups[1].Value -or
        $manifest.manifest.application.GetAttribute('usesCleartextTraffic',$androidNs) -ne 'false') {
        throw 'Derlenen manifest kimligi/surumu/HTTPS ayari uyusmuyor.'
    }
    $permissions = @($manifest.manifest.'uses-permission' | ForEach-Object { $_.GetAttribute('name',$androidNs) })
    if ($permissions -notcontains 'android.permission.INTERNET' -or $permissions -notcontains 'com.android.vending.BILLING') {
        throw 'Derlenen pakette internet/faturalandirma izni eksik.'
    }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip = [IO.Compression.ZipFile]::OpenRead($bundle)
    try {
        if (@($zip.Entries | Where-Object { $_.FullName -match '(?i)(\.jks$|\.keystore$|key\.properties$|service.account.*\.json$)' }).Count -gt 0) {
            throw 'Pakette yayinlanmamasi gereken dosya adi bulundu.'
        }
        $entry = $zip.GetEntry('base/assets/flutter_assets/assets/content/approved-kaymakam.json')
        if ($null -eq $entry) { throw 'Onayli icerik paketi AAB icinde yok.' }
        $stream = $entry.Open()
        $sha = [Security.Cryptography.SHA256]::Create()
        try { $packedHash = [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-','') }
        finally { $sha.Dispose(); $stream.Dispose() }
        $sourceHash = (Get-FileHash -LiteralPath 'assets/content/approved-kaymakam.json' -Algorithm SHA256).Hash
        if ($packedHash -ne $sourceHash) { throw 'AAB icerigi onayli kaynakla uyusmuyor.' }
        $preparedEntry = $zip.GetEntry('base/assets/flutter_assets/assets/content/prepared-mocks-v1.json')
        if ($null -eq $preparedEntry) { throw 'Hazir deneme kimlikleri AAB icinde yok.' }
        $preparedStream = $preparedEntry.Open()
        $preparedSha = [Security.Cryptography.SHA256]::Create()
        try { $preparedPackedHash = [BitConverter]::ToString($preparedSha.ComputeHash($preparedStream)).Replace('-','') }
        finally { $preparedSha.Dispose(); $preparedStream.Dispose() }
        $preparedSourceHash = (Get-FileHash -LiteralPath 'assets/content/prepared-mocks-v1.json' -Algorithm SHA256).Hash
        if ($preparedPackedHash -ne $preparedSourceHash) { throw 'AAB hazir deneme kimlikleri kaynakla uyusmuyor.' }
    } finally { $zip.Dispose() }
    $jdk = 'C:\Program Files\Android\Android Studio\jbr\bin'
    $signatureResult = & (Join-Path $jdk 'jarsigner.exe') -verify $bundle
    if ($LASTEXITCODE -ne 0) {
        $signatureResult | Write-Output
        throw 'AAB imza dogrulamasi basarisiz.'
    }
    Write-Output 'jarsigner: dogrulama basarili.'
    if (($signatureResult -join "`n") -match 'Warning:') {
        Write-Output 'JDK sertifika/zaman damgasi/JarInputStream uyari notlari var; docs/play-license-test-0.1.2.md belgesine bakin.'
    }
    $certificate = & (Join-Path $jdk 'keytool.exe') -printcert -jarfile $bundle
    if ($LASTEXITCODE -ne 0 -or ($certificate -join "`n") -notmatch '35:6C:D6:38:14:05:80:19:5D:C1:57:24:91:84:74:2F:5D:F7:1A:12:28:2D:B8:8A:E0:D9:CE:01:4C:85:4E:E2') {
        throw 'Upload sertifikasi onceki Play paketinin imzasiyla uyusmuyor.'
    }
    Write-Output "Lisans testi paketi: $($version.Groups[1].Value)+$($version.Groups[2].Value)"
    Write-Output "Dosya: $bundle"
    Write-Output "SHA256: $((Get-FileHash -LiteralPath $bundle -Algorithm SHA256).Hash)"
    Write-Output 'Kimlik, imza, HTTPS izinleri ve onayli icerik dogrulandi.'
    if ($Live) {
        Write-Output 'CANLI ODEME ADAYI: Gercek tahsilat yapabilir. Play yuklemesi/yayin islemi yapilmadi.'
    } else {
        Write-Output 'Play yuklemesi veya urun/sunucu etkinlestirmesi yapilmadi. Yalniz dahili/kapali test icindir.'
    }
} finally { Pop-Location }
