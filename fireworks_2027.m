clear; clc; close all;

[fileName, filePath] = uiputfile('*.mp4', 'MP4 동영상 저장 위치 선택', 'fireworks_2027_1080p.mp4');
if isequal(fileName, 0), return; end
outFile = fullfile(filePath, fileName);

fig = figure('Name', '2027 Fireworks', 'NumberTitle', 'off', ...
    'Color', 'k', 'InvertHardcopy', 'off', ...
    'Units', 'normalized', 'Position', [0.2 0.2 0.5 0.5], ...
    'PaperUnits', 'inches', 'PaperPosition', [0 0 19.2 10.8], ...
    'PaperPositionMode', 'manual');

ax = axes('Parent', fig, 'Color', 'k', 'Position', [0 0 1 1], ...
    'XColor', 'none', 'YColor', 'none', 'ZColor', 'none');
hold on; axis equal;
xlim([-3.1 3.1]); ylim([-1.5 1.5]); zlim([0 3.0]);
view(0, 10);

digs = '2027';
centers = [-1.65, -0.55, 0.55, 1.65];
apex = [centers; [-0.25, 0.25, -0.25, 0.25]; [2.05, 2.1, 2.05, 2.1]]';

launchT = [0.0, 0.35, 0.7, 1.05];
flightDur = 1.1;
explodeT = (launchT(4) + flightDur) + [0.15, 0.55, 0.95, 1.35];

nPart = 240;
colors = [1.0 0.85 0.2; 0.3 0.85 1.0; 1.0 0.4 0.7; 0.4 1.0 0.5];

P = struct();
ln = gobjects(1, 4); rk = gobjects(1, 4);
gl = gobjects(1, 4); sc = gobjects(1, 4);

for i = 1:4
    pts2d = getDigitStroke(digs(i), 0.38);
    idx = randi(size(pts2d, 1), nPart, 1);
    
    P(i).target = [apex(i,1) + pts2d(idx,1), ...
                   apex(i,2) + 0.08*randn(nPart,1), ...
                   apex(i,3) + pts2d(idx,2)];
    P(i).pos = repmat(apex(i,:), nPart, 1);
    P(i).vel = zeros(nPart, 3);
    P(i).exploded = false;
    P(i).hist = zeros(0, 3);
    
    ln(i) = plot3(nan, nan, nan, 'Color', [1 0.9 0.2], 'LineWidth', 2.5);
    rk(i) = scatter3(nan, nan, nan, 55, [1 1 0.6], 'filled');
    gl(i) = scatter3(nan, nan, nan, 130, colors(i,:), 'filled', ...
        'MarkerFaceAlpha', 0, 'MarkerEdgeColor', 'none');
    sc(i) = scatter3(nan, nan, nan, 32, min(1, colors(i,:) + 0.35), 'filled', ...
        'MarkerFaceAlpha', 0, 'MarkerEdgeColor', 'none');
end

msg = 'HAPPY NEW YEAR !!';
nonSpaceIdx = find(msg ~= ' ');
nMini = numel(nonSpaceIdx);
xPosAll = linspace(-2.45, 2.45, length(msg));

miniBaseT = explodeT(4) + 0.85;
miniFlight = 0.28;
nMiniPart = 65;

M = struct();
mLn = gobjects(1, nMini); mRk = gobjects(1, nMini);
mGl = gobjects(1, nMini); mSc = gobjects(1, nMini);

for k = 1:nMini
    cIdx = nonSpaceIdx(k);
    ch = msg(cIdx);
    cx = xPosAll(cIdx);
    
    M(k).start = [cx + 0.08*randn, 0.05*randn, 0];
    M(k).apex  = [cx, 0.12*sin(k*0.9), 0.72];
    M(k).launchT = miniBaseT + (k - 1) * 0.065;
    M(k).explodeT = M(k).launchT + miniFlight;
    
    cPts = getCharStroke(ch, 0.13);
    idx = randi(size(cPts, 1), nMiniPart, 1);
    M(k).target = [M(k).apex(1) + cPts(idx,1), ...
                   M(k).apex(2) + 0.025*randn(nMiniPart,1), ...
                   M(k).apex(3) + cPts(idx,2)];
    M(k).pos = repmat(M(k).apex, nMiniPart, 1);
    M(k).vel = zeros(nMiniPart, 3);
    M(k).exploded = false;
    M(k).hist = zeros(0, 3);
    
    mLn(k) = plot3(nan, nan, nan, 'Color', [1 1 1], 'LineWidth', 1.6);
    mRk(k) = scatter3(nan, nan, nan, 28, [1 1 1], 'filled');
    mGl(k) = scatter3(nan, nan, nan, 65, [0.85 0.92 1], 'filled', ...
        'MarkerFaceAlpha', 0, 'MarkerEdgeColor', 'none');
    mSc(k) = scatter3(nan, nan, nan, 18, [1 1 1], 'filled', ...
        'MarkerFaceAlpha', 0, 'MarkerEdgeColor', 'none');
