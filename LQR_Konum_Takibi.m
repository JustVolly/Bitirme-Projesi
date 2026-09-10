%% Şekil 8.6 - LQR kontrol altında x-y-z konum takibi
clc;

% Zaman vektörü
t = out.tout;

% LQR konum çıkışları
x = getVec(out.x_data_lqr);
y = getVec(out.y_data_lqr);
z = getVec(out.z_data_lqr);

% Referans sinyalleri
x_ref = getVec(out.x_desired);
y_ref = getVec(out.y_desired);
z_ref = getVec(out.z_desired);

% Referanslar sabit veya uzunluk farklıysa zamanla aynı uzunluğa getir
x_ref = makeSameLength(x_ref, t);
y_ref = makeSameLength(y_ref, t);
z_ref = makeSameLength(z_ref, t);

% Grafik
figure('Color','w','Name','Şekil 8.6 LQR kontrol altında x-y-z konum takibi');

%% x ekseni
subplot(3,1,1)
plot(t, x, 'LineWidth', 1.5); hold on;
plot(t, x_ref, '--', 'LineWidth', 1.3);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('x Ekseni Konum Takibi');
legend('x', 'x_{ref}', 'Location', 'best');

%% y ekseni
subplot(3,1,2)
plot(t, y, 'LineWidth', 1.5); hold on;
plot(t, y_ref, '--', 'LineWidth', 1.3);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('y Ekseni Konum Takibi');
legend('y', 'y_{ref}', 'Location', 'best');

% y grafiğini referans etrafında ortala
centerAroundReference(y, y_ref);

%% z ekseni
subplot(3,1,3)
plot(t, z, 'LineWidth', 1.5); hold on;
plot(t, z_ref, '--', 'LineWidth', 1.3);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('z Ekseni Konum Takibi');
legend('z', 'z_{ref}', 'Location', 'best');

% z grafiğini referans etrafında ortala
centerAroundReference(z, z_ref);

sgtitle('LQR Kontrol Altında x-y-z Konum Takibi');

% Yüksek çözünürlüklü kaydetmek için
exportgraphics(gcf, 'Sekil_8_6_LQR_xyz_konum_takibi.png', 'Resolution', 300);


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
        % Referans uzunluğu farklıysa son değer sabit referans kabul edilir
        vout = vin(end) * ones(size(t));
    end
end

function centerAroundReference(signal, ref)
    % Referans sabit kabul edilir
    ref_val = ref(end);

    % Referansa göre maksimum sapma
    max_dev = max(abs(signal - ref_val));

    % Eğer sapma çok küçükse grafiğin boş görünmemesi için minimum aralık ver
    if max_dev < 1e-6
        max_dev = max(abs(ref_val)*0.05, 0.1);
    end

    % Biraz boşluk bırak
    margin = 1.20;

    ylim([ref_val - margin*max_dev, ref_val + margin*max_dev]);
end