%% Çizelge 8.2 - PID ve LQR performans karşılaştırması
clc;

% Gerekli değişkenler:
% out_pid : PID simülasyon sonucu
% out_lqr : LQR simülasyon sonucu

%% Zaman vektörleri
t_pid = out_pid.tout;
t_lqr = out_lqr.tout;

%% PID konum çıkışları
x_pid = getVec(out_pid.x_data_pid);
y_pid = getVec(out_pid.y_data_pid);
z_pid = getVec(out_pid.z_data_pid);

%% LQR konum çıkışları
x_lqr = getVec(out_lqr.x_data_lqr);
y_lqr = getVec(out_lqr.y_data_lqr);
z_lqr = getVec(out_lqr.z_data_lqr);

%% Referans değerleri
% PID tarafındaki sabit referanslar alınır
x_ref_pid = getVec(out_pid.x_des_out);
y_ref_pid = getVec(out_pid.y_des_out);
z_ref_pid = getVec(out_pid.z_des_out);

x_ref = x_ref_pid(end);
y_ref = y_ref_pid(end);
z_ref = z_ref_pid(end);

%% Performans metrikleri
Mx_pid = calculatePerformance(t_pid, x_pid, x_ref);
My_pid = calculatePerformance(t_pid, y_pid, y_ref);
Mz_pid = calculatePerformance(t_pid, z_pid, z_ref);

Mx_lqr = calculatePerformance(t_lqr, x_lqr, x_ref);
My_lqr = calculatePerformance(t_lqr, y_lqr, y_ref);
Mz_lqr = calculatePerformance(t_lqr, z_lqr, z_ref);

%% Tablo oluştur
Eksen = ["x"; "y"; "z"];

PID_Asim_Yuzde = [Mx_pid.overshoot;
                  My_pid.overshoot;
                  Mz_pid.overshoot];

LQR_Asim_Yuzde = [Mx_lqr.overshoot;
                  My_lqr.overshoot;
                  Mz_lqr.overshoot];

PID_Yerlesme_Suresi_s = [Mx_pid.settling_time;
                         My_pid.settling_time;
                         Mz_pid.settling_time];

LQR_Yerlesme_Suresi_s = [Mx_lqr.settling_time;
                         My_lqr.settling_time;
                         Mz_lqr.settling_time];

PID_Kalici_Hata_m = [Mx_pid.steady_error;
                     My_pid.steady_error;
                     Mz_pid.steady_error];

LQR_Kalici_Hata_m = [Mx_lqr.steady_error;
                     My_lqr.steady_error;
                     Mz_lqr.steady_error];

PID_RMS_Hata_m = [Mx_pid.rms_error;
                  My_pid.rms_error;
                  Mz_pid.rms_error];

LQR_RMS_Hata_m = [Mx_lqr.rms_error;
                  My_lqr.rms_error;
                  Mz_lqr.rms_error];

Yorum = strings(3,1);

for i = 1:3
    if LQR_Asim_Yuzde(i) < PID_Asim_Yuzde(i)
        Yorum(i) = "LQR aşımı azaltmıştır.";
    elseif LQR_Asim_Yuzde(i) > PID_Asim_Yuzde(i)
        Yorum(i) = "PID daha düşük aşım göstermiştir.";
    else
        Yorum(i) = "Aşım değerleri birbirine yakındır.";
    end
end

T = table(Eksen, ...
          PID_Asim_Yuzde, ...
          LQR_Asim_Yuzde, ...
          PID_Yerlesme_Suresi_s, ...
          LQR_Yerlesme_Suresi_s, ...
          PID_Kalici_Hata_m, ...
          LQR_Kalici_Hata_m, ...
          PID_RMS_Hata_m, ...
          LQR_RMS_Hata_m, ...
          Yorum);

disp(T);

% Excel'e aktarmak istersen
writetable(T, 'Cizelge_8_2_PID_LQR_Performans_Karsilastirmasi.xlsx');


%% Yardımcı fonksiyonlar

function metrics = calculatePerformance(t, signal, ref)

    signal = signal(:);
    t = t(:);

    % Hata
    error = ref - signal;

    % Maksimum aşım
    if abs(ref) > 1e-9
        overshoot = max(0, (max(signal) - ref) / abs(ref) * 100);
    else
        overshoot = max(abs(signal));
    end

    % Kalıcı hata
    steady_error = abs(ref - signal(end));

    % RMS hata
    rms_error = sqrt(mean(error.^2));

    % 2% yerleşme bandı
    tol = 0.02 * abs(ref);

    % Referans küçükse minimum tolerans ver
    if tol < 1e-6
        tol = 1e-3;
    end

    abs_error = abs(error);

    % Yerleşme süresi:
    % Hatanın tolerans bandına girip simülasyon sonuna kadar orada kaldığı ilk zaman
    settling_time = NaN;

    for k = 1:length(t)
        if all(abs_error(k:end) <= tol)
            settling_time = t(k);
            break;
        end
    end

    metrics.overshoot = overshoot;
    metrics.steady_error = steady_error;
    metrics.rms_error = rms_error;
    metrics.settling_time = settling_time;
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