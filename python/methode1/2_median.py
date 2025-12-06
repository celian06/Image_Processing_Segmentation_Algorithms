import cv2
import os

# --- CONFIGURATION DES CHEMINS ---
# Dossier où se trouve ce script
dossier_script = os.path.dirname(os.path.abspath(__file__))

# Fichiers locaux (dans methode1)
chemin_input = os.path.join(dossier_script, 'output1.png')
chemin_output = os.path.join(dossier_script, 'output2.png')

print(f"[2_median.py] Lecture de : {chemin_input}")

# --- TRAITEMENT ---
# KERNEL SIZE
k = 5

# LOAD
img = cv2.imread(chemin_input, cv2.IMREAD_GRAYSCALE)
if img is None:
    raise FileNotFoundError(f"Fichier intermédiaire introuvable : {chemin_input}. As-tu lancé 1_lut.py ?")

# MEDIAN BLUR
img_median = cv2.medianBlur(img, k)

# SAVE
cv2.imwrite(chemin_output, img_median)
print(f"[2_median.py] Image sauvegardée : {chemin_output}")