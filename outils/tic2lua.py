#!/usr/bin/env python3
"""Copie le code de chaque cartouche .tic dans lua/<nom>.lua.

  python outils/tic2lua.py           toutes les cartouches
  python outils/tic2lua.py --force   remplace aussi les .lua modifies a la main
  python outils/tic2lua.py --hook    utilise par git avant chaque commit

Les fichiers .tic sont seulement lus, jamais modifies.
"""
import subprocess
import sys
import zlib
from pathlib import Path

RACINE = Path(__file__).resolve().parent.parent
SORTIE = RACINE / "lua"
CODE, CODE_ZIP = 5, 16


def lire_code(chemin):
    data = chemin.read_bytes()
    morceaux, compresse, i = {}, None, 0
    while i + 4 <= len(data):
        genre, banque = data[i] & 31, data[i] >> 5
        taille = data[i + 1] | (data[i + 2] << 8)
        if taille == 0 and genre == CODE:
            taille = 65536
        contenu = data[i + 4:i + 4 + taille]
        if genre == CODE:
            morceaux[banque] = contenu
        elif genre == CODE_ZIP:
            compresse = contenu
        i += 4 + taille
    if morceaux:
        # TIC-80 range les gros programmes de la derniere banque a la premiere
        return b"".join(morceaux[b] for b in sorted(morceaux, reverse=True))
    if compresse:
        return zlib.decompress(compresse)
    return None


def exporter(tic, force):
    """Renvoie False si un .lua modifie a la main aurait ete ecrase."""
    code = lire_code(tic)
    if code is None:
        print(f"pas de code : {tic.name}")
        return True
    lua = SORTIE / (tic.stem + ".lua")
    if lua.exists():
        if lua.read_bytes().replace(b"\r\n", b"\n") == code.replace(b"\r\n", b"\n"):
            return True
        if not force and lua.stat().st_mtime > tic.stat().st_mtime:
            print(f"ATTENTION : lua/{lua.name} est plus recent que {tic.name}, "
                  "il n'est pas remplace (voir README.md).")
            return False
    SORTIE.mkdir(exist_ok=True)
    lua.write_bytes(code)
    print(f"{tic.name} -> lua/{lua.name}")
    return True


def git(*args):
    return subprocess.run(["git", *args], cwd=RACINE, check=True,
                          capture_output=True).stdout


def main():
    force = "--force" in sys.argv
    hook = "--hook" in sys.argv
    if hook:
        noms = git("diff", "--cached", "--name-only", "--diff-filter=ACMR", "-z")
        cartouches = [RACINE / n for n in noms.decode("utf-8").split("\0")
                      if n.lower().endswith(".tic")]
    else:
        cartouches = sorted(RACINE.glob("*.tic"))
    ok = True
    for tic in cartouches:
        if not tic.exists():
            continue
        if exporter(tic, force):
            lua = SORTIE / (tic.stem + ".lua")
            if hook and lua.exists():
                git("add", "--", str(lua))
        else:
            ok = False
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
