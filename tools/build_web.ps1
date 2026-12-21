#requires -Version 7.0
[CmdletBinding()]
param(
    [string]$GodotExe = (Join-Path $PSScriptRoot '..\.tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe'),
    [string]$GameDir = (Join-Path $PSScriptRoot '..\game')
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$build = Join-Path $root 'build\web'
$templates = Join-Path $root '.tools\downloads\Godot_v4.7.2-stable_export_templates.tpz'
$expectedHash = 'ca4d71c4d7b81dfc15d1a98baa07534aa95b03fdda78a0075b06672e1648d2e5f40980c9adc28d23e1b92e732ee7bf3461997aa804af74ec2fcd7a93ccb84079'
$stage = Join-Path $build ('.stage-' + [guid]::NewGuid().ToString('N'))
$sourceGame = (Resolve-Path -LiteralPath $GameDir).Path
$gameCopy = Join-Path $stage 'game'
$export = Join-Path $stage 'export'
$logs = Join-Path $build 'logs'
$engine = (Resolve-Path -LiteralPath $GodotExe).Path
$node = (Get-Command node.exe -CommandType Application | Select-Object -First 1).Source

function Invoke-WebGodot {
    param([string]$Step, [string[]]$Arguments)
    $log = Join-Path $logs "$version-$Step.log"
    & $engine --headless --path $gameCopy --log-file $log @Arguments *> $null
    if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath $log) -or (Select-String -LiteralPath $log -Pattern '(SCRIPT ERROR:|(^|\s)ERROR:)')) {
        throw "$Step fehlgeschlagen. Siehe $log"
    }
}

