close all; clear;

%Liste des images à traiter
image_list = {
    "Chest Pneumo 0002.jpeg",
    "Chest sain-0001.jpeg"
};

% Boucle sur chaque image
for idx_img = 1:length(image_list)
    filename = image_list{idx_img};
    img = imread(filename);

    % 1. Conversion en niveaux de gris
    if ndims(img) == 3
        img_gray = rgb2gray(img);
    else
        img_gray = img;
    end

    % 2. Amélioration du contraste
    img_contrast = imadjust(img_gray);

    % 3. Préparation image RGB
    img_rgb = im2double(repmat(img_contrast, [1, 1, 3]));

    % ========== SEGMENTATION DES POUMONS ==========
    low = prctile(double(img_contrast(:)), 10);
    high = prctile(double(img_contrast(:)), 45);
    bw = (img_contrast >= low) & (img_contrast <= high);

    [labeled, num] = bwlabel(bw);
    stats = regionprops(labeled, 'Area', 'Centroid');

    [H, W] = size(bw);
    center = [W/2, H/2];
    valid_regions = struct('Area', {}, 'Index', {});
    count = 0;

    for i = 1:num
        region_center = stats(i).Centroid;
        dx = abs(region_center(1) - center(1));
        dy = abs(region_center(2) - center(2));
        if dx <= 0.3 * W && dy <= 0.3 * H
            count = count + 1;
            valid_regions(count).Area = stats(i).Area;
            valid_regions(count).Index = i;
        end
    end

    if length(valid_regions) >= 2
        [~, sort_idx] = sort([valid_regions.Area], 'descend');
        idx = [valid_regions(sort_idx(1)).Index, valid_regions(sort_idx(2)).Index];
        mask_poumon = ismember(labeled, idx);
    else
        mask_poumon = bw;  % fallback
    end

    % ========== SEGMENTATION DU COEUR ==========
    values = double(img_gray(:));
    low_thresh = prctile(values, 65);
    high_thresh = prctile(values, 91);
    mask_global = (img_gray >= low_thresh) & (img_gray <= high_thresh);

    zone_width = round(W * 0.7);
    zone_height = round(H * 0.45);
    x_start = round(W/2 - zone_width/2);
    x_end = x_start + zone_width - 1;
    y_start = round(H/2 - zone_height/2) + round(H*0.1);
    y_end = y_start + zone_height - 1;

    mask_roi = mask_global(y_start:y_end, x_start:x_end);
    img_roi = img_gray(y_start:y_end, x_start:x_end);

    se_open = ones(10);
    se_close = ones(7);
    mask_clean = imerode(mask_roi, se_open);
    mask_clean = imdilate(mask_clean, se_open);
    mask_clean = imdilate(mask_clean, se_close);
    mask_clean = imerode(mask_clean, se_close);

    labeled = bwlabel(mask_clean);
    stats = regionprops(labeled, 'Area');
    areas = [stats.Area];
    [~, idx2] = sort(areas, 'descend');
    nKeep = min(2, numel(idx2));
    bw_heart = ismember(labeled, idx2(1:nKeep));

    se = ones(3);
    mask_filled = imdilate(bw_heart, se);
    mask_filled = imerode(mask_filled, se);
    mask_filled = imfill(mask_filled, 'holes');

    mask_coeur = false(size(img_gray));
    mask_coeur(y_start:y_end, x_start:x_end) = mask_filled;

    % ========== SUPERPOSITION DES MASQUES ==========
    alpha = 0.5;
    for c = 1:3
        channel = img_rgb(:,:,c);
        if c == 3
            channel(mask_poumon) = alpha * 1 + (1 - alpha) * channel(mask_poumon);
        else
            channel(mask_poumon) = alpha * 0 + (1 - alpha) * channel(mask_poumon);
        end
        img_rgb(:,:,c) = channel;
    end

    R = img_rgb(:,:,1);
    G = img_rgb(:,:,2);
    B = img_rgb(:,:,3);
    R(mask_coeur) = alpha * 1 + (1 - alpha) * R(mask_coeur);
    G(mask_coeur) = alpha * 0 + (1 - alpha) * G(mask_coeur);
    B(mask_coeur) = alpha * 0 + (1 - alpha) * B(mask_coeur);
    img_rgb(:,:,1) = R;
    img_rgb(:,:,2) = G;
    img_rgb(:,:,3) = B;

    % ========== AFFICHAGE ET SAUVEGARDE ==========
    figure; imshow(img_rgb);
    title(sprintf("Segmentation de : %s", filename), 'Interpreter', 'none');

    % Sauvegarde optionnelle
    [~, name, ~] = fileparts(filename);
    imwrite(img_rgb, sprintf("segmentation_%s.png", name));
end

