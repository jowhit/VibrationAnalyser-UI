# Images pour l’installateur USB (ESP Web Tools)

| Fichier | Rôle |
|---|---|
| `firmware_a_factory.bin` | Image complète A (offset 0) — utilisée par le bouton Installer A |
| `firmware_b_factory.bin` | Image complète B (offset 0) — utilisée par le bouton Installer B |
| `littlefs.bin` | UI seule (offset `0x1F0000`) — bouton LittleFS |
| `firmware_*_merged.bin` | App sans LittleFS (référence / debug) |
| `firmware_a.bin` / `firmware_b.bin` | Apps brutes (entrées du merge) |

Après compilation dans `analysis` :

```powershell
.\scripts\copy-firmware.ps1
git add firmware
git commit -m "Update firmware binaries"
git push
```

Les boutons web A/B pointent vers `*_factory.bin`. Remplacer seulement un `.bin` brut sans relancer le script ne met pas à jour l’installateur.
