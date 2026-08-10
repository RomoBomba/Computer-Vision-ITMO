img1 = imread("lab3photo1.jpg")
img2 = imread("lab3photo2.jpg")

gray1 = rgb2gray(img1);
gray2 = rgb2gray(img2);
figure('Name', 'Исходные изображения', 'NumberTitle', 'off');
subplot(2,2,1); imshow(img1); title('Цветное изображение 1');
subplot(2,2,2); imshow(gray1); title('Grayscale 1');
subplot(2,2,3); imshow(img2); title('Цветное изображение 2');
subplot(2,2,4); imshow(gray2); title('Grayscale 2');

figure('Name', 'Гистограммы изображений', 'NumberTitle', 'off');
subplot(2,2,1); imhist(gray1); title('Гистограмма grayscale 1');
subplot(2,2,2); imhist(gray2); title('Гистограмма grayscale 2');
subplot(2,2,3); imhist(img1); title('Гистограмма цветного 1');
subplot(2,2,4); imhist(img2); title('Гистограмма цветного 2');


function out = intensity_slicing(img, type, low, high, new_value)
    if nargin < 5, new_value = 128; end
    img = double(img);
    out = zeros(size(img));
    for c = 1:size(img,3)
        channel = img(:,:,c);
        mask = (channel >= low) & (channel <= high);
        switch type
            case 1
                channel_out = 255 * mask;
            case 2
                channel_out = channel .* mask;
            case 3
                channel_out = new_value * mask;
        end
        out(:,:,c) = channel_out;
    end
    out = uint8(round(out));
end

low = 80; high = 180; new = 200;

for img_idx = 1:2
    if img_idx == 1
        img_cur = img1; gray_cur = gray1; name = 'Собака';
    else
        img_cur = img2; gray_cur = gray2; name = 'Дерево';
    end
    
    figure('Name', ['Яркостной срез - ' name], 'NumberTitle', 'off');
    for type = 1:3
        res_color = intensity_slicing(img_cur, type, low, high, new);
        res_gray = rgb2gray(res_color);
        
        subplot(3,2, (type-1)*2 + 1);
        imshow(res_color); title(sprintf('Тип %d (цветной)', type));
        
        subplot(3,2, (type-1)*2 + 2);
        imhist(res_gray); title(sprintf('Гистограмма (grayscale) тип %d', type));
        xlim([0 255]);
    end
end


function out = linear_contrast(img)
    img = double(img);
    out = zeros(size(img));
    for c = 1:size(img,3)
        channel = img(:,:,c);
        minval = min(channel(:));
        maxval = max(channel(:));
        if maxval > minval
            channel_out = (channel - minval) * 255 / (maxval - minval);
        else
            channel_out = channel;
        end
        out(:,:,c) = channel_out;
    end
    out = uint8(round(out));
end

contr_color1 = linear_contrast(img1);
contr_gray1 = linear_contrast(gray1);
contr_color2 = linear_contrast(img2);
contr_gray2 = linear_contrast(gray2);

figure('Name', 'Линейное контрастирование', 'NumberTitle', 'off');
subplot(2,4,1); imshow(contr_color1); title('Цветной 1');
subplot(2,4,2); imshow(contr_gray1); title('Grayscale 1');
subplot(2,4,3); imshow(contr_color2); title('Цветной 2');
subplot(2,4,4); imshow(contr_gray2); title('Grayscale 2');
subplot(2,4,5); imhist(contr_gray1); title('Гистограмма 1');
subplot(2,4,6); imhist(contr_gray2); title('Гистограмма 2');

figure('Name', 'Линейное контрастирование grayscale с гистограммами', 'NumberTitle', 'off');
subplot(2,2,1); imshow(contr_gray1); title('Grayscale 1');
subplot(2,2,2); imhist(contr_gray1); title('Гистограмма 1');
subplot(2,2,3); imshow(contr_gray2); title('Grayscale 2');
subplot(2,2,4); imhist(contr_gray2); title('Гистограмма 2');


function out = sawtooth_contrast(img, type, n)
    img = double(img);
    out = zeros(size(img));
    
    for c = 1:size(img,3)
        channel = img(:,:,c);
        switch type
            case 1
                low_in = 80; low_out = 120;
                channel_out = interp1([0 low_in 255], [0 low_out 255], channel);
            case 2
                high_in = 200; high_out = 150;
                channel_out = interp1([0 high_in 255], [0 high_out 255], channel);
            case 3
                channel_out = interp1([0 80 180 255], [0 40 220 255], channel);
            case 4
                channel_out = 255 * mod(n * channel/255, 1);
        end
        out(:,:,c) = channel_out;
    end
    out = uint8(round(out));
