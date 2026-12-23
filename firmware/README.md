# Firmware for the USB installer

## How to publish a new version (no code push)

1. In the private `analysis` project, build box A, box B, and LittleFS.
2. On GitHub → **Releases** → **Draft a new release**.
3. Create a tag (example: `v1.2.0`).
4. Attach **exactly these three file names** (names must match):

| File uploaded to the Release | Meaning |
|---|---|
| `firmware_a.bin` | App for box A (from `.pio/build/esp_a/firmware.bin`) |
| `firmware_b.bin` | App for box B (from `.pio/build/esp_b/firmware.bin`) |
| `littlefs.bin` | UI filesystem (from `.pio/build/esp_a/littlefs.bin`) |

5. Publish the release.

A GitHub Action then builds the full web images and updates this `firmware/` folder on `main`. After 1–3 minutes, [install.html](https://jowhit.github.io/VibrationAnalyser-UI/install.html) serves that release.

Do **not** rename the assets. The workflow looks for those exact names.

## Optional local path

```powershell
.\scripts\copy-firmware.ps1
git add firmware
git commit -m "Update firmware binaries"
git push
```

## Files used by the installer

| File | Role |
|---|---|
| `bootloader.bin` @ `0x0` | ESP32-S3 bootloader (DIO) |
| `partitions.bin` @ `0x8000` | Partition table |
| `boot_app0.bin` @ `0xE000` | OTA data init |
| `firmware_a.bin` / `firmware_b.bin` @ `0x10000` | App A / B |
| `littlefs.bin` @ `0x1F0000` | Web UI |
| `firmware_*_factory.bin` | Full merged images kept for reference; the web installer does **not** use them, because a merge fills NVS (`0x9000`) with `0xFF` and would erase saved Wi‑Fi even when “Erase device” is unchecked |
