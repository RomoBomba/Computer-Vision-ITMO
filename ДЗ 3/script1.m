% #1 Загрузка исходного изображения
I_orig = imread('photo1.png');
figure, imshow(I_orig), title('Исходное изображение');

% #2 Предобработка для повышения четкости краев и подавления шума
I_med = medfilt2(rgb2gray(I_orig), [3 3]);
I_sharp = imsharpen(I_med, 'Radius', 1.5, 'Amount', 1.2);
figure, imshow(I_sharp), title('После предобработки');

% #3 Бинаризация изображения (адаптивная с чувствительностью 0.5)
BW = imbinarize(I_sharp, 'adaptive', 'Sensitivity', 0.5);
figure, imshow(BW), title('Бинарное изображение');

% #4 Морфологическая обработка и выделение связных областей
BW_clean = bwareaopen(BW, 50);
BW_clean = imclearborder(BW_clean);
BW_clean = imfill(BW_clean, 'holes');
se = strel('disk', 2);
BW_clean = imclose(BW_clean, se);
figure;
subplot(1,2,1), imshow(BW), title('После бинаризации');
subplot(1,2,2), imshow(BW_clean), title('После морфологической обработки');

cc = bwconncomp(BW_clean);
stats = regionprops(cc, 'Area', 'Centroid', 'BoundingBox', 'Orientation', ...
                    'PixelIdxList', 'Image');
fprintf('Найдено связных областей: %d\n', cc.NumObjects);

% #5 Определение положения начального объекта (желтый цыпленок)
I_hsv = rgb2hsv(I_orig);
yellow_mask = (I_hsv(:,:,1) > 0.1 & I_hsv(:,:,1) < 0.2) & ...
              I_hsv(:,:,2) > 0.5 & I_hsv(:,:,3) > 0.5;
yellow_mask = bwareaopen(yellow_mask, 100);
yellow_stats = regionprops(yellow_mask, 'Centroid', 'Area');
if ~isempty(yellow_stats)
    [~, idx_max] = max([yellow_stats.Area]);
    start_point = yellow_stats(idx_max).Centroid;
    fprintf('Стартовый объект (цыпленок): (%.1f, %.1f)\n', start_point);
else
    error('Старт не найден');
end

% #5 также определение цели (красная метка) – нужно для дальнейшего
red_mask = (I_hsv(:,:,1) < 0.05 | I_hsv(:,:,1) > 0.95) & ...
           I_hsv(:,:,2) > 0.3 & I_hsv(:,:,3) > 0.3;
red_mask = bwareaopen(red_mask, 100);
red_stats = regionprops(red_mask, 'Centroid', 'BoundingBox', 'Area');
if ~isempty(red_stats)
    [~, idx_max] = max([red_stats.Area]);
    goal_point = red_stats(idx_max).Centroid;
    goal_bbox = red_stats(idx_max).BoundingBox;
    fprintf('Цель (красная метка): (%.1f, %.1f)\n', goal_point);
else
    error('Цель не найдена');
end

% #6 Определение ближайшей к старту связной области (первая стрелка)
all_centroids = reshape([stats.Centroid], 2, [])';
dist_to_start = vecnorm(all_centroids - start_point, 2, 2);
[~, start_idx] = min(dist_to_start);
dist_to_start(start_idx) = inf;
[~, first_arrow_idx] = min(dist_to_start);
first_arrow_centroid = all_centroids(first_arrow_idx, :);
fprintf('Первая стрелка: (%.1f, %.1f)\n', first_arrow_centroid);

% #7 Первая точка пути – центр масс первой стрелки
path_points = [start_point; first_arrow_centroid];

arrows = struct('idx', {}, 'centroid', {}, 'orientation', {});
goal_idx = [];
for i = 1:length(stats)
    idx_pix = stats(i).PixelIdxList;
    mean_h = mean(I_hsv(idx_pix));
    mean_s = mean(I_hsv(idx_pix + numel(I_orig(:,:,1))));
    mean_v = mean(I_hsv(idx_pix + 2*numel(I_orig(:,:,1))));
    if (mean_h > 0.1 && mean_h < 0.2) && mean_s > 0.5 && mean_v > 0.5
    elseif (mean_h < 0.05 || mean_h > 0.95) && mean_s > 0.3 && mean_v > 0.3
        goal_idx = i;
    else
        arrows(end+1).idx = i;
        arrows(end).centroid = stats(i).Centroid;
        arrows(end).orientation = stats(i).Orientation;
    end
end

