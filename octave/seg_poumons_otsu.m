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

% 1. Image originale
figure; imshow(img_gray);
title('1. Image originale en niveaux de gris');

% Contraste
img_eq = histeq(img_gray);

% 2. Contraste amélioré
figure; imshow(img_eq);
title('2. Contraste amélioré (histeq)');

% Normalisation puis seuillage Otsu
img_eq_norm = im2double(img_eq);
level = graythresh(img_eq_norm);
bw = img_eq_norm > level;

% 3. Seuillage Otsu
figure; imshow(bw);
title('3. Masque binaire Otsu');

% Inversion pour cibler les poumons
bw_inv = ~bw;

% 4. Masque inversé (zones sombres = poumons)
figure; imshow(bw_inv);
title('4. Masque inversé');

% Ouverture morphologique (nettoyage)
se_open = ones(10);
bw_clean = imerode(bw_inv, se_open);
bw_clean = imdilate(bw_clean, se_open);

% 5. Après ouverture
figure; imshow(bw_clean);
title('5. Ouverture morphologique');

% Extraction des 2 plus grandes régions
labeled   = bwlabel(bw_clean);
stats     = regionprops(labeled, 'Area');
areas     = [stats.Area];
[~, idx]  = sort(areas, 'descend');
nKeep     = min(2, numel(idx));
bw_poumons = ismember(labeled, idx(1:nKeep));

% 6. Masque des poumons
figure; imshow(bw_poumons);
title('6. Masque des deux poumons');

% Combler les trous
% 1) Identifier le fond
bg = ~bw_poumons;

% 2) Supprimer le fond connecté au bord
labeled_bg = bwlabel(bg, 8);
props_bg = regionprops(labeled_bg, 'PixelIdxList');

% Créer un masque du fond qui touche le bord
mask_border = false(size(bg));
for k = 1:numel(props_bg)
    pixels = props_bg(k).PixelIdxList;
    [row, col] = ind2sub(size(bg), pixels);
    if any(row == 1) || any(row == size(bg,1)) || any(col == 1) || any(col == size(bg,2))
        mask_border(pixels) = true;
    end
end

% 3) Les trous sont les zones de fond non connectées au bord
holes = bg & ~mask_border;

% 4) Ajouter les trous comblés au masque des poumons
bw_filled = bw_poumons | holes;

% 7. Masque après comblement des trous
figure; imshow(bw_filled);
title('7. Trous comblés (sans imfill)');

% Optionnel : fermeture morphologique pour lisser
se_close    = ones(7);
bw_closed   = imdilate(bw_filled, se_close);
bw_closed   = imerode(bw_closed, se_close);

% 8. Masque lissé
figure; imshow(bw_closed);
title('8. Fermeture morphologique');

% Coloration des poumons en bleu sur l'image originale
img_rgb = repmat(img_gray, [1 1 3]);
img_rgb = im2double(img_rgb);

R = img_rgb(:,:,1);
G = img_rgb(:,:,2);
B = img_rgb(:,:,3);

mask = bw_closed;  % masque final plein et lissé
R(mask) = 0;
G(mask) = 0;
B(mask) = 1;

img_rgb(:,:,1) = R;
img_rgb(:,:,2) = G;
img_rgb(:,:,3) = B;

% 9. Affichage final
figure; imshow(img_rgb);
title('9. Poumons colorés en bleu (trous comblés)');

