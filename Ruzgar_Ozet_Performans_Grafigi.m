%% Şekil 8.31 - Rüzgar bozucusu altında özet performans grafiği
clc;

% Bu script için gerekli değişkenler:
% out_pid      : rüzgar bozuculu PID sonucu
% out_lqr      : rüzgar bozuculu LQR sonucu
% out_nominal  : rüzgar bozuculu Kayan Mod Kontrol sonucu

%% Metrikleri hesapla
M_pid = getWindMetrics(out_pid, 'pid');
M_lqr = getWindMetrics(out_lqr, 'lqr');
M_smc = getWindMetrics(out_nominal, 'smc');

%% Grafik verileri
controllers = categorical({'PID','LQR','Kayan Mod'});
controllers = reordercats(controllers, {'PID','LQR','Kayan Mod'});

rms_pos = [M_pid.rms_pos, M_lqr.rms_pos, M_smc.rms_pos];
max_ang = [M_pid.max_angle, M_lqr.max_angle, M_smc.max_angle];
max_mom = [M_pid.max_moment, M_lqr.max_moment, M_smc.max_moment];

%% Grafik
figure('Color','w','Name','Şekil 8.31 Rüzgar bozucusu altında özet performans grafiği');

subplot(3,1,1)
bar(controllers, rms_pos);
grid on;
ylabel('RMS Konum Hatası (m)');
title('Konum Takibi');

subplot(3,1,2)
bar(controllers, max_ang);
grid on;
ylabel('Maks. Açı Sapması (rad)');
title('Açısal Kararlılık');

subplot(3,1,3)
bar(controllers, max_mom);
grid on;
ylabel('Maks. Moment (N·m)');
title('Kontrol Eforu');

sgtitle('Rüzgar Bozucusu Altında Denetleyici Performans Özeti');

exportgraphics(gcf, 'Sekil_8_31_Ruzgar_Ozet_Performans_Grafigi.png', 'Resolution', 300);


%% Yardımcı fonksiyonlar
% Bu fonksiyonlar dosyanın en altında kalmalı.

function M = getWindMetrics(outData, type)

    switch lower(type)

        case 'pid'
            x = getVec(outData.x_data_pid);
            y = getVec(outData.y_data_pid);
            z = getVec(outData.z_data_pid);

            x_ref = makeSameLength(getVec(outData.x_des_out), outData.tout);
            y_ref = makeSameLength(getVec(outData.y_des_out), outData.tout);
            z_ref = makeSameLength(getVec(outData.z_des_out), outData.tout);

            phi   = getVec(outData.roll);
            theta = getVec(outData.pitch);
            psi   = getVec(outData.yaw);

            U2 = getVec(outData.U2_out);
            U3 = getVec(outData.U3_out);
            U4 = getVec(outData.U4_out);

        case 'lqr'
            x = getVec(outData.x_data_lqr);
            y = getVec(outData.y_data_lqr);
            z = getVec(outData.z_data_lqr);

            x_ref = makeSameLength(getVec(outData.x_desired), outData.tout);
            y_ref = makeSameLength(getVec(outData.y_desired), outData.tout);
            z_ref = makeSameLength(getVec(outData.z_desired), outData.tout);

            phi   = getVec(outData.phi_out);
            theta = getVec(outData.theta_out);
            psi   = getVec(outData.psi_out);

            U2 = getVec(outData.U2_out);
            U3 = getVec(outData.U3_out);
            U4 = getVec(outData.U4_out);

        case 'smc'
            x = getVec(outData.x_out);
            y = getVec(outData.y_out);
            z = getVec(outData.z_out);

            x_ref = makeSameLength(getVec(outData.x_desired_sliding), outData.tout);
            y_ref = makeSameLength(getVec(outData.y_desired_sliding), outData.tout);
            z_ref = makeSameLength(getVec(outData.z_desired_sliding), outData.tout);

            phi   = getVec(outData.roll);
            theta = getVec(outData.pitch);
            psi   = getVec(outData.yaw);

            U2 = getVec(outData.U2);
            U3 = getVec(outData.U3);
            U4 = getVec(outData.U4);

        otherwise
            error('type değeri pid, lqr veya smc olmalı.');
    end

    %% Hata hesapları
    ex = x_ref - x;
    ey = y_ref - y;
    ez = z_ref - z;

    %% Metrikler
    M.rms_pos = sqrt(mean(ex.^2 + ey.^2 + ez.^2));

    M.max_angle = max([ ...
        max(abs(phi)), ...
        max(abs(theta)), ...
        max(abs(psi)) ...
    ]);

    M.max_moment = max([ ...
        max(abs(U2)), ...
        max(abs(U3)), ...
        max(abs(U4)) ...
    ]);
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