import cv2
import numpy as np

# PARAMS
num_blocks_y = 64
num_blocks_x = 64
alpha = 0.4

# METRICS
def compute_metric(block):
    return block.mean()

# COLOR [BGR]
def color_from_metric(value):
    if value < 40:
        return (255, 0, 0)
    if value < 120:
        return (0, 255, 0)
    else:
        return (0, 0, 255)

# LOAD
gray = cv2.imread('input.jpg', cv2.IMREAD_GRAYSCALE)
h, w = gray.shape
base = cv2.cvtColor(gray, cv2.COLOR_GRAY2BGR)
overlay = base.copy()
block_h = h // num_blocks_y
block_w = w // num_blocks_x

# PROCESS
for i in range(num_blocks_y):
    for j in range(num_blocks_x):
        y1 = i * block_h
        x1 = j * block_w
        y2 = (i + 1) * block_h if i < num_blocks_y - 1 else h
        x2 = (j + 1) * block_w if j < num_blocks_x - 1 else w

        block = gray[y1:y2, x1:x2]
        m = compute_metric(block)
        c = color_from_metric(m)
        overlay[y1:y2, x1:x2] = np.array(c, dtype=np.uint8)

# SAVE
output = cv2.addWeighted(overlay, alpha, base, 1 - alpha, 0)
cv2.imwrite('output.png', output)
print("DONE")