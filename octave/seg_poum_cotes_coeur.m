% Nettoyage
close all;
clear;

% Chargement de l'image
img = imread('Chest sain-0001.jpeg');

% Conversion en niveaux de gris
if ndims(img) == 3
    img_gray = rgb2gray(img);
else
    img_gray = img;
end

% Amélioration du contraste
img_eq = histeq(img_gray);

% Contraste des poumons
img_eq_norm = im2double(img_eq);
level = graythresh(img_eq_norm);
bw = img_eq_norm > level;

% Inversion pour cibler les poumons
bw_inv = ~bw;

% Ouverture morphologique (nettoyage)
se_open = ones(10);
bw_clean = imerode(bw_inv, se_open);
bw_clean = imdilate(bw_clean, se_open);

% Extraction des 2 plus grandes régions
labeled   = bwlabel(bw_clean);
stats     = regionprops(labeled, 'Area');
areas     = [stats.Area];
[~, idx]  = sort(areas, 'descend');
nKeep     = min(2, numel(idx));
bw_poumons = ismember(labeled, idx(1:nKeep));

% Combler les trous
bg = ~bw_poumons;
labeled_bg = bwlabel(bg, 8);
props_bg = regionprops(labeled_bg, 'PixelIdxList');
mask_border = false(size(bg));
for k = 1:numel(props_bg)
    pixels = props_bg(k).PixelIdxList;
    [row, col] = ind2sub(size(bg), pixels);
    if any(row == 1) || any(row == size(bg,1)) || any(col == 1) || any(col == size(bg,2))
        mask_border(pixels) = true;
    end
end
holes = bg & ~mask_border;
bw_filled = bw_poumons | holes;

% Fermeture morphologique
se_close = ones(7);
bw_closed = imdilate(bw_filled, se_close);
bw_closed = imerode(bw_closed, se_close);

% Coloration des poumons en bleu sur l'image originale
img_rgb = repmat(img_gray, [1 1 3]);
img_rgb = im2double(img_rgb);

R = img_rgb(:,:,1);
G = img_rgb(:,:,2);
B = img_rgb(:,:,3);

mask = bw_closed;
R(mask) = 0;
G(mask) = 0;
B(mask) = 1;  % Poumons en bleu

img_rgb(:,:,1) = R;
img_rgb(:,:,2) = G;
img_rgb(:,:,3) = B;


% Segmentation des côtes
edges = edge(img_eq, 'sobel');

% Création d'une zone d’intérêt avec coins supérieurs rognés
[h, w] = size(edges);
margin_top = 80;
margin_bottom = 80;
margin_left = 250;
margin_right = 250;

corner_margin_topleft = 650;
corner_margin_topright = 650;

% Grilles d'indices
[I, J] = ndgrid(1:h, 1:w);

% Masque d’inclusion général
in_zone = I > margin_top & I < (h - margin_bottom) & ...
          J > margin_left & J < (w - margin_right);

% Masques des coins supérieurs à exclure
exclude_topleft  = (I + J) <= corner_margin_topleft;
exclude_topright = (I + (w - J)) <= corner_margin_topright;

% Masque final des côtes
mask_zone = in_zone & ~exclude_topleft & ~exclude_topright;

% Application du masque pour les côtes
edges_roi = edges & mask_zone;

% Coloration des côtes en rouge sur l'image originale
R(edges_roi) = 1;   % Côtes en rouge
G(edges_roi) = 0;
B(edges_roi) = 0;

img_rgb(:,:,1) = R;
img_rgb(:,:,2) = G;
img_rgb(:,:,3) = B;


% Segmentation du cœur
% Calcul des seuils sur toute l'image
values = double(img_gray(:));
low_thresh = prctile(values, 50);
high_thresh = prctile(values, 85);

% Masque binaire global
mask_global = (img_gray >= low_thresh) & (img_gray <= high_thresh);

% Définir la zone d'intérêt
zone = [625, 425, 700, 650];  % [x, y, largeur, hauteur]
x = zone(1); y = zone(2);
w = zone(3); h = zone(4);

% Extraction des sous-images
x_end = min(x + w - 1, size(img_gray, 2));
y_end = min(y + h - 1, size(img_gray, 1));
zone_roi = img_gray(y:y_end, x:x_end);
mask_roi = mask_global(y:y_end, x:x_end);

% Traitement : combler les trous
se = ones(3);  % élément structurant simple (3x3)
mask_filled = imdilate(mask_roi, se);
mask_filled = imerode(mask_filled, se);
mask_filled = imfill(mask_filled, 'holes');  % remplissage des trous internes

% Superposition du masque en rouge dans la zone du cœur
alpha = 0.5;  % transparence
for c = 1:3
    region = img_rgb(y:y_end, x:x_end, c);
    if c == 1
        region(mask_filled) = alpha * 1 + (1 - alpha) * region(mask_filled);  % rouge
    else
        region(mask_filled) = alpha * 0 + (1 - alpha) * region(mask_filled);  % vert & bleu
    end
    img_rgb(y:y_end, x:x_end, c) = region;
end

% Affichage final avec poumons, côtes et cœur segmentés
figure; imshow(img_rgb);
title('Poumons (bleu), Côtes (rouge) et Cœur (rouge) segmentés');

