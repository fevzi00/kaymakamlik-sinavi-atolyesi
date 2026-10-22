param([switch]$PrepareOnly, [switch]$VerifyOnly)

$ErrorActionPreference = 'Stop'
$projectRef = 'hblatgplacvdaaokxiwr'
$workspace = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$cli = (Get-Command supabase.cmd -ErrorAction Stop).Source
Push-Location $workspace
try {
    $preparedJson = & node (Join-Path $PSScriptRoot 'prepare-play-backend.mjs')
    if ($LASTEXITCODE -ne 0) { throw 'Odeme SQL dosyasi hazirlanamadi.' }
    $prepared = $preparedJson | ConvertFrom-Json
    if ($prepared.projectRef -ne $projectRef) { throw 'Proje kimligi uyusmuyor.' }
    Write-Output "Hedef proje: $projectRef"
    Write-Output "Hazir SQL: $($prepared.path)"
    if ($PrepareOnly) { Write-Output 'Yalniz yerel hazirlik tamamlandi. Uzak degisiklik yok.'; return }

    # Account token stays in Supabase's credential storage, never in this script.
    $projectsRaw = & $cli projects list --output json
    if ($LASTEXITCODE -ne 0) { throw 'Supabase oturumu gerekli. Kendi terminalinde supabase.cmd login calistirip yeniden dene.' }
    $projects = $projectsRaw | ConvertFrom-Json
    if (-not (@($projects) | Where-Object { $_.id -eq $projectRef })) {
        throw 'Bu Supabase hesabinda hedef proje gorunmuyor. Dogru hesabi secin.'
    }
    # List metadata only. The CLI does not return secret values.
    $secretsRaw = & $cli secrets list --project-ref $projectRef --output json
    if ($LASTEXITCODE -ne 0) { throw 'Secret adlari kontrol edilemedi.' }
    $secretNames = @(($secretsRaw | ConvertFrom-Json) | ForEach-Object { $_.name })
    if ($secretNames -notcontains 'GOOGLE_PLAY_SERVICE_ACCOUNT_JSON') { throw 'Google Play secret eksik.' }

    # One SQL transaction; no db push, seed, reset, linked-project inference or
    # unrelated migration history changes. A repeat invocation preserves records.
    if (-not $VerifyOnly) {
        & $cli db query --linked --project-ref $projectRef --file $prepared.path
        if ($LASTEXITCODE -ne 0) { throw 'Odeme SQL kurulumu tamamlanamadi. Islev dagitilmadi.' }
        & $cli functions deploy verify-play-purchase --project-ref $projectRef --use-api
        if ($LASTEXITCODE -ne 0) { throw 'Odeme tablolari hazir ancak islev dagitimi basarisiz. Ayni betik yeniden calistirilabilir.' }
        foreach ($functionName in @('play-notifications', 'play-reconcile')) {
            & $cli functions deploy $functionName --project-ref $projectRef --use-api
            if ($LASTEXITCODE -ne 0) { throw "Islev dagitimi basarisiz: $functionName. Canli satisi acmayin." }
        }
    }

    # Negative smoke check: no user, receipt, purchase, or real payment created.
    $status = 0
    $body = ''
    try {
        $response = Invoke-WebRequest -Uri "https://$projectRef.supabase.co/functions/v1/verify-play-purchase" -Method Post -ContentType 'application/json' -Body '{}' -UseBasicParsing -TimeoutSec 20
        $status = [int]$response.StatusCode
        $body = $response.Content
    } catch {
        if ($null -eq $_.Exception.Response) { throw 'Islevin HTTP kontrolu yapilamadi.' }
        $status = [int]$_.Exception.Response.StatusCode
        $body = $_.ErrorDetails.Message
        # Windows PowerShell 5.1 may leave ErrorDetails empty for HTTP 503/401.
        if ([string]::IsNullOrWhiteSpace($body)) {
            if ($_.Exception.Response.PSObject.Methods.Name -contains 'GetResponseStream') {
                $reader = New-Object IO.StreamReader($_.Exception.Response.GetResponseStream())
                try { $body = $reader.ReadToEnd() } finally { $reader.Dispose() }
            } elseif ($null -ne $_.Exception.Response.Content) {
                $body = $_.Exception.Response.Content.ReadAsStringAsync().GetAwaiter().GetResult()
            }
        }
    }
    $payload = $body | ConvertFrom-Json
    if (!(($status -eq 503 -and $payload.error -eq 'purchase_verification_disabled') -or
          ($status -eq 400 -and $payload.error -eq 'invalid_request'))) {
        throw 'Makbuzsuz istek beklenen sekilde reddedilmedi. Satisa gecmeyin.'
    }
    if ($VerifyOnly) {
        Write-Output 'Islevin makbuzsuz istegi reddettigi dogrulandi; uzak degisiklik yapilmadi.'
    } else {
        Write-Output 'Hesapsiz odeme semasi ve verify-play-purchase kuruldu; makbuzsuz istek reddedildi.'
    }
    Write-Output 'Bu betik test/canli satis bayraklarini degistirmez. RTDN, zamanlanmis iade kontrolu ve cihaz testi ayrica gereklidir.'
} finally { Pop-Location }
