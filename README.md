# Algorithmes de Traitement d'Images Médicales (Radiographies)

[![Python](https://img.shields.io/badge/Python-3.8%2B-blue?logo=python&logoColor=white)](https://www.python.org/)
[![Octave](https://img.shields.io/badge/Language-Octave%2FMatlab-orange?logo=gnu-octave&logoColor=white)](https://gnu.org/software/octave/)
[![OpenCV](https://img.shields.io/badge/Library-OpenCV-green?logo=opencv&logoColor=white)](https://opencv.org/)

Ce dépôt regroupe un ensemble d'algorithmes de traitement d'images numériques appliqués à l'analyse de radiographies thoraciques.
Réalisé dans le cadre du Master 1 e-Santé à l'ISEN Méditerranée, ce projet explore deux approches distinctes (Python et Octave) pour la segmentation d'organes (poumons, cœur, diaphragme) et la détection d'anomalies.

## 📂 Architecture du Projet

Le projet est structuré pour séparer strictement les données brutes du code source, assurant une portabilité totale (chemins relatifs robustes).

```text
.
├── data/                      # Base de données d'images (Source commune)
│   └── Chest sain-0001.jpeg   # Radiographie thoracique de référence
│
├── python/                    # Approche 1 : Traitement séquentiel & Régions
│   ├── methode1/
│   │   ├── 1_lut.py           # Amélioration de contraste (LUT non-linéaire)
│   │   ├── 2_median.py        # Réduction de bruit
│   │   └── 3_segment.py       # Segmentation par ROI et Overlay
│   └── methode2/              # Approche métrique (Moyenne/Std Dev par blocs)
│
├── octave/                    # Approche 2 : Morphologie mathématique & Seuillage
│   ├── seg_autom_poum_coeur.m # Segmentation anatomique complète
│   ├── seg_poumons_otsu.m     # Binarisation automatique via Otsu
│   └── ... (scripts de détection tumeurs/lobes)
│
└── README.md