end

n_periods = 3;
for img_idx = 1:2
    if img_idx == 1
        img_cur = img1; gray_cur = gray1; name = 'Собака';
    else
        img_cur = img2; gray_cur = gray2; name = 'Дерево';
    end
    
    for type = 1:4
        res_color = sawtooth_contrast(img_cur, type, n_periods);
        res_gray = sawtooth_contrast(gray_cur, type, n_periods);
        
        eval(sprintf('res_gray_%d_%d = res_gray;', img_idx, type));
        eval(sprintf('res_color_%d_%d = res_color;', img_idx, type));
    end
end

for img_idx = 1:2
    figure('Name', sprintf('Пилообразное контрастирование (изображение %d) grayscale', img_idx), 'NumberTitle', 'off');
    for type = 1:4
        subplot(4,2, (type-1)*2 + 1);
        eval(sprintf('imshow(res_gray_%d_%d);', img_idx, type));
        title(sprintf('Тип %d', type));
        subplot(4,2, (type-1)*2 + 2);
        eval(sprintf('imhist(res_gray_%d_%d);', img_idx, type));
        title('Гистограмма');
        xlim([0 255]);
    end
end


function out = solarize(img, T)
    img = double(img);
    mask = img <= T;
    out = mask .* img + (1-mask) .* (255 - img);
    out = uint8(round(out));
end

T = 128;
sol_color1 = solarize(img1, T);
sol_gray1 = solarize(gray1, T);
sol_color2 = solarize(img2, T);
sol_gray2 = solarize(gray2, T);

figure('Name', 'Соляризация', 'NumberTitle', 'off');
subplot(2,4,1); imshow(sol_color1); title('Цветной 1');
subplot(2,4,2); imshow(sol_gray1); title('Grayscale 1');
subplot(2,4,3); imshow(sol_color2); title('Цветной 2');
subplot(2,4,4); imshow(sol_gray2); title('Grayscale 2');

figure('Name', 'Соляризация grayscale с гистограммами', 'NumberTitle', 'off');
subplot(2,2,1); imshow(sol_gray1); title('Grayscale 1');
subplot(2,2,2); imhist(sol_gray1); title('Гистограмма 1');
subplot(2,2,3); imshow(sol_gray2); title('Grayscale 2');
subplot(2,2,4); imhist(sol_gray2); title('Гистограмма 2');


function out = gamma_correction(img, gamma)
    img = double(img);
    img_norm = img / 255;
    img_norm = img_norm .^ gamma;
    out = uint8(round(img_norm * 255));
end

gamma_vals = [0.5, 1, 2];

for g = 1:length(gamma_vals)
    gamma = gamma_vals(g);
    
    gamma_color1{g} = gamma_correction(img1, gamma);
    gamma_gray1{g} = gamma_correction(gray1, gamma);
    gamma_color2{g} = gamma_correction(img2, gamma);
    gamma_gray2{g} = gamma_correction(gray2, gamma);
end

figure('Name', 'Гамма-коррекция (цветные)', 'NumberTitle', 'off');
for g = 1:length(gamma_vals)
    subplot(2,3,g);
    imshow(gamma_color1{g}); title(sprintf('Собака, gamma = %.1f', gamma_vals(g)));
    subplot(2,3,g+3);
    imshow(gamma_color2{g}); title(sprintf('Дерево, gamma = %.1f', gamma_vals(g)));
end

for img_idx = 1:2
    figure('Name', sprintf('Гамма-коррекция grayscale (изображение %d)', img_idx), 'NumberTitle', 'off');
    for g = 1:length(gamma_vals)
        if img_idx == 1
            img_g = gamma_gray1{g};
        else
            img_g = gamma_gray2{g};
        end
        subplot(2,3, (g-1)*2 + 1);
        imshow(img_g); title(sprintf('gamma = %.1f', gamma_vals(g)));
        subplot(2,3, (g-1)*2 + 2);
        imhist(img_g); title('Гистограмма');
        xlim([0 255]);
    end
end


%% === Расширенный анализ (п.20) ===
% Инициализация массивов для хранения метрик
methods_list = {};
entropy_vals = [];
std_vals = [];

% Добавляем исходные изображения
methods_list{end+1} = 'Исходное 1 (собака)';
entropy_vals(end+1) = entropy(gray1);
std_vals(end+1) = std2(double(gray1));

