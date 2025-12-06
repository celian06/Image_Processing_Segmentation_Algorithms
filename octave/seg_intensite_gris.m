

% Lecture et conversion en niveaux de gris
img = imread('Tumeur encéphale2.png');
if ndims(img) == 3
    img = rgb2gray(img);
end
img = double(img);

% Déclaration des variables globales nécessaires à la fonction callback
global hLow hHigh hIm hTxt img

% Création de la figure
hFig = figure('Name','Segmentation Binaire','NumberTitle','off');

% Affichage initial
hAx = axes('Parent', hFig);
hIm = imshow(uint8(zeros(size(img))), 'Parent', hAx);
hTxt = text(10, 10, '', 'Color', 'g', 'FontSize', 12, 'Parent', hAx);

% Slider pour low
hLow = uicontrol('Parent', hFig, 'Style', 'slider', ...
    'Min', 0, 'Max', 100, 'Value', 0, ...
    'Units', 'normalized', 'Position', [0.15 0.02 0.3 0.04], ...
    'Callback', @updateDisplay);
uicontrol('Parent', hFig, 'Style', 'text', ...
    'Units','normalized','Position',[0.02 0.02 0.1 0.04], ...
    'String','Low %');

% Slider pour high
hHigh = uicontrol('Parent', hFig, 'Style', 'slider', ...
    'Min', 0, 'Max', 100, 'Value', 25, ...
    'Units', 'normalized', 'Position', [0.6 0.02 0.3 0.04], ...
    'Callback', @updateDisplay);
uicontrol('Parent', hFig, 'Style', 'text', ...
    'Units','normalized','Position',[0.47 0.02 0.1 0.04], ...
    'String','High %');

% Fonction de mise à jour du display
function updateDisplay(~,~)
    global hLow hHigh hIm hTxt img

    lp = round(get(hLow, 'Value'));
    hp = round(get(hHigh, 'Value'));

    % Garantir lp <= hp
    if lp > hp
        lp = hp;
        set(hLow, 'Value', lp);
    end

    % Calcul des percentiles
    lowv = prctile(img(:), lp);
    highv = prctile(img(:), hp);

    % Segmentation
    mask = (img >= lowv) & (img <= highv);
    out = uint8(mask) * 255;

    % Mise à jour de l'image et du texte
    set(hIm, 'CData', out);
    str = sprintf('Low %d%% (%.1f)  High %d%% (%.1f)', lp, lowv, hp, highv);
    set(hTxt, 'String', str);
end

% Appel initial
updateDisplay();

