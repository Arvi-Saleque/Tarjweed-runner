<#
  Doel's Bangla voice lines with text-to-speech, made on YOUR OWN PC.

  Reads docs/voice-lines-bn.tsv (id <TAB> Bangla text) and writes one WAV per
  line into assets/Audio/voice_bn/<id>.wav, where the game plays it. Bangla
  only: the 28 Arabic letter sounds are never made here.

  The API key is read from an environment variable on this PC and is never
  written to any file:
      Cartesia:  $env:CARTESIA_API_KEY
      Gemini:    $env:GEMINI_API_KEY   (Google AI Studio key)

  Examples (PowerShell, in the project folder):
      .\tools\generate_voice_lines.ps1 -Provider cartesia -ListVoices
      .\tools\generate_voice_lines.ps1 -Provider cartesia -Sample
      .\tools\generate_voice_lines.ps1 -Provider gemini -Sample -Voice Leda
      .\tools\generate_voice_lines.ps1 -Provider gemini -Voice Leda      (all lines)
      .\tools\generate_voice_lines.ps1 -Provider cartesia -Voice <id> -Only journey_hello,celebrate -Force

  -Sample makes 5 lines into voice_samples\<provider>\ (not into the game) so
  you can listen and choose. Without -Sample every line goes into the game;
  lines that already have a file are skipped unless -Force is given.
  See docs/voice-generation.md.
