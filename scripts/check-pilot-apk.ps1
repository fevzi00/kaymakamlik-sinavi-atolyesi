param([string]$ApkPath = "$PSScriptRoot/../apps/kaymakam_app/build/app/outputs/flutter-apk/app-debug.apk")
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::OpenRead((Resolve-Path -LiteralPath $ApkPath))
try {
    $entry = $archive.GetEntry('assets/flutter_assets/packages/pilot_content/assets/constitution.json')
    if ($null -eq $entry) { throw 'Pilot asset is missing from the APK.' }
    $reader = [System.IO.StreamReader]::new($entry.Open())
    try { $content = $reader.ReadToEnd() } finally { $reader.Dispose() }
    $source = Get-Content -Raw -Encoding utf8 -LiteralPath "$PSScriptRoot/../packages/pilot_content/assets/constitution.json"
    if ($content.Replace("`r`n", "`n") -cne $source.Replace("`r`n", "`n")) { throw 'APK pilot differs from the shared source.' }
    $parsed = $content | ConvertFrom-Json
    if ($parsed.questions.Count -ne 25) { throw 'Expected 25 pilot questions.' }
    Write-Output 'PASS: APK contains all 25 pilot questions and matches the shared source.'
} finally { $archive.Dispose() }
