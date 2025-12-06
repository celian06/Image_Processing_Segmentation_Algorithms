import cv2
import numpy as np
import os

# --- CONFIGURATION DU CHEMIN RELATIF ---
nom_image_source = 'Chest sain-0001.jpeg'

# 1. Dossier où se trouve ce script (python/methode1)
dossier_script = os.path.dirname(os.path.abspath(__file__))

# 2. Chemin vers l'image brute (remonter de 2 niveaux vers 'data')
chemin_image_source = os.path.abspath(os.path.join(dossier_script, '..', '..', 'data', nom_image_source))

# 3. Chemin pour sauvegarder le résultat localement (dans methode1)
chemin_output = os.path.join(dossier_script, 'output1.png')

print(f"[1_lut.py] Lecture de l'image : {chemin_image_source}")

# --- TRAITEMENT ---
# CLIPPING PARAMETER: x% et 100-x%
x = 2

# LOAD
img = cv2.imread(chemin_image_source, cv2.IMREAD_GRAYSCALE)
if img is None:
    raise FileNotFoundError(f"Image introuvable : {chemin_image_source}")

# CLIPPING
p_low, p_high = np.percentile(img, (x, 100 - x))
img_clip = np.clip(img, p_low, p_high)

# RESCALE [0, 255]
img_rescaled = ((img_clip - p_low) * 255.0 / (p_high - p_low)).astype(np.uint8)

# CDF
hist, _ = np.histogram(img_rescaled.flatten(), bins=256, range=(0, 256))
cdf = hist.cumsum()
cdf_normalized = cdf / cdf.max()

# TARGET CDF (Sigmoid-like for contrast)
x_vals = np.linspace(0, 1, 256)
target_cdf = 1 / (1 + np.exp(-10 * (x_vals - 0.5)))
target_cdf = (target_cdf - target_cdf.min()) / (target_cdf.max() - target_cdf.min())

# LUT MAPPING
lut = np.interp(cdf_normalized, target_cdf, np.arange(256)).astype(np.uint8)

# APPLY LUT
img_eq = cv2.LUT(img_rescaled, lut)

# SAVE
cv2.imwrite(chemin_output, img_eq)
print(f"[1_lut.py] Image sauvegardée : {chemin_output}")