#>
param(
    [ValidateSet("cartesia", "gemini")][string]$Provider = "gemini",
    [string]$Voice = "",
    [switch]$Sample,
    [switch]$ListVoices,
    [string[]]$Only = @(),
    [switch]$Force,
    [string]$Style = "cheerful, warm and gentle; a friendly Bangladeshi big sister talking slowly and clearly to a 5 year old child",
    [double]$Speed = 0.92
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$tsv = Join-Path $root "docs\voice-lines-bn.tsv"
$outDir = Join-Path $root "assets\Audio\voice_bn"
$sampleIds = @("journey_hello", "right_3", "hint_offer", "act_fishing", "celebrate")
$cartesiaVersion = "2026-08-14"
$cartesiaModel = "sonic-3.6"
$geminiModel = "gemini-3.8-flash-tts"

function Get-Key([string]$name) {
    $value = [Environment]::GetEnvironmentVariable($name, "Process")
    if (-not $value) { $value = [Environment]::GetEnvironmentVariable($name, "User") }
    if (-not $value) {
        Write-Host "The key is missing. Set it for this window first (it stays in memory only):" -ForegroundColor Yellow
        Write-Host "    `$env:$name = Read-Host 'Paste the key'" -ForegroundColor Yellow
        exit 1
    }
    return $value
}

function Read-Lines {
    $rows = @()
    foreach ($line in [System.IO.File]::ReadAllLines($tsv, [System.Text.Encoding]::UTF8)) {
        if (-not $line.Trim()) { continue }
        $parts = $line.Split("`t", 2)
        if ($parts.Count -eq 2) { $rows += [pscustomobject]@{ Id = $parts[0]; Text = $parts[1] } }
    }
    return $rows
}

function Post-Json([string]$url, [hashtable]$headers, $body) {
    $json = $body | ConvertTo-Json -Depth 12 -Compress
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($json)
    return Invoke-WebRequest -Uri $url -Method Post -Headers $headers -ContentType "application/json; charset=utf-8" -Body $bytes -UseBasicParsing
}

## Adds a WAV header to raw 16-bit mono PCM.
function Wrap-Wav([byte[]]$pcm, [int]$rate) {
    $ms = New-Object System.IO.MemoryStream
    $w = New-Object System.IO.BinaryWriter($ms)
    $w.Write([System.Text.Encoding]::ASCII.GetBytes("RIFF")); $w.Write([int](36 + $pcm.Length))
    $w.Write([System.Text.Encoding]::ASCII.GetBytes("WAVEfmt ")); $w.Write([int]16); $w.Write([int16]1); $w.Write([int16]1)
    $w.Write([int]$rate); $w.Write([int]($rate * 2)); $w.Write([int16]2); $w.Write([int16]16)
    $w.Write([System.Text.Encoding]::ASCII.GetBytes("data")); $w.Write([int]$pcm.Length); $w.Write($pcm)
    $w.Flush()
    return $ms.ToArray()
}

## Finds the first long base64 "data" string anywhere in the reply.
function Find-AudioData($node) {
    if ($null -eq $node) { return $null }
    if ($node -is [string]) { return $null }
    if ($node -is [System.Collections.IEnumerable] -and -not ($node -is [System.Management.Automation.PSCustomObject])) {
        foreach ($item in $node) { $found = Find-AudioData $item; if ($found) { return $found } }
        return $null
    }
    foreach ($prop in $node.PSObject.Properties) {
        if ($prop.Name -eq "data" -and $prop.Value -is [string] -and $prop.Value.Length -gt 200) { return $prop.Value }
        $found = Find-AudioData $prop.Value
        if ($found) { return $found }
    }
    return $null
}

# --- Cartesia ----------------------------------------------------------------

function Cartesia-Voices([string]$key) {
    $headers = @{ "Authorization" = "Bearer $key"; "Cartesia-Version" = $cartesiaVersion }
    $reply = Invoke-RestMethod -Uri "https://api.cartesia.ai/voices?language=bn&limit=100" -Headers $headers -Method Get
    return $reply.data
}

function Cartesia-Speak([string]$key, [string]$voiceId, [string]$text) {
    $headers = @{ "Authorization" = "Bearer $key"; "Cartesia-Version" = $cartesiaVersion }
    $body = @{
        model_id = $cartesiaModel; transcript = $text; voice = @{ id = $voiceId }; language = "bn"
        output_format = @{ container = "wav"; encoding = "pcm_s16le"; sample_rate = 44100 }
        generation_config = @{ speed = $Speed; emotion = "content" }
    }
    $reply = Post-Json "https://api.cartesia.ai/tts/bytes" $headers $body
    return [byte[]]$reply.Content
}

# --- Gemini (Google AI Studio) -----------------------------------------------

function Gemini-Speak([string]$key, [string]$voiceName, [string]$text) {
    $headers = @{ "x-goog-api-key" = $key }
    $body = @{
        model = $geminiModel
        input = @(@{ type = "user_input"; content = @(@{ type = "text"; text = $text
            annotations = @(@{ type = "speech_metadata"; style = $Style }) }) })
        response_format = @{ type = "audio"; mime_type = "audio/wav"; sample_rate = 24000 }
        generation_config = @{ speech_config = @(@{ voice = $voiceName }) }
    }
    $reply = Post-Json "https://generativelanguage.googleapis.com/v1beta/interactions" $headers $body
    $parsed = $reply.Content | ConvertFrom-Json
    $data = Find-AudioData $parsed
    if (-not $data) { throw "No audio in the reply: $($reply.Content.Substring(0, [Math]::Min(400, $reply.Content.Length)))" }
    $bytes = [Convert]::FromBase64String($data)
    if ($bytes.Length -lt 4 -or [System.Text.Encoding]::ASCII.GetString($bytes, 0, 4) -ne "RIFF") {
        $bytes = Wrap-Wav $bytes 24000
    }
    return $bytes
}

# --- Main --------------------------------------------------------------------

$keyName = if ($Provider -eq "cartesia") { "CARTESIA_API_KEY" } else { "GEMINI_API_KEY" }
$key = Get-Key $keyName

if ($ListVoices) {
    if ($Provider -eq "cartesia") {
        foreach ($v in Cartesia-Voices $key) { "{0}  {1}  [{2}]  {3}" -f $v.id, $v.name, $v.gender, $v.description }
    } else {
        "Gemini voices (any of them can speak Bangla): Leda (youthful), Achird (friendly), Puck (upbeat), Sulafat (warm),"
        "Aoede (breezy), Vindemiatrix (gentle), Zephyr (bright), Laomedeia (upbeat), Sadachbia (lively), Kore (firm)."
    }
    exit 0
}

if (-not $Voice) {
    if ($Provider -eq "gemini") { $Voice = "Leda" }
    else {
        $voices = @(Cartesia-Voices $key)
        $pick = $voices | Where-Object { $_.gender -eq "feminine" } | Select-Object -First 1
        if (-not $pick) { $pick = $voices | Select-Object -First 1 }
        if (-not $pick) { Write-Host "Cartesia lists no Bangla voice for this account." -ForegroundColor Red; exit 1 }
        $Voice = $pick.id
        Write-Host ("Using Cartesia voice {0} ({1}). Pick another with -Voice <id> (see -ListVoices)." -f $pick.name, $pick.id)
    }
}

$rows = Read-Lines
if ($Sample) {
    $rows = $rows | Where-Object { $sampleIds -contains $_.Id }
    $target = Join-Path $root ("voice_samples\" + $Provider + "_" + ($Voice -replace '[^A-Za-z0-9_-]', ''))
    New-Item -ItemType Directory -Force -Path (Join-Path $root "voice_samples") | Out-Null
    Set-Content -Path (Join-Path $root "voice_samples\.gdignore") -Value "" -Encoding ascii
} else {
    $target = $outDir
    if ($Only.Count -gt 0) { $rows = $rows | Where-Object { $Only -contains $_.Id } }
}
New-Item -ItemType Directory -Force -Path $target | Out-Null

$made = 0; $skipped = 0; $failed = 0
foreach ($row in $rows) {
    $file = Join-Path $target ($row.Id + ".wav")
    $others = @("ogg", "mp3") | ForEach-Object { Join-Path $target ($row.Id + "." + $_) } | Where-Object { Test-Path $_ }
    if (-not $Sample -and -not $Force -and ((Test-Path $file) -or $others)) { $skipped++; continue }
    try {
        $bytes = if ($Provider -eq "cartesia") { Cartesia-Speak $key $Voice $row.Text } else { Gemini-Speak $key $Voice $row.Text }
        [System.IO.File]::WriteAllBytes($file, $bytes)
        # The game plays .ogg before .wav, so the new file replaces the old voice.
        if (-not $Sample) { $others | ForEach-Object { Remove-Item -Force $_; Remove-Item -Force ($_ + ".import") -ErrorAction SilentlyContinue } }
        $made++
        Write-Host ("ok   {0}" -f $row.Id)
        Start-Sleep -Milliseconds 400
    } catch {
        $failed++
        Write-Host ("FAIL {0}: {1}" -f $row.Id, $_.Exception.Message) -ForegroundColor Red
    }
}
Write-Host ""
Write-Host ("Made {0}, skipped {1} (already there), failed {2}. Folder: {3}" -f $made, $skipped, $failed, $target)
if ($Sample) { Write-Host "Listen to the 5 samples, then run again without -Sample (same -Provider and -Voice) to make every line." }
else { Write-Host "Open the project in Godot once so it imports the new sounds, then play." }
