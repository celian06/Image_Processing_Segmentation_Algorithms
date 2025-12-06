close all; clear;

% 1. Chargement de l'image
img = imread("Tumeur encéphale.png");

% 2. Conversion en niveaux de gris
if ndims(img) == 3
    img_gray = rgb2gray(img);
else
    img_gray = img;
end
figure; imshow(img_gray); title("1. Image originale (niveaux de gris)");

% 3. Amélioration du contraste
img_contrast = imadjust(img_gray);
figure; imshow(img_contrast); title("2. Image avec contraste amélioré");

% 4. Préparation image RGB
img_rgb = im2double(repmat(img_contrast, [1, 1, 3]));

% --- SEGMENTATION DES SINUS (VERT) ---
zone_sinus = [500, 275, 225, 400];
x = zone_sinus(1); y = zone_sinus(2); w = zone_sinus(3); h = zone_sinus(4);
x_end = min(x + w - 1, size(img_contrast, 2));
y_end = min(y + h - 1, size(img_contrast, 1));

roi_gray = img_contrast(y:y_end, x:x_end);
low_thresh = prctile(double(img_contrast(:)), 0);
high_thresh = prctile(double(img_contrast(:)), 55);
roi_mask = (roi_gray >= low_thresh) & (roi_gray <= high_thresh);

labeled = bwlabel(roi_mask);
stats = regionprops(labeled, 'Area');

if length(stats) >= 2
    [~, sorted_indices] = sort([stats.Area], 'descend');
    idx1 = sorted_indices(1);
    idx2 = sorted_indices(2);
    largest_regions = ismember(labeled, [idx1, idx2]);

    roi_rgb = img_rgb(y:y_end, x:x_end, :);
    alpha = 0.5;
    for c = 1:3
        channel = roi_rgb(:,:,c);
        if c == 2  % Vert
            channel(largest_regions) = alpha * 1 + (1 - alpha) * channel(largest_regions);
        else
            channel(largest_regions) = alpha * 0 + (1 - alpha) * channel(largest_regions);
        end
        roi_rgb(:,:,c) = channel;
    end
    img_rgb(y:y_end, x:x_end, :) = roi_rgb;
end

%% --- SEGMENTATION DE LA TUMEUR (ROUGE) ---
zone1 = [250, 250, 225, 400];
x1 = zone1(1); y1 = zone1(2); w1 = zone1(3); h1 = zone1(4);
x1_end = min(x1 + w1 - 1, size(img_gray, 2));
y1_end = min(y1 + h1 - 1, size(img_gray, 1));
roi1 = img_contrast(y1:y1_end, x1:x1_end);

low1 = prctile(double(img_contrast(:)), 60);
high1 = prctile(double(img_contrast(:)), 90);
mask1 = ~(roi1 >= low1 & roi1 <= high1);
labeled1 = bwlabel(mask1);
stats1 = regionprops(labeled1, 'Area');

if ~isempty(stats1)
    [~, idx1] = max([stats1.Area]);
    region1 = ismember(labeled1, idx1);

    roi_rgb1 = img_rgb(y1:y1_end, x1:x1_end, :);
    alpha = 0.5;
    for c = 1:3
        channel = roi_rgb1(:,:,c);
        if c == 1  % Rouge
            channel(region1) = alpha * 1 + (1 - alpha) * channel(region1);
        else
            channel(region1) = alpha * 0 + (1 - alpha) * channel(region1);
        end
        roi_rgb1(:,:,c) = channel;
    end
    img_rgb(y1:y1_end, x1:x1_end, :) = roi_rgb1;
end

%% --- SEGMENTATION DES LOBES CÉRÉBRAUX (VIOLET) ---
zone2 = [200, 250, 275, 450];
x2 = zone2(1); y2 = zone2(2); w2 = zone2(3); h2 = zone2(4);
x2_end = min(x2 + w2 - 1, size(img_gray, 2));
y2_end = min(y2 + h2 - 1, size(img_gray, 1));
roi2 = img_gray(y2:y2_end, x2:x2_end);

low2 = prctile(double(img_gray(:)), 55);
high2 = prctile(double(img_gray(:)), 85);
mask2 = (roi2 >= low2) & (roi2 <= high2);
labeled2 = bwlabel(mask2);
stats2 = regionprops(labeled2, 'Area');

if ~isempty(stats2)
    [~, idx2] = max([stats2.Area]);
    region2 = ismember(labeled2, idx2);

    roi_rgb2 = img_rgb(y2:y2_end, x2:x2_end, :);
    alpha = 0.5;
    for c = 1:3
        channel = roi_rgb2(:,:,c);
        if c == 1 || c == 3  % Rouge + Bleu = Violet
            channel(region2) = alpha * 1 + (1 - alpha) * channel(region2);
        else
            channel(region2) = alpha * 0 + (1 - alpha) * channel(region2);
        end
        roi_rgb2(:,:,c) = channel;
    end
    img_rgb(y2:y2_end, x2:x2_end, :) = roi_rgb2;
end

%% --- Affichage final ---
figure; imshow(img_rgb);
title("Superposition : sinus (vert), tumeur (rouge), lobes cérébraux (violet)");

