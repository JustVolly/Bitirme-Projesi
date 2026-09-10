clc;
out = sim("Projemiz_2024a_lqr_pid_combined.slx");

%% --- Veriler (Drone) ---
x = out.x_data(:);  y = out.y_data(:);  z = out.z_data(:);
roll  = out.roll(:);  pitch = out.pitch(:);  yaw = out.yaw(:);
t = out.tout(:);

% Açı birimi kontrolü
if max(abs([roll; pitch; yaw])) > 2*pi
    roll  = deg2rad(roll);
    pitch = deg2rad(pitch);
    yaw   = deg2rad(yaw);
end

N = min([numel(x), numel(y), numel(z), numel(roll), numel(pitch), numel(yaw), numel(t)]);
x=x(1:N); y=y(1:N); z=z(1:N);
roll=roll(1:N); pitch=pitch(1:N); yaw=yaw(1:N);
t=t(1:N);

%% --- Efektör verileri (Simulink: out.efectorx, out.efectorz) ---
sx = -1;   % terslik olursa +1/-1 değiştir
sz = -1;

efx_raw = out.efectorx;
efz_raw = out.efectorz;

if isa(efx_raw,'timeseries')
    efx = interp1(efx_raw.Time(:), efx_raw.Data(:), t, 'linear', 0);
else
    efx = efx_raw(:);
end

if isa(efz_raw,'timeseries')
    efz = interp1(efz_raw.Time(:), efz_raw.Data(:), t, 'linear', 0);
else
    efz = efz_raw(:);
end

if numel(efx) < N, efx(end+1:N,1) = 0; else, efx = efx(1:N); end
if numel(efz) < N, efz(end+1:N,1) = 0; else, efz = efz(1:N); end

efx = fillmissing(efx,'constant',0);
efz = fillmissing(efz,'constant',0);

efx = sx * efx;
efz = sz * efz;

%% --- SENİN MODEL (istersen sadece path için): efektör world = drone - out ---
xee = x;
yee = y;
zee = z;

%% --- Zaman adımı ---
dt = mean(diff(t));
dt = max(dt, 1e-4);

%% ================= PERFORMANCE AYARLARI =================
skip = 5;                 % 1 = çok akıcı ama kasar, 5-10 = rahat
speed = 1.0;              % 1.0 = gerçek zaman, 0.5 = 2x yavaş, 2.0 = 2x hızlı
trailMax = 300;           % trail noktası limiti

%% --- Figure/Axes ---
figure('Name','Drone Trajectory','NumberTitle','off');
set(gcf,'Renderer','opengl');  % genelde hızlandırır
hAx = axes; hold(hAx,'on'); grid(hAx,'on');
xlabel(hAx,"Position x"); ylabel(hAx,"Position y"); zlabel(hAx,"Position z");
title(hAx,"Drone Trajectory");
view(hAx, 45, 25);

% Drone traj
plot3(hAx, x, y, z, 'b-', 'LineWidth', 1.0);

% (İstersen) senin modeline göre efektör path
plot3(hAx, xee, yee, zee, 'k--', 'LineWidth', 1.0);

% Zemin çizgisi (z=0)
rx = max(x) - min(x);
ry = max(y) - min(y);
groundSize = 2.0 + max([rx ry])/2;

gx = [-groundSize groundSize groundSize -groundSize -groundSize];
gy = [-groundSize -groundSize groundSize groundSize -groundSize];
gz = zeros(size(gx));
plot3(hAx, gx, gy, gz, 'k-');

% Limitler: düşüş görünür olsun diye z alt sınır 0'ı kapsasın
pad = 0.8;
xmin = min([x; xee]); xmax = max([x; xee]);
ymin = min([y; yee]); ymax = max([y; yee]);
zmin = min([z; zee; 0]); zmax = max([z; zee]);

xlim(hAx,[xmin-pad xmax+pad]);
ylim(hAx,[ymin-pad ymax+pad]);
zlim(hAx,[min(zmin-1, -0.5) zmax+pad]);  % 0'ın altını biraz aç

%% =========================================================
%                     DRONE MODEL
% =========================================================
T_drone = hgtransform('Parent', hAx);

armL  = 0.3;
bodyR = 0.12;
bodyH = 0.06;

[CX,CY,CZ] = cylinder(bodyR, 24);
CZ = (CZ-0.5)*bodyH;
surf(hAx, CX, CY, CZ, 'Parent', T_drone, 'EdgeColor','none');

line(hAx, [-armL armL], [0 0], [0 0], 'Parent', T_drone, 'LineWidth', 2);
line(hAx, [0 0], [-armL armL], [0 0], 'Parent', T_drone, 'LineWidth', 2);

rot = [ armL 0 0;
       -armL 0 0;
        0 armL 0;
        0 -armL 0 ];

propR  = 0.12;
hubR   = 0.025;
hubH   = 0.03;
propZ  = 0.03;

thetaCirc = linspace(0, 2*pi, 60);
circX = propR*cos(thetaCirc);
circY = propR*sin(thetaCirc);

for i = 1:4
    T_prop = hgtransform('Parent', T_drone);
    T_prop.Matrix = makehgtform('translate', [rot(i,1) rot(i,2) propZ]);

    patch(hAx, circX, circY, zeros(size(circX)), 'Parent', T_prop, 'EdgeColor','none');

    [HX,HY,HZ] = cylinder(hubR, 20);
    HZ = HZ*hubH;
    surf(hAx, HX, HY, HZ, 'Parent', T_prop, 'EdgeColor','none');
end

hPt = plot3(hAx, x(1), y(1), z(1), 'r.', 'MarkerSize', 20);

