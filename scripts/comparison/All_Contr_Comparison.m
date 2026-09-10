%% Çizelge 8.3 - PID, LQR ve Kayan Mod Kontrol genel performans karşılaştırması
clc;

% Dış bozucu değerlendirme başlangıcı
dist_eval_start = 25;   % rüzgar bozucusu 25. saniyede başlıyorsa

%% Metrikleri hesapla
M_pid = getControllerMetrics(out_pid, 'pid');
M_lqr = getControllerMetrics(out_lqr, 'lqr');
M_smc = getControllerMetrics(out_nominal, 'smc');

%% Rüzgar bozucusu etkisi sadece Kayan Mod Kontrol için hesaplanır
M_smc_wind = getControllerMetrics(out_wind, 'smc', dist_eval_start);
M_smc_nom_after = getControllerMetrics(out_nominal, 'smc', dist_eval_start);

smc_disturbance_rms_increase = M_smc_wind.rms_pos_error - M_smc_nom_after.rms_pos_error;
smc_disturbance_max_xy_error = max([M_smc_wind.max_x_error, M_smc_wind.max_y_error]);

%% Tablo değerlerini hazırla
Kriter = [
    "Konum takibi - RMS konum hatası (m)"
    "Aşım davranışı - maksimum eksen aşımı (%)"
    "Yerleşme davranışı - en geç yerleşme süresi (s)"
    "Açısal kararlılık - maksimum açı sapması (rad)"
    "Kontrol eforu - RMS U_1 / RMS moment"
    "Yük etkisine tepki - maksimum |U_3| (N·m)"
    "Dış bozucuya tepki"
];

PID = [
    fmt(M_pid.rms_pos_error)
    fmt(M_pid.max_overshoot)
    fmt(M_pid.max_settling_time)
    fmt(M_pid.max_angle)
    fmtPair(M_pid.rms_U1, M_pid.rms_moment, " N / ", " N·m")
    fmt(M_pid.max_U3)
    "Test edilmedi"
];

LQR = [
    fmt(M_lqr.rms_pos_error)
    fmt(M_lqr.max_overshoot)
    fmt(M_lqr.max_settling_time)
    fmt(M_lqr.max_angle)
    fmtPair(M_lqr.rms_U1, M_lqr.rms_moment, " N / ", " N·m")
    fmt(M_lqr.max_U3)
    "Test edilmedi"
];

Kayan_Mod_Kontrol = [
    fmt(M_smc.rms_pos_error)
    fmt(M_smc.max_overshoot)
    fmt(M_smc.max_settling_time)
    fmt(M_smc.max_angle)
    fmtPair(M_smc.rms_U1, M_smc.rms_moment, " N / ", " N·m")
    fmt(M_smc.max_U3)
    "RMS artış: " + fmt(smc_disturbance_rms_increase) + " m, Maks. xy hata: " + fmt(smc_disturbance_max_xy_error) + " m"
];

%% MATLAB tablosu
T = table(Kriter, PID, LQR, Kayan_Mod_Kontrol);

disp(T);

%% Excel'e aktarmak istersen
writetable(T, 'Cizelge_8_3_Genel_Performans_Karsilastirmasi.xlsx');


%% Yardımcı fonksiyonlar