methods_list{end+1} = 'Исходное 2 (дерево)';
entropy_vals(end+1) = entropy(gray2);
std_vals(end+1) = std2(double(gray2));

%% Яркостной срез для изображения 1
for type = 1:3
    res_slice = rgb2gray(intensity_slicing(img1, type, low, high, new));
    methods_list{end+1} = sprintf('Ярк.срез 1 тип %d', type);
    entropy_vals(end+1) = entropy(res_slice);
    std_vals(end+1) = std2(double(res_slice));
end

%% Яркостной срез для изображения 2
for type = 1:3
    res_slice = rgb2gray(intensity_slicing(img2, type, low, high, new));
    methods_list{end+1} = sprintf('Ярк.срез 2 тип %d', type);
    entropy_vals(end+1) = entropy(res_slice);
    std_vals(end+1) = std2(double(res_slice));
end

%% Линейное контрастирование
methods_list{end+1} = 'Лин.контраст 1';
entropy_vals(end+1) = entropy(contr_gray1);
std_vals(end+1) = std2(double(contr_gray1));

methods_list{end+1} = 'Лин.контраст 2';
entropy_vals(end+1) = entropy(contr_gray2);
std_vals(end+1) = std2(double(contr_gray2));

%% Пилообразное контрастирование для изображения 1
for type = 1:4
    eval(sprintf('res_gray = res_gray_1_%d;', type));
    methods_list{end+1} = sprintf('Пилообр. 1 тип %d', type);
    entropy_vals(end+1) = entropy(res_gray);
    std_vals(end+1) = std2(double(res_gray));
end

%% Пилообразное контрастирование для изображения 2
for type = 1:4
    eval(sprintf('res_gray = res_gray_2_%d;', type));
    methods_list{end+1} = sprintf('Пилообр. 2 тип %d', type);
    entropy_vals(end+1) = entropy(res_gray);
    std_vals(end+1) = std2(double(res_gray));
end

%% Соляризация
methods_list{end+1} = 'Соляризация 1';
entropy_vals(end+1) = entropy(sol_gray1);
std_vals(end+1) = std2(double(sol_gray1));

methods_list{end+1} = 'Соляризация 2';
entropy_vals(end+1) = entropy(sol_gray2);
std_vals(end+1) = std2(double(sol_gray2));

%% Гамма-коррекция для изображения 1
for g = 1:length(gamma_vals)
    methods_list{end+1} = sprintf('Гамма 1 γ=%.1f', gamma_vals(g));
    entropy_vals(end+1) = entropy(gamma_gray1{g});
    std_vals(end+1) = std2(double(gamma_gray1{g}));
end

%% Гамма-коррекция для изображения 2
for g = 1:length(gamma_vals)
    methods_list{end+1} = sprintf('Гамма 2 γ=%.1f', gamma_vals(g));
    entropy_vals(end+1) = entropy(gamma_gray2{g});
    std_vals(end+1) = std2(double(gamma_gray2{g}));
end

%% Вывод таблицы в командное окно
fprintf('\n=== СВОДНАЯ ТАБЛИЦА МЕТРИК ===\n');
fprintf('%s\n', repmat('=', 70, 1));
fprintf('%-35s %12s %15s\n', 'Метод', 'Энтропия', 'Стд.отклонение');
fprintf('%s\n', repmat('-', 70, 1));

for i = 1:length(methods_list)
    fprintf('%-35s %12.4f %15.2f\n', methods_list{i}, entropy_vals(i), std_vals(i));
end
fprintf('%s\n', repmat('=', 70, 1));

%% Находим лучшие методы
% По максимальной энтропии
[~, idx_max_entropy] = max(entropy_vals);
fprintf('\nМаксимальная энтропия: %.4f (%s)\n', entropy_vals(idx_max_entropy), methods_list{idx_max_entropy});

% По максимальному стандартному отклонению (контрасту)
[~, idx_max_std] = max(std_vals);
fprintf('Максимальный контраст: %.2f (%s)\n', std_vals(idx_max_std), methods_list{idx_max_std});

% Сравнение с исходными
fprintf('\n--- Сравнение с исходными изображениями ---\n');
fprintf('Исходное 1: энтропия=%.4f, стд.откл=%.2f\n', entropy_vals(1), std_vals(1));
fprintf('Исходное 2: энтропия=%.4f, стд.откл=%.2f\n', entropy_vals(2), std_vals(2));