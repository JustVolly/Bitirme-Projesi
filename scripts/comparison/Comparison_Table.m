%% Çizelge 8.1 - Nominal ve rüzgar bozuculu Kayan Mod Kontrol karşılaştırması
clc;

% Not:
% out_nominal ve out_wind workspace içinde daha önce tanımlı olmalı.
% out_nominal = rüzgarsız SMC sonucu
% out_wind    = rüzgar bozuculu SMC sonucu

eval_start = 25;   % metrikler 25. saniyeden itibaren hesaplanır

%% Metrikleri hesapla
nominal_metrics = calculateSMCMetrics(out_nominal, eval_start);
wind_metrics    = calculateSMCMetrics(out_wind, eval_start);

%% Tablo oluştur
Durum = ["Nominal Kayan Mod Kontrol";
         "Rüzgar Bozuculu Kayan Mod Kontrol"];

Max_x_Hatasi_m = [nominal_metrics.max_ex;
                  wind_metrics.max_ex];

Max_y_Hatasi_m = [nominal_metrics.max_ey;
                  wind_metrics.max_ey];

Max_z_Hatasi_m = [nominal_metrics.max_ez;
                  wind_metrics.max_ez];

RMS_Konum_Hatasi_m = [nominal_metrics.rms_pos;
                      wind_metrics.rms_pos];

Max_Aci_Sapmasi_rad = [nominal_metrics.max_angle;
                       wind_metrics.max_angle];

Max_U1_N = [nominal_metrics.max_U1;
            wind_metrics.max_U1];

Max_Moment_Nm = [nominal_metrics.max_moment;
                 wind_metrics.max_moment];

T = table(Durum, ...
          Max_x_Hatasi_m, ...
          Max_y_Hatasi_m, ...
          Max_z_Hatasi_m, ...
          RMS_Konum_Hatasi_m, ...
          Max_Aci_Sapmasi_rad, ...
          Max_U1_N, ...
          Max_Moment_Nm);

disp(T);

% Excel'e aktarmak istersen
writetable(T, 'Cizelge_8_1_SMC_Nominal_Ruzgar_Karsilastirma.xlsx');


%% Yardımcı fonksiyonlar
% Bu fonksiyonlar mutlaka dosyanın en altında olmalı.

function metrics = calculateSMCMetrics(outData, eval_start)

    t = outData.tout;
    idx = t >= eval_start;

    % Konum çıkışları
    x = getVec(outData.x_out);
    y = getVec(outData.y_out);
    z = getVec(outData.z_out);

    % Referanslar
    x_ref = getVec(outData.x_desired_sliding);
    y_ref = getVec(outData.y_desired_sliding);
    z_ref = getVec(outData.z_desired_sliding);

    x_ref = makeSameLength(x_ref, t);
    y_ref = makeSameLength(y_ref, t);
    z_ref = makeSameLength(z_ref, t);

    % Açılar
    phi   = getVec(outData.roll);
    theta = getVec(outData.pitch);
    psi   = getVec(outData.yaw);

    % Kontrol girişleri
    U1 = getVec(outData.U1);
    U2 = getVec(outData.U2);
    U3 = getVec(outData.U3);
    U4 = getVec(outData.U4);

    % Konum hataları
    ex = x - x_ref;
    ey = y - y_ref;
    ez = z - z_ref;

    % 25. saniyeden sonraki kısım alınır
    ex = ex(idx);
    ey = ey(idx);
    ez = ez(idx);

    phi   = phi(idx);
    theta = theta(idx);
    psi   = psi(idx);

    U1 = U1(idx);
    U2 = U2(idx);
    U3 = U3(idx);
    U4 = U4(idx);

    % Metrikler
    metrics.max_ex = max(abs(ex));
    metrics.max_ey = max(abs(ey));
    metrics.max_ez = max(abs(ez));

    metrics.rms_pos = sqrt(mean(ex.^2 + ey.^2 + ez.^2));

    metrics.max_angle = max([max(abs(phi)), ...
                             max(abs(theta)), ...
                             max(abs(psi))]);

    metrics.max_U1 = max(abs(U1));

    metrics.max_moment = max([max(abs(U2)), ...
                              max(abs(U3)), ...
                              max(abs(U4))]);
end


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