%% =========================================================
%                  ARM + GRIPPER (AŞAĞI BAKAN)
% =========================================================
mountOffset = [0; 0; -0.12];
T_mount = hgtransform('Parent', T_drone);
T_mount.Matrix = makehgtform('translate', mountOffset');

hArm = line(hAx, [0 0], [0 0], [0 0], 'Parent', T_mount, 'LineWidth', 4);

T_grip = hgtransform('Parent', T_mount);

fingerLen  = 0.10;
fingerOpen = 0.06;

% Parmaklar aşağı (-Z) bakıyor
hFinger1 = line(hAx, [0 0], [ +fingerOpen/2 +fingerOpen/2], [0 -fingerLen], 'Parent', T_grip, 'LineWidth', 3);
hFinger2 = line(hAx, [0 0], [ -fingerOpen/2 -fingerOpen/2], [0 -fingerLen], 'Parent', T_grip, 'LineWidth', 3);

% Aç-kapa
gripOpen   = 0.04 + 0.02*sin(1.2*t);   % 0.02..0.06
openThresh = 0.045;

%% =========================================================
%                      BALL (KIRMIZI TOP)
% =========================================================
g_ball = 9.81;
ballR  = 0.04;

[bx,by,bz] = sphere(10); % <<< hafif
T_ball = hgtransform('Parent', hAx);
hBall = surf(hAx, ballR*bx, ballR*by, ballR*bz, 'Parent', T_ball, ...
    'EdgeColor','none', 'FaceColor',[1 0 0]);

% Trail (sınırlı)
hBallTrail = plot3(hAx, NaN, NaN, NaN, 'r-', 'LineWidth', 1.2);
trailX = []; trailY = []; trailZ = [];

ballDropped = false;
ballLanded  = false;
ballPos = [0;0;0];
ballVel = [0;0;0];

% Bırakma koşulu: kol "0.3m aşağı" seviyesine gelince hazırla, sonra açılınca bırak
dropZmag = 0.30;
tolZ     = 0.0001;
armReady = false;

% T_mount sabit transform (hesapta kullanacağız)
Tmount = makehgtform('translate', mountOffset');

% bir önceki "elde" top pozisyonu (ilk hız için)
pHoldPrev = [];

%% =========================================================
%                     ANIMATION LOOP
% =========================================================
t0 = tic;
lastDrawSimTime = t(1);

for k = 1:N
    if ~isvalid(hAx); break; end

    % Drone pose MAT (görseli seyrek güncelleyeceğiz)
    R = makehgtform('zrotate', yaw(k)) * ...
        makehgtform('yrotate', pitch(k)) * ...
        makehgtform('xrotate', roll(k));
    P = makehgtform('translate', [x(k), y(k), z(k)]);
    PR = P * R;

    % Kol ucu (mount frame)
    tip_m = [efx(k); 0; efz(k)];
    Ttip  = makehgtform('translate', tip_m');

    % Gripper tip world (gripper frame'de z=-fingerLen)
    M = PR * Tmount * Ttip;                         % world <- grip origin
    pHold = M * [0;0;-(fingerLen+ballR);1];         % top gripper'da iken
    pHold = pHold(1:3);

    % gripper açıklığı
    go = gripOpen(k);

    % armReady latch
    if ~armReady
        if abs(tip_m(3)) >= (dropZmag - tolZ)
            armReady = true;
        end
    end

    % bırakma
    if ~ballDropped && armReady && (go >= openThresh)
        ballDropped = true;

        if ~isempty(pHoldPrev)
            ballVel = (pHold - pHoldPrev)/dt;
        else
            ballVel = [0;0;0];
        end

        ballPos = pHold;
    end

    % top güncelle
    if ~ballDropped
        ballPos = pHold;
    else
        if ~ballLanded
            ballVel = ballVel + [0;0;-g_ball]*dt;
            ballPos = ballPos + ballVel*dt;

            % z=0 zeminde durdur (top merkezi z=ballR'de durmalı)
            if ballPos(3) <= ballR
                ballPos(3) = ballR;
                ballVel(:) = 0;
                ballLanded = true;
            end

            % trail biriktir (limitli)
            trailX(end+1) = ballPos(1);
            trailY(end+1) = ballPos(2);
            trailZ(end+1) = ballPos(3);

            if numel(trailX) > trailMax
                trailX = trailX(end-trailMax+1:end);
                trailY = trailY(end-trailMax+1:end);
                trailZ = trailZ(end-trailMax+1:end);
            end
        end
    end

    pHoldPrev = pHold;

    % ========= GÖRSELİ SEYREK GÜNCELLE =========
    if mod(k,skip)==0 || k==N
        % Drone görünüşü
        T_drone.Matrix = PR;

        % Kol çizimi + gripper konumu
        set(hArm,'XData',[0 tip_m(1)],'YData',[0 0],'ZData',[0 tip_m(3)]);
        T_grip.Matrix = Ttip;

        set(hFinger1, 'YData', [ +go/2 +go/2 ], 'ZData', [0 -fingerLen]);
        set(hFinger2, 'YData', [ -go/2 -go/2 ], 'ZData', [0 -fingerLen]);

        % Drone nokta
        set(hPt,'XData',x(k),'YData',y(k),'ZData',z(k));

        % Top
        T_ball.Matrix = makehgtform('translate', ballPos');

        % Trail
        set(hBallTrail,'XData',trailX,'YData',trailY,'ZData',trailZ);

        drawnow limitrate nocallbacks

        % ---- gerçek zaman senkronu ----
simElapsed = (t(k) - t(1)) / speed;      % hedef geçen süre (sim zamanı)
realElapsed = toc(t0);                   % gerçek geçen süre
toWait = simElapsed - realElapsed;
if toWait > 0
    pause(toWait);
end

    end
end
