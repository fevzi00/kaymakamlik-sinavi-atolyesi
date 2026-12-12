param(
    [string]$SourceFile = "$PSScriptRoot/../apps/kaymakam_app/branding/app-icon-full-bleed.png",
    [ValidateSet('All', 'iOS', 'Store')][string]$Target = 'All',
    [switch]$Check
)

# Mechanical launcher asset build from the approved full-bleed master.
# Preserve the complete logo. No package/signing changes or SPL writes.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$app = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../apps/kaymakam_app'))
$source = [Drawing.Bitmap]::new((Resolve-Path -LiteralPath $SourceFile).Path)
try {
    if ($source.Width -ne $source.Height -or $source.Width -lt 1024) {
        throw 'A square PNG of at least 1024 pixels is required.'
    }
    function Write-Icon([string]$Path, [int]$Pixels, [bool]$Adaptive = $false) {
        $format = if ($Adaptive) { [Drawing.Imaging.PixelFormat]::Format32bppArgb } else { [Drawing.Imaging.PixelFormat]::Format24bppRgb }
        $bitmap = [Drawing.Bitmap]::new($Pixels, $Pixels, $format)
        try {
            $graphics = [Drawing.Graphics]::FromImage($bitmap)
            try {
                $graphics.Clear($(if ($Adaptive) { [Drawing.Color]::Transparent } else { [Drawing.ColorTranslator]::FromHtml('#075437') }))
                $graphics.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                $graphics.PixelOffsetMode = [Drawing.Drawing2D.PixelOffsetMode]::HighQuality
                $graphics.CompositingQuality = [Drawing.Drawing2D.CompositingQuality]::HighQuality
                # Adaptive launchers expose a central 72dp mask. Fit the complete
                # source to 66dp of the 108dp layer so the text is not edge-cropped.
                $side = if ($Adaptive) { [int][Math]::Round($Pixels * 66 / 108) } else { $Pixels }
                $offset = [int][Math]::Floor(($Pixels - $side) / 2)
                $graphics.DrawImage($source, [Drawing.Rectangle]::new($offset, $offset, $side, $side))
            } finally { $graphics.Dispose() }
            $memory = [IO.MemoryStream]::new()
            try {
                $bitmap.Save($memory, [Drawing.Imaging.ImageFormat]::Png)
                $expected = $memory.ToArray()
                if ($Check) {
                    if (-not (Test-Path -LiteralPath $Path -PathType Leaf) -or
                        [Convert]::ToBase64String([IO.File]::ReadAllBytes($Path)) -cne [Convert]::ToBase64String($expected)) {
                        throw "Launcher asset differs from the supplied artwork: $Path"
                    }
                } else {
                    $null = New-Item -ItemType Directory -Path ([IO.Path]::GetDirectoryName($Path)) -Force
                    [IO.File]::WriteAllBytes($Path, $expected)
                }
            } finally { $memory.Dispose() }
        } finally { $bitmap.Dispose() }
    }
    if ($Target -eq 'All') {
        foreach ($density in @(@('mdpi',48,108), @('hdpi',72,162), @('xhdpi',96,216), @('xxhdpi',144,324), @('xxxhdpi',192,432))) {
            $directory = Join-Path $app "android/app/src/main/res/mipmap-$($density[0])"
            Write-Icon (Join-Path $directory 'ic_launcher.png') $density[1]
            Write-Icon (Join-Path $directory 'ic_launcher_foreground.png') $density[2] $true
        }
    }
    if ($Target -ne 'Store') {
        $iosDirectory = Join-Path $app 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
        $catalog = Get-Content -Raw -LiteralPath (Join-Path $iosDirectory 'Contents.json') | ConvertFrom-Json
        foreach ($entry in $catalog.images | Sort-Object filename -Unique) {
            $pixels = [int]([double]($entry.size.Split('x')[0]) * [double]($entry.scale.TrimEnd('x')))
            Write-Icon (Join-Path $iosDirectory $entry.filename) $pixels
        }
    }
    if ($Target -ne 'iOS') { Write-Icon (Join-Path $app 'branding/play-store-icon.png') 512 }
    Write-Output $(if ($Check) { "Kaymakam $Target icon assets match the source." } else { "Kaymakam $Target icon assets generated. No app build, signing, upload or publication performed." })
} finally { $source.Dispose() }
