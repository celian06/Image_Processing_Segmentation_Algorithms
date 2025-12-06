close all; clear;

% 1. Liste des images
images = {"Tumeur encéphale.png", "Tumeur encéphale2.png"};

for i = 1:length(images)
    image_name = images{i};
    disp(["Traitement de l'image : ", image_name]);

    % 2. Chargement de l'image
    img = imread(image_name);

    % 3. Conversion en niveaux de gris
    if ndims(img) == 3
        img_gray = rgb2gray(img);
    else
        img_gray = img;
    end

    % 4. Amélioration du contraste
    img_contrast = imadjust(img_gray);

    % 5. Préparation image RGB
    img_rgb = im2double(repmat(img_contrast, [1, 1, 3]));

    %% 6. SEGMENTATION TUMEUR (ROUGE
    if strcmp(image_name, "Tumeur encéphale.png")
        zone1 = [250, 250, 225, 400];  % Pour image 1
    else
        zone1 = [450, 400, 75, 75];    % Pour image 2
    end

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

    %% 7. SEGMENTATION LOBE (VIOLET)
    if strcmp(image_name, "Tumeur encéphale.png")
        zone2 = [200, 250, 275, 450];  % Pour image 1
    else
        zone2 = [100, 75, 600, 500];   % Pour image 2
    end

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
            if c == 1 || c == 3  % Violet = Rouge + Bleu
                channel(region2) = alpha * 1 + (1 - alpha) * channel(region2);
            else
                channel(region2) = alpha * 0 + (1 - alpha) * channel(region2);
            end
            roi_rgb2(:,:,c) = channel;
        end
        img_rgb(y2:y2_end, x2:x2_end, :) = roi_rgb2;
    end

    %% 8. Affichage final
    figure('Name', ['Résultat final - ', image_name]);
    imshow(img_rgb);
    title(['Résultat final : ', image_name, ' (rouge = tumeur, violet = lobe)']);
end

