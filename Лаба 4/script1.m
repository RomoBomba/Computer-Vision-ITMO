img1 = imread('1.png');
img2 = imread('2.jpg');

img1_double = im2double(img1);
img2_double = im2double(img2);

original_images = {img1, img2};
titles_original = {'Исходное изображение 1 (с шумом)', 'Исходное изображение 2 (чистое)'};

figure('Name', 'Исходные изображения', 'NumberTitle', 'off');
for i = 1:2
    subplot(1,2,i);
    imshow(original_images{i});
    title(titles_original{i});
end

%% 3. Медианная фильтрация с заданным размером окна
window_size1 = 5;
window_size2 = 3;
img1_med = medfilt3(img1_double, [window_size1, window_size1, 1]);
img2_med = medfilt3(img2_double, [window_size2, window_size2, 1]);
img1_med_uint = im2uint8(img1_med);
img2_med_uint = im2uint8(img2_med);

%% 4. Отображение результатов медианной фильтрации
figure('Name', 'Медианная фильтрация', 'NumberTitle', 'off');
subplot(1,2,1);
imshow(img1_med_uint);
title(['Медианный фильтр (', num2str(window_size1), 'x', num2str(window_size1), ')']);
subplot(1,2,2);
imshow(img2_med_uint);
title(['Медианный фильтр (', num2str(window_size2), 'x', num2str(window_size2), ')']);

%% 5. Фильтрация Гаусса (3x3 и 5x5) для каждого изображения (поканально)
sigma3 = 0.5;
sigma5 = 1.0;
h3 = fspecial('gaussian', [3 3], sigma3);
h5 = fspecial('gaussian', [5 5], sigma5);
img1_gauss3 = imfilter(img1_double, h3, 'replicate');
img1_gauss5 = imfilter(img1_double, h5, 'replicate');
img2_gauss3 = imfilter(img2_double, h3, 'replicate');
img2_gauss5 = imfilter(img2_double, h5, 'replicate');
img1_gauss3_uint = im2uint8(img1_gauss3);
img1_gauss5_uint = im2uint8(img1_gauss5);
img2_gauss3_uint = im2uint8(img2_gauss3);
img2_gauss5_uint = im2uint8(img2_gauss5);

%% 6. Отображение результатов фильтрации Гаусса
figure('Name', 'Фильтрация Гаусса (3x3 и 5x5)', 'NumberTitle', 'off');
subplot(2,2,1);
imshow(img1_gauss3_uint);
title('Изобр.1, Гаусс 3x3, \sigma=0.5');
subplot(2,2,2);
imshow(img1_gauss5_uint);
title('Изобр.1, Гаусс 5x5, \sigma=1.0');
subplot(2,2,3);
imshow(img2_gauss3_uint);
title('Изобр.2, Гаусс 3x3, \sigma=0.5');
subplot(2,2,4);
imshow(img2_gauss5_uint);
title('Изобр.2, Гаусс 5x5, \sigma=1.0');

%% 8. Градиентная фильтрация Робертса
function filtered = apply_filter_per_channel(img, mask)
    filtered = zeros(size(img));
    for c = 1:size(img, 3)
        filtered(:,:,c) = imfilter(img(:,:,c), mask, 'replicate');
    end
end

roberts_x = [1 0; 0 -1];
roberts_y = [0 1; -1 0];
img1_robx = apply_filter_per_channel(img1_double, roberts_x);
img1_roby = apply_filter_per_channel(img1_double, roberts_y);
img2_robx = apply_filter_per_channel(img2_double, roberts_x);
img2_roby = apply_filter_per_channel(img2_double, roberts_y);
img1_rob_grad = sqrt(img1_robx.^2 + img1_roby.^2);
img2_rob_grad = sqrt(img2_robx.^2 + img2_roby.^2);
img1_robx_norm = mat2gray(img1_robx);
img1_roby_norm = mat2gray(img1_roby);
img1_rob_grad_norm = mat2gray(img1_rob_grad);
img2_robx_norm = mat2gray(img2_robx);
img2_roby_norm = mat2gray(img2_roby);
img2_rob_grad_norm = mat2gray(img2_rob_grad);

