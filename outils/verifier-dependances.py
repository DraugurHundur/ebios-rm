#!/usr/bin/env python3
"""Contrôle des composants livrés (J59). Python seul, sans installation. Usage :
  verifier-dependances.py inventaire   les paquets de build/paquets contiennent exactement l'inventaire (sans réseau)
  verifier-dependances.py versions     écart avec les dernières versions publiées (avertissement)
  verifier-dependances.py failles      failles connues pas encore triées
Codes : 0 rien à signaler ; 1 erreur, inventaire faux ou source injoignable ; 2 faille non triée ou triage à revoir."""
import datetime, fnmatch, glob, json, os, re, sys, tarfile, time, urllib.parse, urllib.request, zipfile

ICI = os.path.dirname(os.path.abspath(__file__))
INVENTAIRE = json.load(open(os.path.join(ICI, "dependances.json"), encoding="utf-8"))
COMPOSANTS = INVENTAIRE["composants"]


def lire(url, donnees=None, essais=4):
    """Le contenu JSON de url. Une source injoignable est une erreur, jamais « aucune faille »."""
    for i in range(essais):
        try:
            demande = urllib.request.Request(url, data=donnees, headers={"User-Agent": "verifier-dependances"})
            with urllib.request.urlopen(demande, timeout=30) as reponse:
                return json.load(reponse)
        except Exception as e:
            erreur = e
            if i < essais - 1:
                time.sleep(6 * (i + 1))
    sys.exit(f"ÉCHEC : {url.split('?')[0]} : {erreur}")


def programmes(paquet):
    """(nom, contenu) de chaque programme ou bibliothèque du paquet."""
    if paquet.endswith(".zip"):
        with zipfile.ZipFile(paquet) as z:
            for n in z.namelist():
                if n.lower().endswith((".dll", ".exe")):
                    yield os.path.basename(n), z.read(n)
    else:
        with tarfile.open(paquet) as t:
            for m in t:
                if m.isfile() and "/vm/" in m.name:
                    yield os.path.basename(m.name), t.extractfile(m).read()


def inventaire():
    faux = 0
    for systeme in ("linux", "windows"):
        trouves = glob.glob(os.path.join(ICI, "..", "build", "paquets", f"ebiosrm-*-{systeme}-*"))
        if len(trouves) != 1:
            sys.exit(f"ÉCHEC : {len(trouves)} paquet {systeme} dans build/paquets, 1 attendu")
        vus = set()
        for nom, contenu in programmes(trouves[0]):
            c = next((c for c in COMPOSANTS if any(fnmatch.fnmatchcase(nom, m) for m in c["fichiers"])), None)
            if c is None:
                print(f"ÉCHEC : {systeme}, {nom} : absent de l'inventaire"); faux += 1; continue
            vus.add(c["nom"])
            if "motif" not in c:
                continue
            versions = {g.decode() for m in re.finditer(c["motif"].encode(), contenu) for g in m.groups() if g}
            if versions != {c.get(systeme)}:
                print(f"ÉCHEC : {systeme}, {nom} : version {sorted(versions) or 'illisible'}, inventaire {c.get(systeme)}"); faux += 1
        for c in COMPOSANTS:
            if c.get(systeme) and c["nom"] not in vus:
                print(f"ÉCHEC : {systeme}, {c['nom']} : dans l'inventaire, pas dans le paquet"); faux += 1
        print(f"{systeme} : {len(vus)} composants reconnus")
    return 1 if faux else 0


def versions_de(c):
    return sorted({c[s] for s in ("linux", "windows") if s in c})


def cle(version):
    return [int(x) for x in re.findall(r"\d+", version)]


def versions():
    for c in COMPOSANTS:
        if not c.get("suivi"):
            continue
        j = lire(f"https://release-monitoring.org/api/project/{c['suivi']}")
        derniere = (j.get("stable_versions") or [j.get("version")])[0]
        retard = [v for v in versions_de(c) if cle(v) < cle(derniere)]
        print(f"{'ANCIEN' if retard else 'à jour'} : {c['nom']} {', '.join(versions_de(c))} ; dernière version {derniere}")
    return versions_pharo()


def versions_pharo():
    figees = open(os.path.join(ICI, "versions.env"), encoding="utf-8").read()
    def page(url):
        with urllib.request.urlopen(url, timeout=30) as r:
            return urllib.parse.unquote(r.read().decode("utf-8", "replace"))
    try:
        vms = page("https://files.pharo.org/vm/pharo-spur64-headless/Linux-x86_64/")
        images = page("https://files.pharo.org/image/140/")
    except Exception as e:
        sys.exit(f"ÉCHEC : files.pharo.org : {e}")
    motif = r"PharoVM-v(12\.\d+\.\d+)(?:-beta)?\+0\.[0-9a-f]+-Linux-x86_64-bin\.zip"  # +0 : version publiée, pas de développement
    ici, la = re.search(motif, urllib.parse.unquote(figees)).group(1), max(re.findall(motif, vms), key=cle)
    print(f"{'ANCIEN' if cle(ici) < cle(la) else 'à jour'} : machine virtuelle Pharo {ici} ; dernière version 12 publiée {la}")
    motif = r"Pharo14\.0-SNAPSHOT\.build\.(\d+)\.sha\.[0-9a-f]+\.arch\.64bit\.zip"
    ici, la = int(re.search(motif, figees).group(1)), max(map(int, re.findall(motif, images)))
    print(f"{'ANCIEN' if ici < la else 'à jour'} : image Pharo 14, build {ici} ; dernier build {la}")
    return 0


def failles_de(c, version):
    nvd = lire("https://services.nvd.nist.gov/rest/json/cves/2.0?" + urllib.parse.urlencode(
        {"cpeName": f"cpe:2.3:a:{c['nvd']}:{version}:*:*:*:*:*:*:*"}))
    time.sleep(6)  # NVD admet 5 demandes en 30 secondes
    osv = lire("https://api.osv.dev/v1/query", json.dumps({"version": version, "package": {"name": c["osv"], "ecosystem": "GIT"}}).encode())
    return {v["cve"]["id"] for v in nvd["vulnerabilities"]} | {v["id"] for v in osv.get("vulns", [])}


def failles():
    aujourdhui, a_voir = datetime.date.today().isoformat(), 0
    # Témoin : une source qui ne trouve plus rien sur une version très ancienne ne prouve rien.
    if len(failles_de(COMPOSANTS[0], "2.2.0")) < 10:
        sys.exit("ÉCHEC : les bases ne renvoient plus les failles connues d'Expat 2.2.0")
    for c in COMPOSANTS:
        if "nvd" not in c:
            continue
        connues = set().union(*(failles_de(c, v) for v in versions_de(c)))
        tri = next((t for t in INVENTAIRE["triage"] if t["composant"] == c["nom"]), None)
        nouvelles = sorted(connues - set(tri["failles"] if tri else []))
        expire = tri is not None and connues and tri["a_revoir"] < aujourdhui
        print(f"{c['nom']} {', '.join(versions_de(c))} : {len(connues)} failles connues, {len(nouvelles)} non triées" + (f" ; triage à revoir depuis le {tri['a_revoir']}" if expire else ""))
        if nouvelles:
            print("  " + " ".join(nouvelles))
        a_voir += bool(nouvelles or expire)
    return 2 if a_voir else 0


if __name__ == "__main__":
    actions = {"inventaire": inventaire, "versions": versions, "failles": failles}
    if len(sys.argv) != 2 or sys.argv[1] not in actions:
        sys.exit(__doc__)
    sys.exit(actions[sys.argv[1]]())
