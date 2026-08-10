img = imread('lab2photo.jpg');
figure('Name', 'Исходное изображение');
imshow(img);
title('Исходное изображение');


img_flip_horiz = flipud(img);

figure('Name', 'Сравнение изображений');
subplot(1, 2, 1); 
imshow(img);
title('Исходное изображение');

subplot(1, 2, 2); 
imshow(img_flip_horiz);
title('Отражение относительно горизонтальной оси');


% Способ 1
flip_vert1 = fliplr(img);

% Способ 2
T = [-1 0 size(img,2); 0 1 0; 0 0 1];
tform = affine2d(T');
flip_vert2 = imwarp(img, tform, 'OutputView', imref2d([size(img,1), size(img,2)]));

figure('Name', 'Сравнение изображений');
subplot(1, 3, 1); 
imshow(img);
title('Исходное изображение');

subplot(1, 3, 2); 
imshow(flip_vert1);
title('Вертикальное отражение (fliplr)');

subplot(1, 3, 3); 
imshow(flip_vert2);
title('Вертикальное отражение (аффинное)');


tx = 100;
ty = 80;

% Способ 1
trans1 = imtranslate(img, [tx, ty], 'FillValues', 0);

% Способ 2
T_trans = [1 0 tx; 0 1 ty; 0 0 1];
tform_trans = affine2d(T_trans');
Rout_trans = imref2d([size(img,1) + ty, size(img,2) + tx]);
trans2 = imwarp(img, tform_trans, 'OutputView', Rout_trans, 'FillValues', 0);

figure('Name', 'Сдвиг изображения');
subplot(1, 3, 1);
imshow(img);
title('Исходное изображение');

subplot(1, 3, 2);
imshow(trans1);
title(['Сдвиг (imtranslate): tx=', num2str(tx), ', ty=', num2str(ty)]);

subplot(1, 3, 3);
imshow(trans2);
title(['Сдвиг (аффинное): tx=', num2str(tx), ', ty=', num2str(ty)]);


% Конфигурация 1: sx < 1, sy < 1, sx = sy
sx1 = 0.1; sy1 = 0.1;

% Способ 1
scale1a = imresize(img, [round(size(img,1)*sy1), round(size(img,2)*sx1)]);

% Способ 2
T_scale1 = [sx1 0 0; 0 sy1 0; 0 0 1];
tform_scale1 = affine2d(T_scale1');
Rout_scale1 = imref2d([round(size(img,1)*sy1), round(size(img,2)*sx1)]);
scale1b = imwarp(img, tform_scale1, 'OutputView', Rout_scale1, 'FillValues', 0);

figure('Name', 'Масштабирование: равномерное уменьшение');
subplot(1, 3, 1);
imshow(img);
title('Исходное изображение');
xlabel(['Размер: ', num2str(size(img,2)), 'x', num2str(size(img,1))]);

subplot(1, 3, 2);
imshow(scale1a);
title(['imresize: sx=', num2str(sx1), ', sy=', num2str(sy1)]);
xlabel(['Размер: ', num2str(size(scale1a,2)), 'x', num2str(size(scale1a,1))]);

subplot(1, 3, 3);
imshow(scale1b);
title(['аффинное: sx=', num2str(sx1), ', sy=', num2str(sy1)]);
xlabel(['Размер: ', num2str(size(scale1b,2)), 'x', num2str(size(scale1b,1))]);

% Конфигурация 2: sx > 1, sy > 1, sx = sy
sx2 = 2; sy2 = 2;

% Способ 1
scale2a = imresize(img, [round(size(img,1)*sy2), round(size(img,2)*sx2)]);

% Способ 2
T_scale2 = [sx2 0 0; 0 sy2 0; 0 0 1];
tform_scale2 = affine2d(T_scale2');
Rout_scale2 = imref2d([round(size(img,1)*sy2), round(size(img,2)*sx2)]);
scale2b = imwarp(img, tform_scale2, 'OutputView', Rout_scale2, 'FillValues', 0);

figure('Name', 'Масштабирование: равномерное увеличение');
subplot(1, 3, 1);
imshow(img);
title('Исходное изображение');
xlabel(['Размер: ', num2str(size(img,2)), 'x', num2str(size(img,1))]);

subplot(1, 3, 2);
imshow(scale2a);
title(['imresize: sx=', num2str(sx2), ', sy=', num2str(sy2)]);
xlabel(['Размер: ', num2str(size(scale2a,2)), 'x', num2str(size(scale2a,1))]);

subplot(1, 3, 3);
imshow(scale2b);
title(['аффинное: sx=', num2str(sx2), ', sy=', num2str(sy2)]);
xlabel(['Размер: ', num2str(size(scale2b,2)), 'x', num2str(size(scale2b,1))]);

% Конфигурация 3: sx < 1, sy < 1, sx != sy
sx3 = 0.1; sy3 = 0.5;

% Способ 1
scale3a = imresize(img, [round(size(img,1)*sy3), round(size(img,2)*sx3)]);

% Способ 2
T_scale3 = [sx3 0 0; 0 sy3 0; 0 0 1];
tform_scale3 = affine2d(T_scale3');
Rout_scale3 = imref2d([round(size(img,1)*sy3), round(size(img,2)*sx3)]);
scale3b = imwarp(img, tform_scale3, 'OutputView', Rout_scale3, 'FillValues', 0);

figure('Name', 'Масштабирование: неравномерное уменьшение');
subplot(1, 3, 1);
imshow(img);
title('Исходное изображение');
xlabel(['Размер: ', num2str(size(img,2)), 'x', num2str(size(img,1))]);

subplot(1, 3, 2);
imshow(scale3a);
title(['imresize: sx=', num2str(sx3), ', sy=', num2str(sy3)]);
xlabel(['Размер: ', num2str(size(scale3a,2)), 'x', num2str(size(scale3a,1))]);

subplot(1, 3, 3);
imshow(scale3b);
title(['аффинное: sx=', num2str(sx3), ', sy=', num2str(sy3)]);
xlabel(['Размер: ', num2str(size(scale3b,2)), 'x', num2str(size(scale3b,1))]);

% Конфигурация 4: sx > 1, sy > 1, sx != sy
sx4 = 5; sy4 = 2;

% Способ 1
scale4a = imresize(img, [round(size(img,1)*sy4), round(size(img,2)*sx4)]);

% Способ 2
T_scale4 = [sx4 0 0; 0 sy4 0; 0 0 1];
tform_scale4 = affine2d(T_scale4');
Rout_scale4 = imref2d([round(size(img,1)*sy4), round(size(img,2)*sx4)]);
scale4b = imwarp(img, tform_scale4, 'OutputView', Rout_scale4, 'FillValues', 0);

figure('Name', 'Масштабирование: неравномерное увеличение');
subplot(1, 3, 1);
imshow(img);
title('Исходное изображение');
xlabel(['Размер: ', num2str(size(img,2)), 'x', num2str(size(img,1))]);

subplot(1, 3, 2);
imshow(scale4a);
title(['imresize: sx=', num2str(sx4), ', sy=', num2str(sy4)]);
xlabel(['Размер: ', num2str(size(scale4a,2)), 'x', num2str(size(scale4a,1))]);

subplot(1, 3, 3);
imshow(scale4b);
title(['аффинное: sx=', num2str(sx4), ', sy=', num2str(sy4)]);
xlabel(['Размер: ', num2str(size(scale4b,2)), 'x', num2str(size(scale4b,1))]);


shx = 0.3;
shy = 0.2;

% Способ 1 - аффинное преобразование(одновременный скос)
T_shear1 = [1 shx 0; shy 1 0; 0 0 1];
tform_shear1 = affine2d(T_shear1');

new_h_shear = size(img,1) + round(abs(shy) * size(img,2));
new_w_shear = size(img,2) + round(abs(shx) * size(img,1));
Rout_shear = imref2d([new_h_shear, new_w_shear]);
shear1 = imwarp(img, tform_shear1, 'OutputView', Rout_shear, 'FillValues', 0);

% Способ 2 - последовательный скос
T_shear_x = [1 shx 0; 0 1 0; 0 0 1];
T_shear_y = [1 0 0; shy 1 0; 0 0 1];
tform_shear_x = affine2d(T_shear_x');
tform_shear_y = affine2d(T_shear_y');

temp = imwarp(img, tform_shear_x, 'OutputView', Rout_shear, 'FillValues', 0);
shear2 = imwarp(temp, tform_shear_y, 'OutputView', Rout_shear, 'FillValues', 0);

figure('Name', 'Скос изображения');
subplot(1, 3, 1);
imshow(img);
title('Исходное изображение');

subplot(1, 3, 2);
imshow(shear1);
title(['Одновременный скос: shx=', num2str(shx), ', shy=', num2str(shy)]);

subplot(1, 3, 3);
imshow(shear2);
title(['Последовательный скос: shx=', num2str(shx), ', shy=', num2str(shy)]);


theta = 30;

theta_rad = deg2rad(theta);
R_origin = [cos(theta_rad) -sin(theta_rad) 0; 
            sin(theta_rad)  cos(theta_rad) 0; 
            0               0              1];
tform_origin = affine2d(R_origin');

diag_len = ceil(sqrt(size(img,2)^2 + size(img,1)^2));
Rout_origin = imref2d([diag_len, diag_len]);
rot_origin = imwarp(img, tform_origin, 'OutputView', Rout_origin, 'FillValues', 0);

figure('Name', 'Поворот вокруг начала координат');
subplot(1, 2, 1);
imshow(img);
title('Исходное изображение');

subplot(1, 2, 2);
imshow(rot_origin);
title(['Поворот на ', num2str(theta), '° вокруг (0,0)']);


% Способ 1
rot_center1 = imrotate(img, theta, 'bilinear', 'crop');

% Способ 2
cx = size(img,2)/2;
cy = size(img,1)/2;

T_sh_to_center = [1 0 -cx; 0 1 -cy; 0 0 1];
T_shift_back = [1 0 cx; 0 1 cy; 0 0 1];
R_matrix = [cos(theta_rad)  sin(theta_rad) 0; 
          -sin(theta_rad)  cos(theta_rad) 0; 
           0               0              1];

T_total = T_shift_back * R_matrix * T_sh_to_center;
tform_center = affine2d(T_total');

rot_center2 = imwarp(img, tform_center, 'OutputView', imref2d([size(img,1), size(img,2)]), 'FillValues', 0);

figure('Name', 'Поворот вокруг центра');
subplot(1, 3, 1);
imshow(img);
title('Исходное изображение');

subplot(1, 3, 2);
imshow(rot_center1);
title(['imrotate, угол=', num2str(theta), '°']);

subplot(1, 3, 3);
imshow(rot_center2);
title(['Аффинное, угол=', num2str(theta), '°']);