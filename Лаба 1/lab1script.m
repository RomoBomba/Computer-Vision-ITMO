img1 = imread('lab1photo1.jpg');
img2 = imread('lab1photo2.jpg');

figure;
subplot(1,2,1);
imshow(img1);
title('Изображение 1');

subplot(1,2,2);
imshow(img2);
title('Изображение 2');


I = img1;

I_color = I;

I_gray = rgb2gray(I_color);

R = I_color(:,:,1);
G = I_color(:,:,2);
B = I_color(:,:,3);

subplot(3, 3, 1)
imshow(I)
title('original image')

subplot(3, 3, 2)
imshow(I_gray)
title('grayscale')

subplot(3, 3, 3)
I_red = uint8(zeros(size(I)));
I_red(:,:,1) = I(:,:,1);
imshow(I_red);
title('RED extracted')

subplot(3, 3, 4)
I_green = uint8(zeros(size(I)));
I_green(:,:,2) = I(:,:,2);
imshow(I_green);
title('GREEN extracted')

subplot(3, 3, 5)
I_blue = uint8(zeros(size(I)));
I_blue(:,:,3) = I(:,:,3);
imshow(I_blue);
title('BLUE extracted')

saveas(gcf, 'channels_and_gray.png'); 


I_mean = uint8( (double(R) + double(G) + double(B)) / 3 );

figure;
subplot(1,2,1);
imshow(I_gray);
title('rgb2gray (стандартное взвешивание)');

subplot(1,2,2);
imshow(I_mean);
title('Усреднение каналов (R+G+B)/3');


thresholds = [64, 128, 192]; % 25%, 50%, 75% от 255
figure;
for i = 1:3
    subplot(1,3,i);
    BW = I_mean > thresholds(i);
    imshow(BW);
    title(sprintf('Порог (%d)', thresholds(i)));
end

saveas(gcf, 'binary_thresholds.png');