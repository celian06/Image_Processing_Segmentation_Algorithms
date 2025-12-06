import cv2
import numpy as np

# LOAD
img = cv2.imread('input1.jpg', 0)

# CLIPPING + NORMALIZATION
x = 2
lower = np.percentile(img, x)
upper = np.percentile(img, 100 - x)
img = np.clip(img, lower, upper)
img = ((img - lower) / (upper - lower) * 255).astype(np.uint8)

# ERODE
img = cv2.erode(img, np.ones((5, 5), np.uint8), iterations=5)

# CLIPPING + NORMALIZATION
x = 1
lower = np.percentile(img, x)
upper = np.percentile(img, 100 - x)
img = np.clip(img, lower, upper)
img = ((img - lower) / (upper - lower) * 255).astype(np.uint8)

# SAVE
cv2.imwrite('input.jpg', img)
