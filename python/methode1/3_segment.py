import cv2
import numpy as np
from PIL import Image, ImageDraw
import os

# --- 1. CONFIGURATION DES CHEMINS (ROBUSTE) ---
nom_image_source = 'Chest sain-0001.jpeg'

# Dossier où se trouve ce script (python/methode1)
dossier_script = os.path.dirname(os.path.abspath(__file__))

# Chemin vers l'image brute originale (remonter de 2 niveaux vers 'data')
chemin_originale = os.path.abspath(os.path.join(dossier_script, '..', '..', 'data', nom_image_source))

# Chemin vers l'image traitée (input de ce script, générée par 2_median.py)
chemin_traitee = os.path.join(dossier_script, 'output2.png')

# Chemin pour sauvegarder le résultat final
chemin_resultat = os.path.join(dossier_script, 'resultat_final_segmentation.png')

print(f"[3_segment.py] Lecture Originale : {chemin_originale}")
print(f"[3_segment.py] Lecture Traitée   : {chemin_traitee}")

# --- 2. CONFIGURATION DE LA SEGMENTATION ---
# ROI CONFIG (Zones thoraciques)
zones = {
    'coeur':  {'y': (40, 85), 'x': (40, 70), 'pct': (60, 90), 'color': 'ff0000', 'rad': .50},
    'poum':   {'y': (15, 100), 'x': (15, 85), 'pct': (15, 50), 'color': '0080ff', 'rad': .30},
    'diaphr': {'y': (85, 100), 'x': (15, 85), 'pct': (80, 100), 'color': 'ff8000', 'rad': .30},
    'colon':  {'y': (5, 100), 'x': (42, 58), 'pct': (80, 100), 'color': '009900', 'rad': .30},
}

# Transparence (0 = invisible, 1 = opaque)
alpha = 0.5

# --- 3. CHARGEMENT DES IMAGES ---
# L'image noir et blanc traitée (pour le calcul des seuils)
img_gray = cv2.imread(chemin_traitee, cv2.IMREAD_GRAYSCALE) 

# L'image originale (pour l'affichage en couleur en dessous)
out = cv2.imread(chemin_originale) 

# Vérifications de sécurité
if img_gray is None:
    raise FileNotFoundError(f"Fichier output2.png introuvable : {chemin_traitee}. As-tu lancé 2_median.py ?")
if out is None:
    raise FileNotFoundError(f"Image originale introuvable : {chemin_originale}")

h, w = img_gray.shape[:2]

# Redimensionnement de sécurité (si l'originale et la traitée n'ont pas la même taille)
if out.shape[:2] != (h, w):
    out = cv2.resize(out, (w, h), interpolation=cv2.INTER_AREA)

# --- 4. TRAITEMENT ET SEGMENTATION ---

# Calcul des seuils dynamiques par zone (basé sur les percentiles)
thresholds = {
    name: tuple(np.percentile(img_gray, cfg['pct']) for cfg in [zones[name]])[0]
    for name in zones
}

# Conversion OpenCV -> PIL pour dessiner avec transparence
pil_img = Image.fromarray(cv2.cvtColor(out, cv2.COLOR_BGR2RGB))
draw = ImageDraw.Draw(pil_img, 'RGBA')

# Boucle sur chaque organe défini dans 'zones'
for name, cfg in zones.items():
    # Création d'un masque vide
    mask = np.zeros((h, w), dtype=np.uint8)
    
    # Coordonnées de la ROI (Region of Interest)
    y1, y2 = int(h * cfg['y'][0] / 100), int(h * cfg['y'][1] / 100)
    x1, x2 = int(w * cfg['x'][0] / 100), int(w * cfg['x'][1] / 100)
    
    # Extraction de la ROI
    roi = img_gray[y1:y2, x1:x2]
    
    # Seuillage (Thresholding)
    t_min, t_max = thresholds[name]
    sub_mask = cv2.inRange(roi, t_min, t_max)
    
    # Application du masque
    mask[y1:y2, x1:x2] = sub_mask
    
    # Nettoyage morphologique (enlève le bruit blanc)
    kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (int(w*0.01), int(w*0.01)))
    mask = cv2.morphologyEx(mask, cv2.MORPH_OPEN, kernel)
    mask = cv2.morphologyEx(mask, cv2.MORPH_CLOSE, kernel)

    # Préparation de la couleur
    color_rgb = tuple(int(cfg['color'][i:i+2], 16) for i in (0, 2, 4))
    rgba = color_rgb + (int(255 * alpha),)
    
    # Dessin de l'overlay (superposition)
    mask_pil = Image.fromarray(mask)
    overlay = Image.new('RGBA', pil_img.size, (0,0,0,0))
    overlay.paste(rgba, (0,0), mask_pil)
    pil_img = Image.alpha_composite(pil_img.convert('RGBA'), overlay)

# --- 5. SAUVEGARDE DU RÉSULTAT ---
# Conversion finale PIL -> OpenCV (RGB vers BGR)
final_img = cv2.cvtColor(np.array(pil_img), cv2.COLOR_RGBA2BGR)

# Sauvegarde sur le disque au lieu d'afficher une fenêtre
cv2.imwrite(chemin_resultat, final_img)

print(f"[3_segment.py] SUCCÈS : Image segmentée sauvegardée sous : {chemin_resultat}")