end

fps = 30;
dt = 1 / fps;
nFrames = fps * 11;

v = VideoWriter(outFile, 'MPEG-4');
v.FrameRate = fps;
v.Quality = 100;
open(v);
cleanupObj = onCleanup(@() close(v));

for f = 1:nFrames
    if ~isvalid(fig), break; end
    
    t = (f - 1) * dt;
    view(ax, 12 * sin(t * 0.4), 10 + 2.5 * cos(t * 0.35));
    
    for i = 1:4
        if t >= launchT(i) && t < explodeT(i)
            u = min(1, (t - launchT(i)) / flightDur);
            ease = 1 - (1 - u)^2;
            pos = ease * apex(i,:);
            pos(3) = ease * apex(i,3) + 0.18 * sin(pi * u);
            
            P(i).hist = [P(i).hist; pos];
            if size(P(i).hist, 1) > 14, P(i).hist(1,:) = []; end
            set(ln(i), 'XData', P(i).hist(:,1), 'YData', P(i).hist(:,2), 'ZData', P(i).hist(:,3));
            set(rk(i), 'XData', pos(1), 'YData', pos(2), 'ZData', pos(3));
        end
        
        if t >= explodeT(i)
            if ~P(i).exploded
                P(i).exploded = true;
                set(ln(i), 'XData', nan, 'YData', nan, 'ZData', nan);
                set(rk(i), 'XData', nan, 'YData', nan, 'ZData', nan);
                
                rndDir = randn(nPart, 3);
                rndDir = rndDir ./ (vecnorm(rndDir, 2, 2) + 1e-6);
                toTgt = P(i).target - apex(i,:);
                P(i).vel = toTgt * 2.4 + rndDir .* (1.2 + 1.5*rand(nPart,1));
            end
            
            age = t - explodeT(i);
            force = (P(i).target - P(i).pos) * 7.5;
            P(i).vel = (P(i).vel + force * dt) * 0.86;
            P(i).pos = P(i).pos + P(i).vel * dt + 0.004 * randn(nPart, 3);
            
            twinkle = 0.85 + 0.15 * sin(t * 18 + i);
            alpha = min(1, age * 5) * twinkle;
            
            set(sc(i), 'XData', P(i).pos(:,1), 'YData', P(i).pos(:,2), 'ZData', P(i).pos(:,3), ...
                'MarkerFaceAlpha', alpha);
            set(gl(i), 'XData', P(i).pos(:,1), 'YData', P(i).pos(:,2), 'ZData', P(i).pos(:,3), ...
                'MarkerFaceAlpha', alpha * 0.25);
        end
    end
    
    for k = 1:nMini
        if t >= M(k).launchT && t < M(k).explodeT
            u = min(1, (t - M(k).launchT) / miniFlight);
            ease = 1 - (1 - u)^2;
            pos = (1 - ease) * M(k).start + ease * M(k).apex;
            
            M(k).hist = [M(k).hist; pos];
            if size(M(k).hist, 1) > 6, M(k).hist(1,:) = []; end
            set(mLn(k), 'XData', M(k).hist(:,1), 'YData', M(k).hist(:,2), 'ZData', M(k).hist(:,3));
            set(mRk(k), 'XData', pos(1), 'YData', pos(2), 'ZData', pos(3));
        end
        
        if t >= M(k).explodeT
            if ~M(k).exploded
                M(k).exploded = true;
                set(mLn(k), 'XData', nan, 'YData', nan, 'ZData', nan);
                set(mRk(k), 'XData', nan, 'YData', nan, 'ZData', nan);
                
                rndDir = randn(nMiniPart, 3);
                rndDir = rndDir ./ (vecnorm(rndDir, 2, 2) + 1e-6);
                toTgt = M(k).target - M(k).apex;
                M(k).vel = toTgt * 3.0 + rndDir .* (0.5 + 0.7*rand(nMiniPart,1));
            end
            
            age = t - M(k).explodeT;
            force = (M(k).target - M(k).pos) * 10.5;
            M(k).vel = (M(k).vel + force * dt) * 0.82;
            M(k).pos = M(k).pos + M(k).vel * dt + 0.0018 * randn(nMiniPart, 3);
            
            twinkle = 0.85 + 0.15 * sin(t * 24 + k);
            alpha = min(1, age * 8) * twinkle;
            
            set(mSc(k), 'XData', M(k).pos(:,1), 'YData', M(k).pos(:,2), 'ZData', M(k).pos(:,3), ...
                'MarkerFaceAlpha', alpha);
            set(mGl(k), 'XData', M(k).pos(:,1), 'YData', M(k).pos(:,2), 'ZData', M(k).pos(:,3), ...
                'MarkerFaceAlpha', alpha * 0.28);
        end
    end
    
    drawnow;
    if ~isvalid(fig), break; end
    
    img = print(fig, '-RGBImage', '-r100');
    if size(img, 1) ~= 1080 || size(img, 2) ~= 1920
        img = imresize(img, [1080 1920]);
    end
    writeVideo(v, img);
