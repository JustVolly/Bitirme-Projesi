%% Şekil 8.2 - PID kontrol altında x-y-z konum takibi

t = out.tout;

x = getVec(out.x_data_pid);
y = getVec(out.y_data_pid);
z = getVec(out.z_data_pid);

x_ref = getVec(out.x_des_out);
y_ref = getVec(out.y_des_out);
z_ref = getVec(out.z_des_out);

x_ref = makeSameLength(x_ref, t);
y_ref = makeSameLength(y_ref, t);
z_ref = makeSameLength(z_ref, t);

figure('Color','w','Name','Şekil 8.2 PID kontrol altında x-y-z konum takibi');

%% x ekseni
subplot(3,1,1)
plot(t, x, 'LineWidth', 1.5); hold on;
plot(t, x_ref, '--', 'LineWidth', 1.3);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('x Ekseni Konum Takibi');
legend('x', 'x_{ref}', 'Location', 'best');

% x grafiğini referansa göre ortala
centerYaxis(x, x_ref);

%% y ekseni
subplot(3,1,2)
plot(t, y, 'LineWidth', 1.5); hold on;
plot(t, y_ref, '--', 'LineWidth', 1.3);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('y Ekseni Konum Takibi');
legend('y', 'y_{ref}', 'Location', 'best');

%% z ekseni
subplot(3,1,3)
plot(t, z, 'LineWidth', 1.5); hold on;
plot(t, z_ref, '--', 'LineWidth', 1.3);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('z Ekseni Konum Takibi');
legend('z', 'z_{ref}', 'Location', 'best');

% z grafiğini referansa göre ortala
centerYaxis(z, z_ref);

sgtitle('PID Kontrol Altında x-y-z Konum Takibi');

exportgraphics(gcf, 'Sekil_8_2_PID_xyz_konum_takibi.png', 'Resolution', 300);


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

function centerYaxis(signal, ref)
    ref_val = ref(end);

    max_dev = max(abs(signal - ref_val));

    if max_dev == 0
        max_dev = abs(ref_val) * 0.05;
    end

    margin = 1.15; % biraz boşluk bırakır
    ylim([ref_val - margin*max_dev, ref_val + margin*max_dev]);
end