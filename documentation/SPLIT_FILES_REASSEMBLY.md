# Split Files — Reassembly Guide (100MiB GitHub limit)

7 binaries exceeded GitHub's hard 100MiB file limit. Each was split losslessly into 95,000,000-byte parts (suffix `.part00`, `.part01`, …). The intact originals remain on local disk beside their parts.

## Reassemble
```bash
cat <file>.part0* > <file>          # e.g. cat godot-lib.template_debug.aar.part0* > godot-lib.template_debug.aar
sha256sum <file>                    # verify against table below
```

## SHA256 of originals
| File | MiB | SHA256 (first 12) | Parts |
|---|---|---|---|
| addons/ai/limboai/godot-lib.template_debug.aar | 108.7 | 747b10617d77 | .part00/.part01 |
| addons/ai/limboai/godot-lib.template_release.aar | 99.5 | 1587f1fc42bb | **uploaded whole** (fits) |
| addons/ai/limboai/godot.linuxbsd.editor.x86_64 | 138.1 | d0e8feb5f3b2 | .part00/.part01 |
| addons/tools/networking/godotsteam-templates/macos/macos.zip | 118.4 | 399a14e001e9 | .part00/.part01 |
| addons/tools/networking/godotsteam-templates/win32/godotsteam.472.debug.template.win32.exe | 110.9 | 3b11ff45e5b5 | .part00/.part01 |
| addons/tools/networking/godotsteam-templates/win32/godotsteam.472.template.win32.exe | 119.3 | 7d7945d0baca | .part00/.part01 |
| addons/tools/networking/godotsteam-templates/win64/godotsteam.472.debug.template.win64.exe | 100.3 | 8169d212ef81 | .part00/.part01 |
| addons/tools/networking/godotsteam-templates/win64/godotsteam.472.template.win64.exe | 105.9 | d5684d70f4c8 | .part00/.part01 |

Full-length checksums: `LARGE_FILES_SHA256.txt` in the local backup folder `BACKUPS/UNIVERSAL_LIB_2026-12-10_V2/`.
jacaranda_tree.bin split into parts (reassemble: cat *.part0* > original; sha256 in LARGE_BIN_SHA256.txt)
