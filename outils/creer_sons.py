"""Crée les bruitages de Pixelium par synthèse, sans aucun son existant.

Usage, depuis la racine du projet : python outils/creer_sons.py
"""
import math
import random
import struct
import wave
from pathlib import Path

FREQUENCE = 22050
DOSSIER = Path(__file__).resolve().parent.parent / "assets" / "sons"


def note(hz, duree, volume=0.35, fin=None):
    """Onde carrée qui s'éteint ; [fin] fait glisser la hauteur."""
    n = int(FREQUENCE * duree)
    phase, sortie = 0.0, []
    for i in range(n):
        phase += (hz + ((fin or hz) - hz) * i / n) / FREQUENCE
        attaque = min(1.0, i / 60)
        sortie.append((volume if phase % 1 < 0.5 else -volume) * attaque * (1 - i / n))
    return sortie


def bruit(duree, volume, tenue):
    """Souffle grave qui s'éteint ; [tenue] : échantillons par valeur."""
    alea = random.Random(1)
    n = int(FREQUENCE * duree)
    valeur, sortie = 0.0, []
    for i in range(n):
        if i % tenue == 0:
            valeur = alea.uniform(-volume, volume)
        sortie.append(valeur * (1 - i / n) ** 2)
    return sortie


def ecrire(nom, echantillons):
    DOSSIER.mkdir(parents=True, exist_ok=True)
    with wave.open(str(DOSSIER / f"{nom}.wav"), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(FREQUENCE)
        f.writeframes(b"".join(struct.pack("<h", int(e * 32767)) for e in echantillons))


ecrire("carte", bruit(0.035, 0.35, 3) + note(330, 0.04, 0.2, fin=220))
ecrire("case", note(660, 0.05, 0.2, fin=990))
ecrire("mine", [a + b for a, b in zip(bruit(0.55, 0.45, 12), note(160, 0.55, fin=40))])
ecrire(
    "victoire",
    note(523, 0.11) + note(659, 0.11) + note(784, 0.11) + note(1047, 0.4),
)