function M = getControllerMetrics(outData, type, eval_start)

    if nargin < 3
        eval_start = 0;
    end

    t = outData.tout(:);
    idx = t >= eval_start;

    %% Sinyalleri al
    switch lower(type)
        case 'pid'
            x = getVec(outData.x_data_pid);
            y = getVec(outData.y_data_pid);
            z = getVec(outData.z_data_pid);

            x_ref_raw = getVec(outData.x_des_out);
            y_ref_raw = getVec(outData.y_des_out);
            z_ref_raw = getVec(outData.z_des_out);

            phi   = getVec(outData.roll);
            theta = getVec(outData.pitch);
            psi   = getVec(outData.yaw);

            U1 = getVec(outData.U1_out);
            U2 = getVec(outData.U2_out);
            U3 = getVec(outData.U3_out);
            U4 = getVec(outData.U4_out);

        case 'lqr'
            x = getVec(outData.x_data_lqr);
            y = getVec(outData.y_data_lqr);
            z = getVec(outData.z_data_lqr);

            x_ref_raw = getVec(outData.x_desired);
            y_ref_raw = getVec(outData.y_desired);
            z_ref_raw = getVec(outData.z_desired);

            phi   = getVec(outData.roll);    % düzeltildi: phi_out -> roll
            theta = getVec(outData.pitch);   % düzeltildi: theta_out -> pitch
            psi   = getVec(outData.yaw);     % düzeltildi: psi_out -> yaw

            U1 = getVec(outData.U1_out);
            U2 = getVec(outData.U2_out);
            U3 = getVec(outData.U3_out);
            U4 = getVec(outData.U4_out);

        case 'smc'
            x = getVec(outData.x_out);
            y = getVec(outData.y_out);
            z = getVec(outData.z_out);

            x_ref_raw = getVec(outData.x_desired_sliding);
            y_ref_raw = getVec(outData.y_desired_sliding);
            z_ref_raw = getVec(outData.z_desired_sliding);

            phi   = getVec(outData.roll);
            theta = getVec(outData.pitch);
            psi   = getVec(outData.yaw);

            U1 = getVec(outData.U1);
            U2 = getVec(outData.U2);
            U3 = getVec(outData.U3);
            U4 = getVec(outData.U4);

        otherwise
            error('Kontrol tipi tanınmadı. type = pid, lqr veya smc olmalı.');
    end

    %% Referansları zamanla aynı uzunluğa getir
    x_ref_sig = makeSameLength(x_ref_raw, t);
    y_ref_sig = makeSameLength(y_ref_raw, t);
    z_ref_sig = makeSameLength(z_ref_raw, t);

    % Genel karşılaştırma için son referans değerleri kullanılır
    x_ref = x_ref_sig(end);
    y_ref = y_ref_sig(end);
    z_ref = z_ref_sig(end);

    %% Değerlendirme aralığı
    x = x(idx); y = y(idx); z = z(idx);
    phi = phi(idx); theta = theta(idx); psi = psi(idx);
    U1 = U1(idx); U2 = U2(idx); U3 = U3(idx); U4 = U4(idx);
    t_eval = t(idx);

    %% Konum hataları
    ex = x_ref - x;
    ey = y_ref - y;
    ez = z_ref - z;

    M.max_x_error = max(abs(ex));
    M.max_y_error = max(abs(ey));
    M.max_z_error = max(abs(ez));

    M.rms_pos_error = sqrt(mean(ex.^2 + ey.^2 + ez.^2));

    %% Aşım hesabı
    OS_x = overshootPercent(x, x_ref);
    OS_y = overshootPercent(y, y_ref);
    OS_z = overshootPercent(z, z_ref);

    M.overshoot_x = OS_x;
    M.overshoot_y = OS_y;
    M.overshoot_z = OS_z;
    M.max_overshoot = max([OS_x, OS_y, OS_z]);

    %% Yerleşme süresi hesabı
    Ts_x = settlingTime(t_eval, x, x_ref);
    Ts_y = settlingTime(t_eval, y, y_ref);
    Ts_z = settlingTime(t_eval, z, z_ref);

    M.settling_x = Ts_x;
    M.settling_y = Ts_y;
    M.settling_z = Ts_z;
    M.max_settling_time = max([Ts_x, Ts_y, Ts_z], [], 'omitnan');

    %% Açısal kararlılık
    M.max_angle = max([max(abs(phi)), max(abs(theta)), max(abs(psi))]);

    %% Kontrol eforu
    M.rms_U1 = sqrt(mean(U1.^2));

    M.rms_moment = sqrt(mean(U2.^2 + U3.^2 + U4.^2));
    M.max_moment = max([max(abs(U2)), max(abs(U3)), max(abs(U4))]);

    %% Yük etkisine tepki için U3 kanalı
    M.max_U3 = max(abs(U3));
end


function OS = overshootPercent(signal, ref)
    if abs(ref) > 1e-9
        OS = max(0, (max(signal) - ref) / abs(ref) * 100);
    else
        OS = max(abs(signal));
    end
end


function Ts = settlingTime(t, signal, ref)
    error = abs(ref - signal);

    tol = 0.02 * abs(ref);   % %2 yerleşme bandı

    if tol < 1e-6
        tol = 1e-3;
    end

    Ts = NaN;

    for k = 1:length(t)
        if all(error(k:end) <= tol)
            Ts = t(k);
            break;
        end
    end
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


function s = fmt(x)
    if isnan(x)
        s = "—";
    elseif abs(x) >= 100
        s = string(sprintf('%.2f', x));
    elseif abs(x) >= 10
        s = string(sprintf('%.3f', x));
    elseif abs(x) >= 1
        s = string(sprintf('%.4f', x));
    elseif abs(x) >= 1e-3
        s = string(sprintf('%.5f', x));
    else
        s = string(sprintf('%.3e', x));
    end
end


function s = fmtPair(a, b, middleText, endText)
    s = fmt(a) + middleText + fmt(b) + endText;
end