#!/usr/bin/env python3
"""Stage local character resources only. No scripts or other files are extracted."""
import argparse
import json
from pathlib import Path
import stat
import struct
import tempfile
from zipfile import BadZipFile, ZipFile

MAX_FILE = 4 * 1024 * 1024
CLIPS = {"Idle", "Walk", "Run", "Wave"}


def read_member(z, name):
    matches = [row for row in z.infolist() if row.filename == name]
    if len(matches) != 1:
        raise ValueError(f"Fichier absent ou présent plusieurs fois : {name}")
    row = matches[0]
    kind = stat.S_IFMT(row.external_attr >> 16)
    if row.is_dir() or kind not in {0, stat.S_IFREG} or row.flag_bits & 1 or not 0 < row.file_size <= MAX_FILE:
        raise ValueError(f"Fichier de modèle non pris en charge : {name}")
    data = z.read(row)
    if len(data) != row.file_size:
        raise ValueError(f"Taille du fichier incohérente : {name}")
    return data


def check_glb(data):
    if len(data) < 28:
        raise ValueError("GLB tronqué")
    ident, version, size, length, kind = struct.unpack_from("<4sIIII", data, 0)
    if ident != b"glTF" or version != 2 or size != len(data) or kind != 0x4E4F534A or not 0 < length <= len(data) - 28:
        raise ValueError("GLB 2.0 invalide")
    obj = json.loads(data[20:20+length])
    if not isinstance(obj, dict) or not obj.get("meshes") or len(obj.get("skins", [])) != 1:
        raise ValueError("Maillage ou squelette absent")
    if any("uri" in entry for key in ("images", "buffers") for entry in obj.get(key, [])):
        raise ValueError("Les ressources du GLB doivent être intégrées au modèle")
    if {a.get("name") for a in obj.get("animations", [])} != CLIPS:
        raise ValueError("Jeu d’animations incomplet")


def check_png(data):
    if not (len(data) >= 33 and data.startswith(b"\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR")):
        raise ValueError("Portrait PNG invalide")
    w, h = struct.unpack_from(">II", data, 16)
    if not 0 < w <= 2048 or not 0 < h <= 2048:
        raise ValueError("Portrait trop grand")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path, help="ZIP privé des 24 habitants, déjà fourni par son propriétaire")
    archive = parser.parse_args().archive
    root = Path(__file__).resolve().parents[1]
    if not (root / "game/project.godot").is_file():
        parser.error("Dépôt Lanterne introuvable")
    destination = root / "game/levels/village/residents/_assets_prives"
    if destination.exists() or destination.is_symlink():
        parser.error("Un lot local existe déjà ; ne pas l’écraser.")
    try:
        # Prepare all files in a temporary directory, then rename in one operation.
        with tempfile.TemporaryDirectory(prefix="lanterne-assets-", dir=destination.parent) as tmp, ZipFile(archive) as z:
            staging = Path(tmp) / "ressources"
            staging.mkdir()
            for index in range(1, 25):
                stem = f"PNJ{index:02}"
                glb = read_member(z, f"Village/Habitants/{stem}.glb")
                png = read_member(z, f"portraits/{stem}.png")
                check_glb(glb)
                check_png(png)
                (staging / (stem + ".glb")).write_bytes(glb)
                (staging / (stem + ".png")).write_bytes(png)
            staging.rename(destination)
    except (OSError, ValueError, TypeError, RuntimeError, AttributeError, BadZipFile) as error:
        parser.exit(2, f"Préparation interrompue : {error}\n")
    print("24 modèles et 24 portraits préparés localement. Aucun script du ZIP copié.")


if __name__ == "__main__":
    main()
