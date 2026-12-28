#!/usr/bin/env python3
"""Donne au programme Windows l'icône et le nom de l'application (J58).

Usage : identite-windows.py <programme.exe> <dossier des icônes> <version>
Le dossier contient 16.bgra, 32.bgra… : les pixels de EbiosRMIcone, écrits par paquet.sh.
Remplace sur place, dans l'exécutable de la machine virtuelle Pharo, ses icônes (mêmes
dimensions, donc même taille) et ses propriétés (jamais plus longues). Rien d'autre ne change.
"""
import struct
import sys

ICONE, VERSION = 3, 16


def arrondi(octets):
    return octets + b"\0" * (-len(octets) % 4)


def bloc(cle, valeur=b"", enfants=(), texte=False):
    """Un bloc de VS_VERSIONINFO : longueurs, clé, valeur, puis les blocs qu'il contient."""
    corps = arrondi(b"\0" * 6 + (cle + "\0").encode("utf-16le"))[6:] + valeur
    for enfant in enfants:
        corps = arrondi(b"\0" * 6 + corps)[6:] + enfant
    return struct.pack("<HHH", 6 + len(corps), len(valeur) // 2 if texte else len(valeur), int(texte)) + corps


def proprietes(ancien, version):
    """Garde la partie fixe d'origine, sauf les deux numéros de version."""
    debut = ancien.index(struct.pack("<I", 0xFEEF04BD))
    fixe = bytearray(ancien[debut:debut + 52])
    nombres = [int(n) for n in version.split("-")[0].split(".")] + [0]
    numero = struct.pack("<II", nombres[0] << 16 | nombres[1], nombres[2] << 16 | nombres[3])
    fixe[8:24] = numero * 2
    textes = {
        "FileDescription": "EBIOS RM",
        "FileVersion": version,
        "LegalCopyright": "Licence MIT, voir le dossier licences",
        "ProductName": "EBIOS RM",
        "ProductVersion": version,
    }
    table = bloc("040904E4", enfants=[bloc(c, (t + "\0").encode("utf-16le"), texte=True) for c, t in textes.items()], texte=True)
    traduction = bloc("Translation", struct.pack("<HH", 0x0409, 0x04E4))
    return bloc("VS_VERSION_INFO", bytes(fixe), [
        bloc("StringFileInfo", enfants=[table], texte=True), bloc("VarFileInfo", enfants=[traduction], texte=True)])


def icone(pixels, cote):
    assert len(pixels) == 4 * cote * cote, f"icône {cote} : taille inattendue"
    ligne = 4 * cote
    image = b"".join(pixels[i:i + ligne] for i in range(ligne * (cote - 1), -1, -ligne))
    masque = b"\0" * (((cote + 31) // 32) * 4 * cote)
    return struct.pack("<IiiHHIIiiII", 40, cote, 2 * cote, 1, 32, 0, len(image) + len(masque), 0, 0, 0, 0) + image + masque


def principal(chemin, dossier, version):
    with open(chemin, "rb") as f:
        exe = bytearray(f.read())
    lire = lambda forme, position: struct.unpack_from(forme, exe, position)
    pe = lire("<I", 0x3C)[0]
    assert exe[pe:pe + 4] == b"PE\0\0" and lire("<H", pe + 24)[0] == 0x20B, "exécutable 64 bits attendu"
    assert lire("<II", pe + 24 + 112 + 8 * 4) == (0, 0), "exécutable signé : le modifier casserait sa signature"
    sections = [lire("<IIII", pe + 24 + lire("<H", pe + 20)[0] + 40 * i + 8) for i in range(lire("<H", pe + 6)[0])]

    def position(adresse):
        return next(adresse - a + p for v, a, t, p in sections if a <= adresse < a + max(v, t))

    base = position(lire("<I", pe + 24 + 112 + 8 * 2)[0])

    def ressources(noeud, chemin_=()):
        noms, numeros = lire("<HH", base + noeud + 12)
        for i in range(noms + numeros):
            cle, suite = lire("<II", base + noeud + 16 + 8 * i)
            if suite & 0x80000000:
                yield from ressources(suite & 0x7FFFFFFF, chemin_ + (cle,))
            else:
                yield chemin_ + (cle,), base + suite

    icones = versions = 0
    for cles, entree in list(ressources(0)):
        adresse, taille = lire("<II", entree)
        debut = position(adresse)
        if cles[0] == ICONE:
            cote = lire("<i", debut + 4)[0]
            with open(f"{dossier}/{cote}.bgra", "rb") as f:
                nouveau = icone(f.read(), cote)
            assert len(nouveau) == taille, f"icône {cote} : {len(nouveau)} octets au lieu de {taille}"
            icones += 1
        elif cles[0] == VERSION:
            nouveau = proprietes(bytes(exe[debut:debut + taille]), version)
            assert len(nouveau) <= taille, "propriétés trop longues"
            struct.pack_into("<I", exe, entree + 4, len(nouveau))
            versions += 1
        else:
            continue
        exe[debut:debut + taille] = nouveau.ljust(taille, b"\0")
    assert icones and versions == 1, "ressources attendues absentes"

    somme = pe + 24 + 64
    struct.pack_into("<I", exe, somme, 0)
    total = sum(struct.unpack(f"<{(len(exe) + 1) // 2}H", bytes(exe) + b"\0" * (len(exe) % 2)))
    while total >> 16:
        total = (total & 0xFFFF) + (total >> 16)
    struct.pack_into("<I", exe, somme, total + len(exe))
    with open(chemin, "wb") as f:
        f.write(exe)
    print(f"{icones} icônes et les propriétés remplacées")


if __name__ == "__main__":
    principal(*sys.argv[1:])
