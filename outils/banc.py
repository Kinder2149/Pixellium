"""Banc d'essai de Pixelium (R83), sans paquet ni émulateur.

python outils/banc.py                      analyse + tous les tests (N3)
python outils/banc.py test/x_test.dart     analyse + parcours ciblés (N1)
python outils/banc.py --montrer            installe l'APK release sur l'appareil
                                           branché (ou l'émulateur) et l'ouvre

Résumé d'une page : build/banc/resume.md
"""
import datetime
import json
import os
import shutil
import subprocess
import sys
import time
from pathlib import Path

RACINE = Path(__file__).resolve().parent.parent
SORTIE = RACINE / "build" / "banc"
VERROU = SORTIE / "verrou"
APK = RACINE / "build" / "app" / "outputs" / "flutter-apk" / "app-release.apk"


def lancer(*commande):
    """Lance une commande au premier plan ; rend (code, sortie, secondes)."""
    programme = shutil.which(commande[0])
    if programme is None:
        sys.exit(f"Prérequis absent : {commande[0]}")
    debut = time.monotonic()
    r = subprocess.run([programme, *commande[1:]], cwd=RACINE, capture_output=True,
                       text=True, encoding="utf-8", errors="replace")
    return r.returncode, r.stdout + r.stderr, time.monotonic() - debut


def version():
    commit = lancer("git", "rev-parse", "--short", "HEAD")[1].strip()
    modifie = lancer("git", "status", "--porcelain")[1].strip()
    return commit + (" + modifications non enregistrées" if modifie else "")


def lire_tests(sortie):
    """Regroupe les résultats de `flutter test --reporter json` par fichier."""
    suites, tests, parcours = {}, {}, {}
    for ligne in sortie.splitlines():
        try:
            e = json.loads(ligne)
        except ValueError:
            continue
        if not isinstance(e, dict):
            continue
        genre = e.get("type")
        if genre == "suite":
            chemin = Path(e["suite"]["path"])
            suites[e["suite"]["id"]] = chemin.name
            parcours[chemin.name] = {"ok": 0, "ko": [], "debut": None, "fin": 0}
        elif genre == "testStart":
            t = e["test"]
            tests[t["id"]] = (suites[t["suiteID"]], t["name"])
            p = parcours[suites[t["suiteID"]]]
            if p["debut"] is None:
                p["debut"] = e["time"]
        elif genre == "error" and e["testID"] in tests:
            fichier, nom = tests[e["testID"]]
            cause = (e["error"].strip().splitlines() or ["?"])[0]
            parcours[fichier]["ko"].append(f"{nom} : {cause}")
        elif genre == "testDone":
            fichier, _ = tests[e["testID"]]
            p = parcours[fichier]
            p["fin"] = e["time"]
            # Les tests « hidden » sont le chargement des fichiers.
            if e["result"] == "success" and not e["hidden"]:
                p["ok"] += 1
    return parcours


def banc(cibles):
    code_analyse, sortie_analyse, t_analyse = lancer("flutter", "analyze")
    code_tests, sortie_tests, t_tests = lancer(
        "flutter", "test", "--reporter", "json", *cibles)
    parcours = lire_tests(sortie_tests)
    vert = code_analyse == 0 and code_tests == 0 and bool(parcours)
    total = sum(p["ok"] for p in parcours.values())

    lignes = [
        "# Résumé du banc — Pixelium",
        "",
        f"- Date : {datetime.datetime.now():%Y-%m-%d %H:%M}",
        f"- Version du code : {version()}",
        f"- Niveau : {'N1 ciblé' if cibles else 'N3 (tous les parcours)'}",
        f"- Résultat : {'VERT' if vert else 'ROUGE'} ({total} tests réussis)",
        f"- Durées : analyse {t_analyse:.0f} s, tests {t_tests:.0f} s",
        "",
        "| Parcours | Résultat | Tests réussis | Durée |",
        "|---|---|---|---|",
        f"| analyse | {'vert' if code_analyse == 0 else 'ROUGE'} | — | {t_analyse:.0f} s |",
    ]
    for nom, p in sorted(parcours.items()):
        duree = (p["fin"] - (p["debut"] or p["fin"])) / 1000
        lignes.append(f"| {nom} | {'ROUGE' if p['ko'] else 'vert'} "
                      f"| {p['ok']} | {duree:.0f} s |")
    causes = [f"- {nom} — {c}" for nom, p in sorted(parcours.items()) for c in p["ko"]]
    if code_analyse != 0:
        causes.append("- analyse — " + sortie_analyse.strip()[-600:])
    if code_tests != 0 and not causes:
        causes.append("- tests — " + sortie_tests.strip()[-600:])
    if causes:
        lignes += ["", "## Causes", "", *causes]

    texte = "\n".join(lignes) + "\n"
    (SORTIE / "resume.md").write_text(texte, encoding="utf-8")
    print(texte)
    return 0 if vert else 1


def montrer():
    if not APK.exists():
        sys.exit("APK absent : flutter build apk --release")
    for commande in (
        ("adb", "install", "-r", str(APK)),
        ("adb", "shell", "am", "start", "-n", "com.kinder2149.pixelium/.MainActivity"),
    ):
        code, sortie, _ = lancer(*commande)
        print(sortie.strip())
        if code != 0:
            return code
    return 0


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    SORTIE.mkdir(parents=True, exist_ok=True)
    try:
        os.close(os.open(VERROU, os.O_CREAT | os.O_EXCL))
    except FileExistsError:
        sys.exit(f"Banc déjà utilisé (sinon, supprimer {VERROU})")
    try:
        arguments = sys.argv[1:]
        return montrer() if arguments == ["--montrer"] else banc(arguments)
    finally:
        VERROU.unlink()


if __name__ == "__main__":
    sys.exit(main())
