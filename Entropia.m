clc; clear; close all;

% Cargar imagen
imagen = imread('postips.png');
imagen_gray = rgb2gray(imagen);

% Reducir ruido con filtro de mediana en lugar de gaussiano
imagen_filtro = medfilt2(imagen_gray, [5 5]);

% Binarización con umbral manual adaptado a los post-its
nivel_umbral = graythresh(imagen_filtro);
imagen_binaria = imbinarize(imagen_filtro, nivel_umbral * 0.95); % Ajustamos el umbral

% Aplicar apertura morfológica para eliminar ruido
se = strel('disk', 8);  % Elemento estructurante más grande
imagen_binaria = imopen(imagen_binaria, se);

% Filtrar solo los objetos más grandes (los post-its)
imagen_binaria = bwareafilt(imagen_binaria, 3); % Nos quedamos solo con los 3 más grandes

% Detección de contornos de los post-its
[B, L] = bwboundaries(imagen_binaria, 'noholes');

% Mostrar imagen con bordes
figure;
imshow(imagen);
hold on;

num_postits = length(B);
disp(['Número de post-its detectados: ', num2str(num_postits)]);

% Convertimos a HSV para análisis de color
imagenHSV = rgb2hsv(imagen);
H = imagenHSV(:,:,1);
S = imagenHSV(:,:,2);
V = imagenHSV(:,:,3);

for k = 1:num_postits
    boundary = B{k};

    % Dibujar contornos en verde
    plot(boundary(:,2), boundary(:,1), 'g', 'LineWidth', 3);

    % Crear máscara de la región detectada
    mask_region = poly2mask(boundary(:,2), boundary(:,1), size(imagen,1), size(imagen,2));

    % Extraer valores HSV dentro de la región
    H_values = H(mask_region);
    S_values = S(mask_region);
    V_values = V(mask_region);

    % Filtrar colores en base al tono H
    H_mean = mean(H_values(:));

    if H_mean < 0.05 || H_mean > 0.95
        detected_color = 'Rojo';
    elseif H_mean < 0.1
        detected_color = 'Rosa';
    elseif H_mean < 0.18
        detected_color = 'Amarillo';
    elseif H_mean < 0.4
        detected_color = 'Azul';
    else
        detected_color = 'Verde';
    end

    % Mostrar en consola
    disp(['Post-it ', num2str(k), ': ', detected_color]);
end

hold off;