% #8-9 Построение пути по стрелкам до цели
fprintf('\n--- Построение пути ---\n');
current_idx = first_arrow_idx;
current_point = first_arrow_centroid;
visited = [start_idx, current_idx];
goal_reached = false;

while ~goal_reached
    arrow_img = stats(current_idx).Image;
    orient = stats(current_idx).Orientation;
    skeleton = bwmorph(arrow_img, 'skel', Inf);
    [y_end, x_end] = find(bwmorph(skeleton, 'endpoints'));
    if length(x_end) >= 2
        [y, x] = find(arrow_img);
        center = [mean(x), mean(y)];
        if length(x_end) > 2
            pairs = nchoosek(1:length(x_end),2);
            dists = arrayfun(@(k) norm([x_end(pairs(k,1))-x_end(pairs(k,2)), ...
                                         y_end(pairs(k,1))-y_end(pairs(k,2))]), 1:size(pairs,1));
            [~, maxk] = max(dists);
            tip_idx = pairs(maxk,1); tail_idx = pairs(maxk,2);
        else
            tip_idx = 1; tail_idx = 2;
        end
        tip = [x_end(tip_idx), y_end(tip_idx)];
        tail = [x_end(tail_idx), y_end(tail_idx)];
        if norm(tip-center) > norm(tail-center)
            dir_vec = (tip - center) / norm(tip - center);
        else
            dir_vec = (tail - center) / norm(tail - center);
        end
    else
        ang = orient * pi/180;
        dir_vec = [cos(ang), sin(ang)];
    end
    
    best_candidate = [];
    best_dist = inf;
    best_angle = inf;
    for i = 1:length(stats)
        if ismember(i, visited), continue; end
        vec = stats(i).Centroid - current_point;
        d = norm(vec);
        if d == 0, continue; end
        vec = vec / d;
        cos_a = dot(vec, dir_vec);
        cos_a = min(max(cos_a, -1), 1);
        angle = acos(cos_a) * 180/pi;
        if angle < 60 && d < best_dist
            best_dist = d;
            best_angle = angle;
            best_candidate = i;
        end
    end
    
    if ~isempty(best_candidate)
        path_points(end+1, :) = stats(best_candidate).Centroid;
        fprintf('  Переход к стрелке %d (расстояние %.1f, угол %.1f)\n', ...
                best_candidate, best_dist, best_angle);
        current_idx = best_candidate;
        current_point = stats(best_candidate).Centroid;
        visited(end+1) = current_idx;
    else
        vec_to_goal = goal_point - current_point;
        dist_to_goal = norm(vec_to_goal);
        if dist_to_goal < 200
            path_points(end+1, :) = goal_point;
            goal_reached = true;
            fprintf('  Цель достигнута (расстояние %.1f)\n', dist_to_goal);
        end
    end
end

% #10 Обвести цель рамкой – уже есть goal_bbox
% #11 Построить путь неразрывной линией
figure;
imshow(I_orig);
hold on;

h_path = plot(path_points(:,1), path_points(:,2), 'b-', 'LineWidth', 3);
h_points = plot(path_points(:,1), path_points(:,2), 'yo', 'MarkerSize', 8, 'MarkerFaceColor', 'y');
h_start = plot(start_point(1), start_point(2), 'r*', 'MarkerSize', 15, 'LineWidth', 2);
rectangle('Position', goal_bbox, 'EdgeColor', 'g', 'LineWidth', 4);
text(goal_bbox(1), goal_bbox(2)-10, 'ЦЕЛЬ', 'Color', 'g', 'FontSize', 14, 'FontWeight', 'bold');
h_goal = plot(NaN, NaN, 'g-', 'LineWidth', 4);

for k = 1:length(arrows)
    idx = arrows(k).idx;
    if idx <= length(path_points)-1
        cent = arrows(k).centroid;
        orient = arrows(k).orientation * pi/180;
        dir = [cos(orient), sin(orient)];
        quiver(cent(1), cent(2), dir(1)*30, dir(2)*30, 'r', 'LineWidth', 2, 'MaxHeadSize', 0.5);
    end
end
h_dir = quiver(NaN, NaN, NaN, NaN, 'r');

legend([h_path, h_points, h_dir, h_start, h_goal], ...
       {'Путь', 'Точки пути', 'Направление стрелок', 'Старт', 'Цель'});
title('Построенный путь от старта до цели');
hold off;

fprintf('\n--- Результат ---\n');
fprintf('Всего точек в пути: %d\n', size(path_points,1));
if goal_reached
    fprintf('Статус: ЦЕЛЬ ДОСТИГНУТА!\n');
else
    fprintf('Статус: ЦЕЛЬ НЕ ДОСТИГНУТА\n');
end