%% 9. Отображение результатов Робертса для обоих изображений
figure('Name', 'Градиент Робертса', 'NumberTitle', 'off');
% Для первого изображения
subplot(2,3,1);
imshow(im2uint8(img1_robx_norm));
title('Изобр.1: Робертс Gx');
subplot(2,3,2);
imshow(im2uint8(img1_roby_norm));
title('Изобр.1: Робертс Gy');
subplot(2,3,3);
imshow(im2uint8(img1_rob_grad_norm));
title('Изобр.1: |Grad|');
% Для второго изображения
subplot(2,3,4);
imshow(im2uint8(img2_robx_norm));
title('Изобр.2: Робертс Gx');
subplot(2,3,5);
imshow(im2uint8(img2_roby_norm));
title('Изобр.2: Робертс Gy');
subplot(2,3,6);
imshow(im2uint8(img2_rob_grad_norm));
title('Изобр.2: |Grad|');

%% 10. Фильтрация Превитта (горизонтальная, вертикальная, градиент)
prewitt_x = [-1 -1 -1; 0 0 0; 1 1 1];
prewitt_y = [-1 0 1; -1 0 1; -1 0 1];
img1_prew_x = apply_filter_per_channel(img1_double, prewitt_x);
img1_prew_y = apply_filter_per_channel(img1_double, prewitt_y);
img2_prew_x = apply_filter_per_channel(img2_double, prewitt_x);
img2_prew_y = apply_filter_per_channel(img2_double, prewitt_y);
img1_prew_grad = sqrt(img1_prew_x.^2 + img1_prew_y.^2);
img2_prew_grad = sqrt(img2_prew_x.^2 + img2_prew_y.^2);
img1_prew_x_norm = mat2gray(img1_prew_x);
img1_prew_y_norm = mat2gray(img1_prew_y);
img1_prew_grad_norm = mat2gray(img1_prew_grad);
img2_prew_x_norm = mat2gray(img2_prew_x);
img2_prew_y_norm = mat2gray(img2_prew_y);
img2_prew_grad_norm = mat2gray(img2_prew_grad);

%% 11. Отображение результатов Превитта
figure('Name', 'Градиент Превитта', 'NumberTitle', 'off');
% Первое изображение
subplot(2,3,1);
imshow(im2uint8(img1_prew_x_norm));
title('Изобр.1: Превитт Gx');
subplot(2,3,2);
imshow(im2uint8(img1_prew_y_norm));
title('Изобр.1: Превитт Gy');
subplot(2,3,3);
imshow(im2uint8(img1_prew_grad_norm));
title('Изобр.1: |Grad|');
% Второе изображение
subplot(2,3,4);
imshow(im2uint8(img2_prew_x_norm));
title('Изобр.2: Превитт Gx');
subplot(2,3,5);
imshow(im2uint8(img2_prew_y_norm));
title('Изобр.2: Превитт Gy');
subplot(2,3,6);
imshow(im2uint8(img2_prew_grad_norm));
title('Изобр.2: |Grad|');

%% 12. Фильтрация Собеля (горизонтальная, вертикальная, градиент)
sobel_x = [-1 -2 -1; 0 0 0; 1 2 1];
sobel_y = [-1 0 1; -2 0 2; -1 0 1];
img1_sobel_x = apply_filter_per_channel(img1_double, sobel_x);
img1_sobel_y = apply_filter_per_channel(img1_double, sobel_y);
img2_sobel_x = apply_filter_per_channel(img2_double, sobel_x);
img2_sobel_y = apply_filter_per_channel(img2_double, sobel_y);
img1_sobel_grad = sqrt(img1_sobel_x.^2 + img1_sobel_y.^2);
img2_sobel_grad = sqrt(img2_sobel_x.^2 + img2_sobel_y.^2);
img1_sobel_x_norm = mat2gray(img1_sobel_x);
img1_sobel_y_norm = mat2gray(img1_sobel_y);
img1_sobel_grad_norm = mat2gray(img1_sobel_grad);
img2_sobel_x_norm = mat2gray(img2_sobel_x);
img2_sobel_y_norm = mat2gray(img2_sobel_y);
img2_sobel_grad_norm = mat2gray(img2_sobel_grad);

