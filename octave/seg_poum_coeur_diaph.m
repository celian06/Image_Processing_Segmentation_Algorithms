
% Chargement de l'image
pkg load image

% Nettoyage
close all; clear;

% Chargement de l'image
img = imread('Chest sain-0001.jpeg');

% Conversion en niveaux de gris si nécessaire
if ndims(img) == 3
    img_gray = rgb2gray(img);
else
    img_gray = img;
end

% Préparation de l'image RGB
img_rgb = im2double(repmat(img_gray, [1 1 3]));

% Segmentation du diaphragme
values = double(img_gray(:));
low_thresh = prctile(values, 32);
high_thresh = prctile(values, 68);

mask = (img_gray >= low_thresh) & (img_gray <= high_thresh);

% Traitement pour diaphragme droit
zone_right = [1100, 1050, 525, 500];  % [x, y, largeur, hauteur]
x_right = zone_right(1); y_right = zone_right(2);
w_right = zone_right(3); h_right = zone_right(4);
x_end_right = min(x_right + w_right - 1, size(img_gray, 2));
y_end_right = min(y_right + h_right - 1, size(img_gray, 1));

% Extraction et nettoyage morphologique pour le diaphragme droit
roi_right = img_gray(y_right:y_end_right, x_right:x_end_right);
mask_right = mask(y_right:y_end_right, x_right:x_end_right);
se = ones(3);  % Element structurant pour la morphologie
inv_mask_right = ~mask_right;
inv_mask_right = imdilate(inv_mask_right, se);  % Dilatation
inv_mask_right = imerode(inv_mask_right, se);  % Erosion
inv_mask_right = imfill(inv_mask_right, 'holes');  % Remplissage des trous
mask_clean_right = ~inv_mask_right;

inverse_mask_right = ~mask_clean_right;
labeled_right = bwlabel(inverse_mask_right);
stats_right = regionprops(labeled_right, 'Area', 'BoundingBox');
[~, idx_right] = max([stats_right.Area]);
largest_region_right = ismember(labeled_right, idx_right);

% Image couleur pour superposition du diaphragme droit
roi_right_rgb = repmat(im2double(roi_right), [1 1 3]);
alpha_diaph = 0.4;  % Transparence ajustée pour le diaphragme

R_right = roi_right_rgb(:,:,1);
G_right = roi_right_rgb(:,:,2);
B_right = roi_right_rgb(:,:,3);

R_right(largest_region_right) = alpha_diaph * 0 + (1 - alpha_diaph) * R_right(largest_region_right);
G_right(largest_region_right) = alpha_diaph * 1 + (1 - alpha_diaph) * G_right(largest_region_right);  % Vert
B_right(largest_region_right) = alpha_diaph * 0 + (1 - alpha_diaph) * B_right(largest_region_right);

roi_right_rgb(:,:,1) = R_right;
roi_right_rgb(:,:,2) = G_right;
roi_right_rgb(:,:,3) = B_right;

% Traitement pour diaphragme gauche
zone_left = [350, 1050, 525, 500];  % [x, y, largeur, hauteur]
x_left = zone_left(1); y_left = zone_left(2);
w_left = zone_left(3); h_left = zone_left(4);
x_end_left = min(x_left + w_left - 1, size(img_gray, 2));
y_end_left = min(y_left + h_left - 1, size(img_gray, 1));

% Extraction et nettoyage morphologique pour le diaphragme gauche
roi_left = img_gray(y_left:y_end_left, x_left:x_end_left);
mask_left = mask(y_left:y_end_left, x_left:x_end_left);
se = ones(3);  % Element structurant pour la morphologie
inv_mask_left = ~mask_left;
inv_mask_left = imdilate(inv_mask_left, se);  % Dilatation
inv_mask_left = imerode(inv_mask_left, se);  % Erosion
inv_mask_left = imfill(inv_mask_left, 'holes');  % Remplissage des trous
mask_clean_left = ~inv_mask_left;

inverse_mask_left = ~mask_clean_left;
labeled_left = bwlabel(inverse_mask_left);
stats_left = regionprops(labeled_left, 'Area', 'BoundingBox');
[~, idx_left] = max([stats_left.Area]);
largest_region_left = ismember(labeled_left, idx_left);

% Image couleur pour superposition du diaphragme gauche
roi_left_rgb = repmat(im2double(roi_left), [1 1 3]);

