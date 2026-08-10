%% 1. Гистограмма
img = imread('lab1photo2.jpg');
I = rgb2gray(img);
I_low = imadjust(I, [0 1], [0.3 0.7]);

figure('Name', 'Гистограмма');
subplot(1,2,1);
imshow(I_low);
title('Слабоконтрастное изображение');

subplot(1,2,2);
imhist(I_low);
title('Гистограмма');
xlabel('Интенсивность');
ylabel('Количество пикселей');

[counts, bins] = imhist(I_low);
save('hist_data.mat', 'counts', 'bins');

%% 2. Проекции
img = imread('photo.jpg');
[numRows, numCols, Layers] = size(img);

figure('Name', 'Проекции и границы');

subplot(3, 1, 1);
horizontal_projection = zeros(numCols, 1);
for i = 1:numCols
    horizontal_projection(i,1) = (round(sum(img(:,i,1))) + ...
                                  round(sum(img(:,i,2))) + ...
                                  round(sum(img(:,i,3)))) / (256*3);
end
plot(horizontal_projection);
title('Горизонтальная проекция');
xlabel('Столбец');

subplot(3, 1, 2);
vertical_projection = zeros(numRows, 1);
for i = 1:numRows
    vertical_projection(i,1) = (round(sum(img(i,:,1))) + ...
                                round(sum(img(i,:,2))) + ...
                                round(sum(img(i,:,3)))) / (256*3);
end
plot(vertical_projection);
title('Вертикальная проекция');
xlabel('Строка');

subplot(3, 1, 3);
imshow(img);
title('Изображение с границами объектов');
hold on;

threshold = 0.999 * max(horizontal_projection);
for i = 2:numCols
    if (horizontal_projection(i) < threshold && horizontal_projection(i-1) >= threshold) || ...
       (horizontal_projection(i) >= threshold && horizontal_projection(i-1) < threshold)
        line([i i], [1 numRows], 'Color', 'b', 'LineWidth', 1.5);
    end
end

threshold = 0.999 * max(vertical_projection);
for i = 2:numRows
    if (vertical_projection(i) < threshold && vertical_projection(i-1) >= threshold) || ...
       (vertical_projection(i) >= threshold && vertical_projection(i-1) < threshold)
        line([1 numCols], [i i], 'Color', 'r', 'LineWidth', 1.5);
    end
end


%% 3. Профили
figure('Name', 'Профили');

text_img = imread('lab1photo4.png');
[numRows, numCols, Layers] = size(text_img);

subplot(2, 1, 1);
imshow(text_img);
title('Изображение с текстом');

subplot(2, 1, 2);
x = [1 numCols];
y = [ceil(numRows/2) ceil(numRows/2)];
improfile(text_img, x, y);
grid on;
title('Профиль изображения');