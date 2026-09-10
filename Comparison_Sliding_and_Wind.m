%% Şekil 8.15 - Rüzgar bozucusu altında Kayan Mod Kontrol konum takibi
clc;

% Daha önce kaydettiysen dosyaları yükle
% load('SMC_nominal.mat');
% load('SMC_wind.mat');

%% Rüzgar bozucusu zaman aralığı
t_wind_start = 25;
t_wind_end   = 40;

%% Zaman vektörleri
t_nom  = out_nominal.tout;
t_wind = out_wind.tout;

%% Nominal SMC konum çıkışları
x_nom = getVec(out_nominal.x_out);
y_nom = getVec(out_nominal.y_out);
z_nom = getVec(out_nominal.z_out);

%% Rüzgar bozuculu SMC konum çıkışları
x_wind = getVec(out_wind.x_out);
y_wind = getVec(out_wind.y_out);
z_wind = getVec(out_wind.z_out);

%% Referans sinyalleri
x_ref = getVec(out_nominal.x_desired_sliding);
y_ref = getVec(out_nominal.y_desired_sliding);
z_ref = getVec(out_nominal.z_desired_sliding);

x_ref = makeSameLength(x_ref, t_nom);
y_ref = makeSameLength(y_ref, t_nom);
z_ref = makeSameLength(z_ref, t_nom);

%% Grafik
figure('Color','w','Name','Şekil 8.15 Rüzgar bozucusu altında Kayan Mod Kontrol konum takibi');

%% x ekseni
subplot(3,1,1)
h1 = plot(t_nom, x_nom, 'LineWidth', 1.5); hold on;
h2 = plot(t_wind, x_wind, 'LineWidth', 1.5);
h3 = plot(t_nom, x_ref, '--', 'LineWidth', 1.3);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('x Ekseni Konum Takibi');
legend([h1 h2 h3], 'Nominal SMC', 'Rüzgar Bozuculu SMC', 'x_{ref}', 'Location', 'best');

xline(t_wind_start, ':', 'Rüzgar Başlangıcı', ...
    'LabelVerticalAlignment','bottom', ...
    'HandleVisibility','off');

xline(t_wind_end, ':', 'Rüzgar Bitişi', ...
    'LabelVerticalAlignment','bottom', ...
    'HandleVisibility','off');

centerAroundReference([x_nom; x_wind], x_ref);

%% y ekseni
subplot(3,1,2)
h1 = plot(t_nom, y_nom, 'LineWidth', 1.5); hold on;
h2 = plot(t_wind, y_wind, 'LineWidth', 1.5);
h3 = plot(t_nom, y_ref, '--', 'LineWidth', 1.3);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('y Ekseni Konum Takibi');
legend([h1 h2 h3], 'Nominal SMC', 'Rüzgar Bozuculu SMC', 'y_{ref}', 'Location', 'best');

xline(t_wind_start, ':', 'Rüzgar Başlangıcı', ...
    'LabelVerticalAlignment','bottom', ...
    'HandleVisibility','off');

xline(t_wind_end, ':', 'Rüzgar Bitişi', ...
    'LabelVerticalAlignment','bottom', ...
    'HandleVisibility','off');

centerAroundReference([y_nom; y_wind], y_ref);

%% z ekseni
subplot(3,1,3)
h1 = plot(t_nom, z_nom, 'LineWidth', 1.5); hold on;
h2 = plot(t_wind, z_wind, 'LineWidth', 1.5);
h3 = plot(t_nom, z_ref, '--', 'LineWidth', 1.3);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('z Ekseni Konum Takibi');
legend([h1 h2 h3], 'Nominal SMC', 'Rüzgar Bozuculu SMC', 'z_{ref}', 'Location', 'best');

xline(t_wind_start, ':', 'Rüzgar Başlangıcı', ...
    'LabelVerticalAlignment','bottom', ...
    'HandleVisibility','off');

xline(t_wind_end, ':', 'Rüzgar Bitişi', ...
    'LabelVerticalAlignment','bottom', ...
    'HandleVisibility','off');

centerAroundReference([z_nom; z_wind], z_ref);

sgtitle('Rüzgar Bozucusu Altında Kayan Mod Kontrol Konum Takibi');

% Yüksek çözünürlüklü kaydet
exportgraphics(gcf, 'Sekil_8_15_Ruzgar_Bozucusu_SMC_Konum_Takibi.png', 'Resolution', 300);


%% Yardımcı fonksiyonlar

function v = getVec(sig)
    if isa(sig, 'timeseries')
        v = sig.Data;
    elseif isa(sig, 'Simulink.SimulationData.Signal')
        v = sig.Values.Data;
    elseif isstruct(sig)
        if isfield(sig, 'signals') && isfield(sig.signals, 'values')
            v = sig.signals.values;
        elseif isfield(sig, 'Data')
            v = sig.Data;
        else
            error('Struct sinyal formatı tanınmadı.');
        end
    else
        v = sig;
    end

    v = squeeze(v);
    v = v(:);
end

function vout = makeSameLength(vin, t)
    if numel(vin) == 1
        vout = vin * ones(size(t));
    elseif numel(vin) == numel(t)
        vout = vin(:);
    else
        vout = vin(end) * ones(size(t));
    end
end

function centerAroundReference(signal, ref)
    ref_val = ref(end);

    max_dev = max(abs(signal - ref_val));

    if max_dev < 1e-6
        max_dev = max(abs(ref_val)*0.05, 0.1);
    end

    margin = 1.25;
    ylim([ref_val - margin*max_dev, ref_val + margin*max_dev]);
end