R_left = roi_left_rgb(:,:,1);
G_left = roi_left_rgb(:,:,2);
B_left = roi_left_rgb(:,:,3);

R_left(largest_region_left) = alpha_diaph * 0 + (1 - alpha_diaph) * R_left(largest_region_left);
G_left(largest_region_left) = alpha_diaph * 1 + (1 - alpha_diaph) * G_left(largest_region_left);  % Vert
B_left(largest_region_left) = alpha_diaph * 0 + (1 - alpha_diaph) * B_left(largest_region_left);

roi_left_rgb(:,:,1) = R_left;
roi_left_rgb(:,:,2) = G_left;
roi_left_rgb(:,:,3) = B_left;

% Superposer les deux diaphragmes à l'image complète
img_rgb(y_right:y_end_right, x_right:x_end_right, :) = roi_right_rgb;
img_rgb(y_left:y_end_left, x_left:x_end_left, :) = roi_left_rgb;

% Superposition des colorations des poumons
values = double(img_gray(:));
low_thresh = prctile(values, 48);
high_thresh = prctile(values, 97);
mask = (img_gray >= low_thresh) & (img_gray <= high_thresh);

zones = [300, 225, 550, 1200;   % Poumon droit
         1025, 200, 600, 1100]; % Poumon gauche

final_mask = false(size(img_gray));

for i = 1:2
    x = zones(i,1); y = zones(i,2); w = zones(i,3); h = zones(i,4);
    x_end = min(x + w - 1, size(img_gray, 2));
    y_end = min(y + h - 1, size(img_gray, 1));

    mask_roi = mask(y:y_end, x:x_end);

    se = ones(3);
    inv_mask = ~mask_roi;
    inv_mask = imdilate(inv_mask, se);
    inv_mask = imerode(inv_mask, se);
    inv_mask = imfill(inv_mask, 'holes');
    mask_clean = ~inv_mask;

    inverse_mask = ~mask_clean;
    labeled = bwlabel(inverse_mask);
    stats = regionprops(labeled, 'Area');
    if isempty(stats), continue; end
    [~, idx] = max([stats.Area]);
    largest_region = ismember(labeled, idx);

    final_mask(y:y_end, x:x_end) = final_mask(y:y_end, x:x_end) | largest_region;
end

% Superposition des poumons en bleu
alpha_poumons = 0.5;
R = img_rgb(:,:,1);
G = img_rgb(:,:,2);
B = img_rgb(:,:,3);

R(final_mask) = alpha_poumons * 0 + (1 - alpha_poumons) * R(final_mask);
G(final_mask) = alpha_poumons * 0 + (1 - alpha_poumons) * G(final_mask);
B(final_mask) = alpha_poumons * 1 + (1 - alpha_poumons) * B(final_mask);

img_rgb(:,:,1) = R;
img_rgb(:,:,2) = G;
img_rgb(:,:,3) = B;

% Segmentation du cœur
values = double(img_gray(:));
low_thresh = prctile(values, 50);
high_thresh = prctile(values, 85);
mask_global = (img_gray >= low_thresh) & (img_gray <= high_thresh);

zone = [625, 425, 700, 650];
x = zone(1); y = zone(2); w = zone(3); h = zone(4);
x_end = min(x + w - 1, size(img_gray, 2));
y_end = min(y + h - 1, size(img_gray, 1));
zone_roi = img_gray(y:y_end, x:x_end);
mask_roi = mask_global(y:y_end, x:x_end);

se = ones(3);
mask_filled = imdilate(mask_roi, se);
mask_filled = imerode(mask_filled, se);
mask_filled = imfill(mask_filled, 'holes');

alpha_heart = 0.5;
for c = 1:3
    region = img_rgb(y:y_end, x:x_end, c);
    if c == 1
        region(mask_filled) = alpha_heart * 1 + (1 - alpha_heart) * region(mask_filled);  % rouge
    else
        region(mask_filled) = alpha_heart * 0 + (1 - alpha_heart) * region(mask_filled);  % vert & bleu
    end
    img_rgb(y:y_end, x:x_end, c) = region;
end

% Affichage final
figure; imshow(img_rgb);
title('Diaphragmes (verts) et Poumons (bleu), Cœur (rouge) segmentés');

