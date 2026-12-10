# Copie les .bin compilés du projet privé analysis vers firmware/ (dépôt public).
# Usage, depuis VibrationAnalyser-UI :
#   .\scripts\copy-firmware.ps1
$ErrorActionPreference = "Stop"

$ui = Split-Path -Parent $PSScriptRoot
$analysis = Join-Path (Split-Path -Parent $ui) "analysis"
$dest = Join-Path $ui "firmware"
New-Item -ItemType Directory -Force -Path $dest | Out-Null

$map = @(
  @{ Src = ".pio\build\esp_a\firmware.bin"; Dst = "firmware_a.bin" },
  @{ Src = ".pio\build\esp_b\firmware.bin"; Dst = "firmware_b.bin" },
  @{ Src = ".pio\build\esp_a\littlefs.bin"; Dst = "littlefs.bin" },
  # littlefs.bin est commun aux boîtiers A et B (offset 0x1F0000).
  @{ Src = ".pio\build\esp_a\bootloader.bin"; Dst = "bootloader.bin" },
  @{ Src = ".pio\build\esp_a\partitions.bin"; Dst = "partitions.bin" }
)

foreach ($item in $map) {
  $src = Join-Path $analysis $item.Src
  if (-not (Test-Path $src)) { throw "Manque $src — compile d'abord le projet analysis." }
  Copy-Item $src (Join-Path $dest $item.Dst) -Force
  Write-Host "OK $($item.Dst) ($((Get-Item (Join-Path $dest $item.Dst)).Length) octets)"
}
