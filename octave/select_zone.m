% Nettoyage
close all;
clear;

% Chargement de l'image
img = imread('Chest sain-0001.jpeg');

% Conversion en niveaux de gris si nécessaire
if ndims(img) == 3
    img_gray = rgb2gray(img);
else
    img_gray = img;
end

% Affichage de l'image complète
figure; imshow(img_gray);
title("Image complète");

% Définir manuellement la zone d'intérêt
% Format : [x, y, largeur, hauteur]
zone = [625, 425, 700, 650];

x = zone(1);
y = zone(2);
w = zone(3);
h = zone(4);

% Vérification des limites de l’image
[img_h, img_w] = size(img_gray);
x_end = min(x + w - 1, img_w);
y_end = min(y + h - 1, img_h);

% Extraction de la zone
zone_roi = img_gray(y:y_end, x:x_end);

% Affichage de la zone extraite
figure; imshow(zone_roi);
title("Zone d'intérêt extraite");