end

fprintf('저장 완료: %s\n', outFile);
if isvalid(fig) && ispc
    winopen(filePath);
end

function pts = getDigitStroke(d, s)
    switch d
        case '2'
            th = linspace(pi*0.85, -pi*0.25, 45)';
            arc = [0.75*cos(th), 0.55 + 0.65*sin(th)];
            diag = [linspace(arc(end,1), -0.8, 40)', linspace(arc(end,2), -1.1, 40)'];
            base = [linspace(-0.8, 0.85, 35)', -1.1*ones(35,1)];
            pts = [arc; diag; base] * s;
        case '0'
            th = linspace(0, 2*pi, 110)';
            pts = [0.78*cos(th), 1.15*sin(th)] * s;
        case '7'
            top = [linspace(-0.8, 0.8, 40)', 1.15*ones(40,1)];
            stem = [linspace(0.8, -0.25, 65)', linspace(1.15, -1.15, 65)'];
            pts = [top; stem] * s;
    end
end

function pts = getCharStroke(ch, s)
    mkSeg = @(p1, p2, n) [linspace(p1(1), p2(1), n)', linspace(p1(2), p2(2), n)'];
    switch ch
        case 'H'
            pts = [mkSeg([-0.7 -1], [-0.7 1], 20); mkSeg([0.7 -1], [0.7 1], 20); mkSeg([-0.7 0], [0.7 0], 15)];
        case 'A'
            pts = [mkSeg([-0.75 -1], [0 1], 22); mkSeg([0 1], [0.75 -1], 22); mkSeg([-0.42 -0.15], [0.42 -0.15], 14)];
        case 'P'
            th = linspace(pi/2, -pi/2, 22)';
            loop = [-0.1 + 0.75*cos(th), 0.48 + 0.52*sin(th)];
            pts = [mkSeg([-0.65 -1], [-0.65 1], 22); mkSeg([-0.65 1], [-0.1 1], 8); loop; mkSeg([-0.1 -0.04], [-0.65 -0.04], 8)];
        case 'Y'
            pts = [mkSeg([-0.75 1], [0 0.05], 15); mkSeg([0.75 1], [0 0.05], 15); mkSeg([0 0.05], [0 -1], 16)];
        case 'N'
            pts = [mkSeg([-0.7 -1], [-0.7 1], 20); mkSeg([-0.7 1], [0.7 -1], 24); mkSeg([0.7 -1], [0.7 1], 20)];
        case 'E'
            pts = [mkSeg([-0.65 -1], [-0.65 1], 20); mkSeg([-0.65 1], [0.65 1], 14); mkSeg([-0.65 0], [0.45 0], 12); mkSeg([-0.65 -1], [0.65 -1], 14)];
        case 'W'
            pts = [mkSeg([-0.85 1], [-0.45 -1], 18); mkSeg([-0.45 -1], [0 0.25], 14); mkSeg([0 0.25], [0.45 -1], 14); mkSeg([0.45 -1], [0.85 1], 18)];
        case 'R'
            th = linspace(pi/2, -pi/2, 20)';
            loop = [-0.1 + 0.75*cos(th), 0.48 + 0.52*sin(th)];
            pts = [mkSeg([-0.65 -1], [-0.65 1], 20); mkSeg([-0.65 1], [-0.1 1], 8); loop; mkSeg([-0.1 -0.04], [-0.65 -0.04], 8); mkSeg([-0.05 -0.04], [0.7 -1], 16)];
        case '!'
            th = linspace(0, 2*pi, 12)';
            dot = [0.12*cos(th), -0.88 + 0.12*sin(th)];
            pts = [mkSeg([0 1], [0 -0.35], 24); dot];
        otherwise
            pts = [0 0];
    end
    pts = pts * s;
end
