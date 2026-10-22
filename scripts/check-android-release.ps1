param(
    [string]$Flutter = 'C:\dev\flutter\bin\flutter.bat',
    [switch]$BuildBundle
)

# Read-only with respect to source, content and user records. Flutter/Gradle write
# build/cache outputs only. Never creates keys, changes identity or uploads.
$ErrorActionPreference = 'Stop'
$appDirectory = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../apps/kaymakam_app'))
if (-not (Test-Path -LiteralPath $Flutter -PathType Leaf)) {
    throw 'Flutter bulunamadi. -Flutter parametresiyle flutter.bat yolunu verin.'
}
Push-Location $appDirectory
try {
    & $Flutter pub get
    if ($LASTEXITCODE -ne 0) { throw 'Bagimliliklar hazirlanamadi.' }
    & $Flutter analyze --no-pub
    if ($LASTEXITCODE -ne 0) { throw 'Kod analizi basarisiz.' }
    & $Flutter test --no-pub
    if ($LASTEXITCODE -ne 0) { throw 'Testler basarisiz.' }
    if ($BuildBundle) {
        if (-not (Test-Path -LiteralPath 'android/key.properties' -PathType Leaf)) {
            throw 'Yayin kimligi ve imza eksik. docs/android-release-setup.md belgesine bakin.'
        }
        & $Flutter build appbundle --release --no-pub
        if ($LASTEXITCODE -ne 0) { throw 'Imzali AAB olusturulamadi.' }
        Write-Output 'AAB olusturuldu. Bu sonuc magazaya yukleme veya yayin onayi degildir.'
    } else {
        & $Flutter build apk --debug --no-pub
        if ($LASTEXITCODE -ne 0) { throw 'Android test derlemesi basarisiz.' }
        Write-Output 'Kod testleri ve debug APK tamam. Magaza, odeme ve gizlilik kontrolleri ayridir.'
    }
} finally {
    Pop-Location
}
