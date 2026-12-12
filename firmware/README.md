# Images pour l’installateur USB (ESP Web Tools)

Les boutons A/B sur `install.html` lisent ces fichiers (chemins fixes dans les manifestes) :

| Fichier | Rôle |
|---|---|
| `firmware_a_merged.bin` | Image web A (offset 0) — bootloader + partitions + boot_app0 + app |
| `firmware_b_merged.bin` | Image web B (offset 0) |
| `littlefs.bin` | Interface UI (offset `0x1F0000`) |
| `firmware_a.bin` / `firmware_b.bin` | Apps brutes (entrées pour le merge) |
| `bootloader.bin` / `partitions.bin` / `boot_app0.bin` | Entrées pour le merge |

Après compilation dans le projet privé `analysis` :

```powershell
.\scripts\copy-firmware.ps1
git add firmware
git commit -m "Update firmware binaries"
git push
```

Ne remplace pas seulement `firmware_a.bin` sans relancer le script : les boutons web utilisent `*_merged.bin`.