%% 13. Отображение результатов Собеля
figure('Name', 'Градиент Собеля', 'NumberTitle', 'off');
% Первое изображение
subplot(2,3,1);
imshow(im2uint8(img1_sobel_x_norm));
title('Изобр.1: Собель Gx');
subplot(2,3,2);
imshow(im2uint8(img1_sobel_y_norm));
title('Изобр.1: Собель Gy');
subplot(2,3,3);
imshow(im2uint8(img1_sobel_grad_norm));
title('Изобр.1: |Grad|');
% Второе изображение
subplot(2,3,4);
imshow(im2uint8(img2_sobel_x_norm));
title('Изобр.2: Собель Gx');
subplot(2,3,5);
imshow(im2uint8(img2_sobel_y_norm));
title('Изобр.2: Собель Gy');
subplot(2,3,6);
imshow(im2uint8(img2_sobel_grad_norm));
title('Изобр.2: |Grad|');

%% 14. Высокочастотная фильтрация Лапласа (3x3 и 5x5)
laplacian3 = [0 -1 0; -1 4 -1; 0 -1 0];
laplacian5 = [ -1 -1 -1 -1 -1;
               -1 -1 -1 -1 -1;
               -1 -1 24 -1 -1;
               -1 -1 -1 -1 -1;
               -1 -1 -1 -1 -1 ] / 16;

img1_lap3 = apply_filter_per_channel(img1_double, laplacian3);
img1_lap5 = apply_filter_per_channel(img1_double, laplacian5);
img2_lap3 = apply_filter_per_channel(img2_double, laplacian3);
img2_lap5 = apply_filter_per_channel(img2_double, laplacian5);
img1_lap3_disp = mat2gray(abs(img1_lap3));
img1_lap5_disp = mat2gray(abs(img1_lap5));
img2_lap3_disp = mat2gray(abs(img2_lap3));
img2_lap5_disp = mat2gray(abs(img2_lap5));

%% 15. Отображение результатов Лапласа
figure('Name', 'Фильтр Лапласа', 'NumberTitle', 'off');
% Первое изображение
subplot(2,2,1);
imshow(im2uint8(img1_lap3_disp));
title('Изобр.1: Лаплас 3x3');
subplot(2,2,2);
imshow(im2uint8(img1_lap5_disp));
title('Изобр.1: Лаплас 5x5');
% Второе изображение
subplot(2,2,3);
imshow(im2uint8(img2_lap3_disp));
title('Изобр.2: Лаплас 3x3');
subplot(2,2,4);
imshow(im2uint8(img2_lap5_disp));
title('Изобр.2: Лаплас 5x5');

%% 16. Фильтрация повышения резкости
k = 0.8;
img1_sharp = img1_double - k * img1_lap3;
img2_sharp = img2_double - k * img2_lap3;
img1_sharp = max(min(img1_sharp, 1), 0);
img2_sharp = max(min(img2_sharp, 1), 0);
img1_sharp_uint = im2uint8(img1_sharp);
img2_sharp_uint = im2uint8(img2_sharp);

%% 17. Отображение повышения резкости
figure('Name', 'Повышение резкости', 'NumberTitle', 'off');
subplot(2,2,1);
imshow(img1_double);
title('Исходное изобр.1');
subplot(2,2,2);
imshow(img1_sharp_uint);
title(['Изобр.1 с повыш. резкости, k=', num2str(k)]);
subplot(2,2,3);
imshow(img2_double);
title('Исходное изобр.2');
subplot(2,2,4);
imshow(img2_sharp_uint);
title(['Изобр.2 с повыш. резкости, k=', num2str(k)]);