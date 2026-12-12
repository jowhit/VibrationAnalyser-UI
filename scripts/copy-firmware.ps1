# Copie les .bin du projet privé analysis vers firmware/ + images web (merge DIO).
# Usage, depuis VibrationAnalyser-UI :
#   .\scripts\copy-firmware.ps1
$ErrorActionPreference = "Stop"

$ui = Split-Path -Parent $PSScriptRoot
$analysis = Join-Path (Split-Path -Parent $ui) "analysis"
$dest = Join-Path $ui "firmware"
New-Item -ItemType Directory -Force -Path $dest | Out-Null

$py = Join-Path $env:USERPROFILE ".platformio\penv\Scripts\python.exe"
if (-not (Test-Path $py)) { throw "Python PlatformIO introuvable: $py" }

$bootAppSrc = Join-Path $env:USERPROFILE ".platformio\packages\framework-arduinoespressif32\tools\partitions\boot_app0.bin"
if (-not (Test-Path $bootAppSrc)) {
  $found = Get-ChildItem (Join-Path $env:USERPROFILE ".platformio\packages") -Recurse -Filter "boot_app0.bin" -ErrorAction SilentlyContinue | Select-Object -First 1
  if (-not $found) { throw "boot_app0.bin introuvable dans .platformio\packages" }
  $bootAppSrc = $found.FullName
}
Copy-Item $bootAppSrc (Join-Path $dest "boot_app0.bin") -Force
Write-Host "OK boot_app0.bin"

$map = @(
  @{ Src = ".pio\build\esp_a\firmware.bin"; Dst = "firmware_a.bin" },
  @{ Src = ".pio\build\esp_b\firmware.bin"; Dst = "firmware_b.bin" },
  @{ Src = ".pio\build\esp_a\littlefs.bin"; Dst = "littlefs.bin" },
  @{ Src = ".pio\build\esp_a\bootloader.bin"; Dst = "bootloader.bin" },
  @{ Src = ".pio\build\esp_a\partitions.bin"; Dst = "partitions.bin" }
)

foreach ($item in $map) {
  $src = Join-Path $analysis $item.Src
  if (-not (Test-Path $src)) { throw "Manque $src — compile d'abord le projet analysis." }
  Copy-Item $src (Join-Path $dest $item.Dst) -Force
  Write-Host "OK $($item.Dst) ($((Get-Item (Join-Path $dest $item.Dst)).Length) octets)"
}

function Merge-WebImage([string]$fwName, [string]$outName, [switch]$WithFs) {
  $out = Join-Path $dest $outName
  $args = @(
    "--chip", "esp32s3", "merge-bin", "-o", $out,
    "--flash-mode", "dio", "--flash-freq", "80m", "--flash-size", "4MB",
    "0x0", (Join-Path $dest "bootloader.bin"),
    "0x8000", (Join-Path $dest "partitions.bin"),
    "0xe000", (Join-Path $dest "boot_app0.bin"),
    "0x10000", (Join-Path $dest $fwName)
  )
  if ($WithFs) {
    $args += @("0x1F0000", (Join-Path $dest "littlefs.bin"))
  }
  & $py -m esptool @args
  if ($LASTEXITCODE -ne 0) { throw "merge-bin echoue pour $outName" }
  Write-Host "OK $outName ($((Get-Item $out).Length) octets)"
}

# Image app seule (debug / référence)
Merge-WebImage "firmware_a.bin" "firmware_a_merged.bin"
Merge-WebImage "firmware_b.bin" "firmware_b_merged.bin"
# Image complète pour installateur web (après erase : un seul fichier à 0x0)
Merge-WebImage "firmware_a.bin" "firmware_a_factory.bin" -WithFs
Merge-WebImage "firmware_b.bin" "firmware_b_factory.bin" -WithFs
Write-Host "Terminé. Manifestes A/B → *_factory.bin ; LittleFS seul → littlefs.bin."