function Assert-WebBuildPath {
    param([string]$Path)
    $base = [IO.Path]::GetFullPath($build).TrimEnd('\') + '\'
    $candidate = [IO.Path]::GetFullPath($Path)
    if (!$candidate.StartsWith($base, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Pfad außerhalb des Web-Buildordners: $Path"
    }
    if ((Test-Path -LiteralPath $Path) -and (Get-Item -LiteralPath $Path -Force).LinkType) {
        throw "Verknüpfung im Buildordner: $Path"
    }
}

function New-ShopThumbnails {
    param([string]$GameDir, [string]$Export)
    Add-Type -AssemblyName System.Drawing
    foreach ($world in @('alltag', 'magie', 'titel', 'leselicht')) {
        $image = switch ($world) {
            'titel' { 'titel' }
            'leselicht' { 'zauber-shelf' }
            default { "stadt-$world" }
        }
        $width = switch ($world) {
            'titel' { 1080 }
            'leselicht' { 900 }
            default { 480 }
        }
        $source = [Drawing.Image]::FromFile((Join-Path $gameDir "assets/$image.png"))
        $thumb = [Drawing.Bitmap]::new($width, [int]($width * $source.Height / $source.Width))
        $graphics = [Drawing.Graphics]::FromImage($thumb)
        try {
            $graphics.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $graphics.DrawImage($source, 0, 0, $thumb.Width, $thumb.Height)
            $thumb.Save((Join-Path $export "index.$world.jpg"), [Drawing.Imaging.ImageFormat]::Jpeg)
        } finally {
            $graphics.Dispose()
            $thumb.Dispose()
            $source.Dispose()
        }
    }
}

$engineVersion = (& $engine --version | Out-String).Trim()
if ($LASTEXITCODE -ne 0 -or $engineVersion -notmatch '^4\.7\.2\.stable\.official\.[a-f0-9]+$') {
    throw "Godot 4.7.2 Standard erwartet. Gefunden: $engineVersion"
}
$settings = Get-Content -LiteralPath (Join-Path $sourceGame 'project.godot') -Raw -Encoding utf8
if ($settings -notmatch '(?m)^config/version="(\d+\.\d+\.\d+)"\r?$') { throw 'Ungültige Spielversion.' }
$version = $Matches[1]
$name = "EinShopZweiWelten-$version"
$release = Join-Path $build $name
$package = Join-Path $stage 'package'
$zip = "$name-web.zip"
if (!(Test-Path -LiteralPath $templates -PathType Leaf)) { throw 'Vorlagenarchiv fehlt. Bitte zuerst tools/setup_godot.ps1 ausführen.' }
if ((Get-FileHash -LiteralPath $templates -Algorithm SHA512).Hash -ne $expectedHash) { throw 'Prüfsumme des Vorlagenarchivs stimmt nicht.' }

try {
    New-Item -ItemType Directory -Force -Path $gameCopy, $export, $logs | Out-Null
    $archive = [IO.Compression.ZipFile]::OpenRead($templates)
    try {
        foreach ($kind in @('debug','release')) {
            $template = "web_nothreads_$kind.zip"
            $entry = $archive.GetEntry("templates/$template")
            if (!$entry) { throw "Webvorlage fehlt: $template" }
            [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, (Join-Path $stage $template))
        }
    } finally { $archive.Dispose() }

    foreach ($item in @('project.godot','assets','scripts','scenes','ui')) {
        Copy-Item -LiteralPath (Join-Path $sourceGame $item) -Destination $gameCopy -Recurse
    }
    Copy-Item -LiteralPath (Join-Path $root 'web\export_presets.cfg') -Destination $gameCopy
    $images = Get-ChildItem -LiteralPath (Join-Path $gameCopy 'assets') -Filter '*.png' -Recurse -File
    foreach ($image in $images) {
        $path = "$($image.FullName).import"
        $data = Get-Content -LiteralPath $path -Encoding utf8 -Raw
        if (!$data.Contains('compress/mode=') -or !$data.Contains('compress/lossy_quality=')) {
            throw "Importeinstellungen fehlen: $path"
        }
        $data = $data -replace '(?m)^compress/mode=\d+', 'compress/mode=1'
        $data = $data -replace '(?m)^compress/lossy_quality=[\d.]+', 'compress/lossy_quality=0.85'
        # The web canvas uses an 856 px wide shop pane at the design size.
        # Keep a generous margin for full screen. Portrait atlases retain
        # their original dimensions so their cells remain pixel aligned.
        if ($image.Name -match '^(fest-|jahr-|wochenmarkt-|stadt-|werkstatt[.-]|omas-(erinnerung|auftrag)\.|werkbank\.|zauber-|farnblatt\.)') {
            $data = $data -replace '(?m)^process/size_limit=\d+', 'process/size_limit=1200'
        } elseif ($image.Name -match '^(guest-.*|troedler)\.png$') {
            $data = $data -replace '(?m)^process/size_limit=\d+', 'process/size_limit=720'
        }
        Set-Content -LiteralPath $path -Value $data -Encoding utf8NoBOM -NoNewline
    }
    Write-Host "$($images.Count) PNG-Importe in Webkopie angepasst."
    New-ShopThumbnails -GameDir $gameCopy -Export $export
    Invoke-WebGodot -Step 'import' -Arguments @('--editor','--import')
    Invoke-WebGodot -Step 'icons' -Arguments @('--script', (Join-Path $root 'web\export_icons.gd'), '--', $export)
    Invoke-WebGodot -Step 'export' -Arguments @('--export-release', 'Web', (Join-Path $export 'index.html'))
    if (!(Select-String -LiteralPath (Join-Path $export 'index.html') -SimpleMatch 'GODOT_THREADS_ENABLED = false')) {
        throw 'Der Webexport ist nicht ohne Threads konfiguriert.'
    }
    & $node (Join-Path $PSScriptRoot 'package_web.mjs') $export $package $version
    if ($LASTEXITCODE -ne 0) { throw 'Webpaket konnte nicht erstellt werden.' }

    $zipFile = Join-Path $stage $zip
    [IO.Compression.ZipFile]::CreateFromDirectory($package, $zipFile, [IO.Compression.CompressionLevel]::Optimal, $false)
    $digest = (Get-FileHash -LiteralPath $zipFile -Algorithm SHA256).Hash.ToLowerInvariant()
    "$digest  $zip" | Set-Content -LiteralPath "$zipFile.sha256" -Encoding ascii
    Assert-WebBuildPath $stage
    Assert-WebBuildPath $release
    Assert-WebBuildPath $package
    $previous = Join-Path $stage 'previous'
    Assert-WebBuildPath $previous
    if (Test-Path -LiteralPath $release) { Move-Item -LiteralPath $release -Destination $previous }
    try {
        Move-Item -LiteralPath $package -Destination $release
    } catch {
        if (Test-Path -LiteralPath $previous) { Move-Item -LiteralPath $previous -Destination $release }
        throw
    }
    foreach ($file in @($zip, "$zip.sha256")) {
        Assert-WebBuildPath (Join-Path $build $file)
        Copy-Item -LiteralPath (Join-Path $stage $file) -Destination (Join-Path $build $file) -Force
    }
    Write-Host "Web-Beta: $release"
    Write-Host "Archiv: $(Join-Path $build $zip)"
    Write-Host "Testserver: node tools/serve_web.mjs $version 8080"
} finally {
    Assert-WebBuildPath $stage
    if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Force -Recurse }
}
