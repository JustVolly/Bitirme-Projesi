%% =========================================================
% GÜNCEL PERFORMANS TABLOLARI
% Normal koşum + rüzgarlı koşum + kontrol girişleri + robot kol etkisi
%
% Gerekli workspace değişkenleri:
% out_pid, out_lqr, out_nominal
% pid_wind, lqr_wind, smc_wind
%
% Çıktılar:
% figures/tablo_normal_performans.csv
% figures/tablo_ruzgar_performans.csv
% figures/tablo_kontrol_girisleri.csv
% figures/tablo_robot_kol_etkisi.csv
% figures/sunum_tablolari_latex.txt
% =========================================================

clc;

%% ---------------------------------------------------------
% Çıkış klasörü - güvenli oluşturma
% ----------------------------------------------------------

outFolder = fullfile(pwd, 'figures');

if ~isfolder(outFolder)
    [status, msg] = mkdir(outFolder);

    if ~status
        error('figures klasörü oluşturulamadı: %s', msg);
    end
end

disp('Tabloların kaydedileceği klasör:');
disp(outFolder);

%% ---------------------------------------------------------
% Veri setleri
% ----------------------------------------------------------

normalSets(1).name = "PID";
normalSets(1).data = out_pid;
normalSets(1).type = "PID";

normalSets(2).name = "LQR";
normalSets(2).data = out_lqr;
normalSets(2).type = "LQR";

normalSets(3).name = "SMC";
normalSets(3).data = out_nominal;
normalSets(3).type = "SMC";


windSets(1).name = "PID";
windSets(1).data = pid_wind;
windSets(1).type = "PID";

windSets(2).name = "LQR";
windSets(2).data = lqr_wind;
windSets(2).type = "LQR";

windSets(3).name = "SMC";
windSets(3).data = smc_wind;
windSets(3).type = "SMC";

%% =========================================================
% 1) NORMAL KOŞUM PERFORMANS TABLOSU
% =========================================================

normalRows = [];

for i = 1:numel(normalSets)

    name = normalSets(i).name;
    data = normalSets(i).data;
    type = normalSets(i).type;

    S = getXYZSignals(data, type);

    ex = S.x_ref - S.x;
    ey = S.y_ref - S.y;
    ez = S.z_ref - S.z;

    e_norm = sqrt(ex.^2 + ey.^2 + ez.^2);

    rms_err = rms(e_norm);
    max_err = max(abs(e_norm));
    settling_time = computeSettlingTime(S.t, e_norm, settling_tol, settling_hold_time);

    normalRows = [normalRows; ...
        table(name, rms_err, max_err, settling_time, ...
        'VariableNames', {'Kontrolcu','RMS_Hata_m','Maksimum_Asim_m','Yerlesme_Zamani_s'})];
end

disp('--- Normal Koşum Performans Tablosu ---');
disp(normalRows);

writetable(normalRows, fullfile(outFolder, 'tablo_normal_performans.csv'));

%% =========================================================
% 2) RÜZGARLI KOŞUM PERFORMANS TABLOSU
% =========================================================

windRows = [];

for i = 1:numel(windSets)

    name = windSets(i).name;
    data = windSets(i).data;
    type = windSets(i).type;

    S = getXYZSignals(data, type);

    ex = S.x_ref - S.x;
    ey = S.y_ref - S.y;
    ez = S.z_ref - S.z;

    e_norm = sqrt(ex.^2 + ey.^2 + ez.^2);

    idxWind = S.t >= wind_start & S.t <= wind_end;

    if any(idxWind)
        max_dev = max(abs(e_norm(idxWind)));
    else
        max_dev = max(abs(e_norm));
    end

    rms_err_wind = rms(e_norm);
    return_time = computeReturnTime(S.t, e_norm, wind_end, settling_tol, settling_hold_time);

    windRows = [windRows; ...
        table(name, rms_err_wind, max_dev, return_time, ...
        'VariableNames', {'Kontrolcu','RMS_Hata_m','Maksimum_Sapma_m','Geri_Donus_Suresi_s'})];
end

disp('--- Rüzgarlı Koşum Performans Tablosu ---');
disp(windRows);

writetable(windRows, fullfile(outFolder, 'tablo_ruzgar_performans.csv'));

%% =========================================================
% 3) KONTROL GİRİŞLERİ TABLOSU
% =========================================================

controlRows = [];

for i = 1:numel(normalSets)

    name = normalSets(i).name;
    data = normalSets(i).data;
    type = normalSets(i).type;

    U = getControlSignals(data, type);

    rms_U1 = rms(U.U1);

    moment_norm = sqrt(U.U2.^2 + U.U3.^2 + U.U4.^2);
    rms_moment = rms(moment_norm);

    max_U3 = max(abs(U.U3));

    controlRows = [controlRows; ...
        table(name, rms_U1, rms_moment, max_U3, ...
        'VariableNames', {'Kontrolcu','RMS_U1','RMS_Moment','Maksimum_U3'})];
end

disp('--- Kontrol Girişleri Tablosu ---');
disp(controlRows);

writetable(controlRows, fullfile(outFolder, 'tablo_kontrol_girisleri.csv'));

%% =========================================================
% 4) ROBOT KOL ETKİSİ TABLOSU
% =========================================================

armRows = [];

for i = 1:numel(normalSets)

    name = normalSets(i).name;
    data = normalSets(i).data;
    type = normalSets(i).type;

    A = getArmSignals(data, type);

    % Uç eleman toplam hareket büyüklüğü
    end_effector_error = sqrt((A.xE - A.xE(1)).^2 + (A.zE - A.zE(1)).^2);

    rms_effector_error = rms(end_effector_error);
    max_effector_error = max(abs(end_effector_error));

    % Output içinde doğrudan theta yoksa uç elemandan türetilir.
    theta = atan2(A.zE, A.xE);

    theta_error = theta - theta(1);
    rms_theta_error = rms(theta_error);
    max_theta_error = max(abs(theta_error));

    armRows = [armRows; ...
        table(name, rms_effector_error, max_effector_error, rms_theta_error, max_theta_error, ...
        'VariableNames', {'Kontrolcu','RMS_Uc_Eleman_Hatasi_m','Maks_Uc_Eleman_Hatasi_m','RMS_Kol_Acisi_Hatasi_rad','Maks_Kol_Acisi_Hatasi_rad'})];
end

disp('--- Robot Kol Etkisi Tablosu ---');
disp(armRows);

writetable(armRows, fullfile(outFolder, 'tablo_robot_kol_etkisi.csv'));

%% =========================================================
% 5) LATEX TABLO METNİ OLUŞTUR
% =========================================================

latexFile = fullfile(outFolder, 'sunum_tablolari_latex.txt');
fid = fopen(latexFile, 'w');

fprintf(fid, '%% ======================================================\n');
fprintf(fid, '%% Normal Koşum Performans Tablosu\n');
fprintf(fid, '%% ======================================================\n\n');
writeLatexTable(fid, normalRows, 'Normal koşum performans değerleri');

fprintf(fid, '\n\n%% ======================================================\n');
fprintf(fid, '%% Rüzgarlı Koşum Performans Tablosu\n');
fprintf(fid, '%% ======================================================\n\n');
writeLatexTable(fid, windRows, 'Rüzgar bozucusu altında performans değerleri');

fprintf(fid, '\n\n%% ======================================================\n');
fprintf(fid, '%% Kontrol Girişleri Tablosu\n');
fprintf(fid, '%% ======================================================\n\n');
writeLatexTable(fid, controlRows, 'Kontrol girişleri karşılaştırması');

fprintf(fid, '\n\n%% ======================================================\n');
fprintf(fid, '%% Robot Kol Etkisi Tablosu\n');
fprintf(fid, '%% ======================================================\n\n');
writeLatexTable(fid, armRows, 'Robot kol etkisi karşılaştırması');

fclose(fid);

disp('LaTeX tablo metni oluşturuldu:');
disp(latexFile);

disp('Tüm güncel tablolar başarıyla oluşturuldu.');

%% =========================================================
% YARDIMCI FONKSİYONLAR
% =========================================================

function S = getXYZSignals(data, type)

    t = getTime(data);

    switch upper(type)
        case "PID"
            x = getSignal(data, {'x_data_pid','x_out','x'});
            y = getSignal(data, {'y_data_pid','y_out','y'});
            z = getSignal(data, {'z_data_pid','z_out','z'});

            x_ref = getSignal(data, {'x_des_out','x_desired','x_desired_sliding','x_ref'});
            y_ref = getSignal(data, {'y_des_out','y_desired','y_desired_sliding','y_ref'});
            z_ref = getSignal(data, {'z_des_out','z_desired','z_desired_sliding','z_ref'});

        case "LQR"
            x = getSignal(data, {'x_data_lqr','x_out','x'});
            y = getSignal(data, {'y_data_lqr','y_out','y'});
            z = getSignal(data, {'z_data_lqr','z_out','z'});

            x_ref = getSignal(data, {'x_desired','x_des_out','x_desired_sliding','x_ref'});
            y_ref = getSignal(data, {'y_desired','y_des_out','y_desired_sliding','y_ref'});
            z_ref = getSignal(data, {'z_desired','z_des_out','z_desired_sliding','z_ref'});

        case "SMC"
            x = getSignal(data, {'x_out','x_data_smc','x'});
            y = getSignal(data, {'y_out','y_data_smc','y'});
            z = getSignal(data, {'z_out','z_data_smc','z'});

            x_ref = getSignal(data, {'x_desired_sliding','x_desired','x_des_out','x_ref'});
            y_ref = getSignal(data, {'y_desired_sliding','y_desired','y_des_out','y_ref'});
            z_ref = getSignal(data, {'z_desired_sliding','z_desired','z_des_out','z_ref'});

        otherwise
            error('Bilinmeyen kontrolcü tipi.');
    end

    x = alignLength(x, t);
    y = alignLength(y, t);
    z = alignLength(z, t);

    x_ref = alignLength(x_ref, t);
    y_ref = alignLength(y_ref, t);
    z_ref = alignLength(z_ref, t);

    S.t = t;
    S.x = x;
    S.y = y;
    S.z = z;
    S.x_ref = x_ref;
    S.y_ref = y_ref;
    S.z_ref = z_ref;
end

function U = getControlSignals(data, type)

    t = getTime(data);

    switch upper(type)
        case {"PID","LQR"}
            U1 = getSignal(data, {'U1_out','U1'});
            U2 = getSignal(data, {'U2_out','U2'});
            U3 = getSignal(data, {'U3_out','U3'});
            U4 = getSignal(data, {'U4_out','U4'});

        case "SMC"
            U1 = getSignal(data, {'U1','U1_out'});
            U2 = getSignal(data, {'U2','U2_out'});
            U3 = getSignal(data, {'U3','U3_out'});
            U4 = getSignal(data, {'U4','U4_out'});

        otherwise
            error('Bilinmeyen kontrolcü tipi.');
    end

    U.U1 = alignLength(U1, t);
    U.U2 = alignLength(U2, t);
    U.U3 = alignLength(U3, t);
    U.U4 = alignLength(U4, t);
end

function A = getArmSignals(data, type)

    t = getTime(data);

    xE = getSignal(data, {'efectorx','effectorx','x_effector','X_effector'});
    zE = getSignal(data, {'efectorz','effectorz','z_effector','Z_effector'});

    A.t = t;
    A.xE = alignLength(xE, t);
    A.zE = alignLength(zE, t);
end

function t = getTime(data)

    try
        t = data.tout;
    catch
        try
            t = data.get('tout');
        catch
            error('tout bulunamadı.');
        end
    end

    t = vec(t);
end

function y = getSignal(data, candidateNames)

    for i = 1:numel(candidateNames)
        nm = candidateNames{i};

        try
            y = data.(nm);
            y = vec(y);
            return;
        catch
        end

        try
            y = data.get(nm);
            y = vec(y);
            return;
        catch
        end
    end

    error('Sinyal bulunamadı. Aranan isimler: %s', strjoin(candidateNames, ', '));
end

function y = vec(sig)

    if isa(sig, 'timeseries')
        y = sig.Data;

    elseif isa(sig, 'Simulink.SimulationData.Signal')
        y = sig.Values.Data;

    else
        y = sig;
    end

    y = squeeze(y);
    y = y(:);
end

function yout = alignLength(y, t)

    y = vec(y);
    t = t(:);

    if isempty(y)
        yout = zeros(size(t));
        return;
    end

    if isscalar(y)
        yout = y * ones(size(t));
        return;
    end

    if numel(y) == numel(t)
        yout = y(:);
        return;
    end

    tin = linspace(t(1), t(end), numel(y))';
    yout = interp1(tin, y, t, 'linear', 'extrap');
    yout = yout(:);
end

function ts = computeSettlingTime(t, e, tol, holdTime)

    t = t(:);
    e = abs(e(:));

    ts = NaN;

    for k = 1:numel(t)
        idx = t >= t(k);

        if isempty(idx) || ~any(idx)
            continue;
        end

        if all(e(idx) <= tol)
            if t(end) - t(k) >= holdTime
                ts = t(k);
                return;
            end
        end
    end
end

function tr = computeReturnTime(t, e, windEnd, tol, holdTime)

    t = t(:);
    e = abs(e(:));

    tr = NaN;

    idxStart = find(t >= windEnd, 1, 'first');

    if isempty(idxStart)
        return;
    end

    for k = idxStart:numel(t)

        idx = t >= t(k);

        if all(e(idx) <= tol)
            if t(end) - t(k) >= holdTime
                tr = t(k) - windEnd;
                return;
            end
        end
    end
end

function writeLatexTable(fid, T, captionText)

    varNames = T.Properties.VariableNames;

    fprintf(fid, '\\begin{table}[h]\n');
    fprintf(fid, '\\centering\n');
    fprintf(fid, '\\small\n');
    fprintf(fid, '\\caption{%s}\n', captionText);

    fprintf(fid, '\\begin{tabular}{');

    for i = 1:numel(varNames)
        if i == 1
            fprintf(fid, 'l');
        else
            fprintf(fid, 'c');
        end
    end

    fprintf(fid, '}\n');
    fprintf(fid, '\\hline\n');

    for i = 1:numel(varNames)
        name = strrep(varNames{i}, '_', '\\_');
        if i < numel(varNames)
            fprintf(fid, '%s & ', name);
        else
            fprintf(fid, '%s \\\\\n', name);
        end
    end

    fprintf(fid, '\\hline\n');

    for r = 1:height(T)
        for c = 1:width(T)

            val = T{r,c};

            if iscell(val)
                val = val{1};
            end

            if isstring(val)
                txt = char(val);
            elseif isnumeric(val)
                if isnan(val)
                    txt = '--';
                else
                    txt = sprintf('%.4g', val);
                end
            else
                txt = char(string(val));
            end

            if c < width(T)
                fprintf(fid, '%s & ', txt);
            else
                fprintf(fid, '%s \\\\\n', txt);
            end
        end
    end

    fprintf(fid, '\\hline\n');
    fprintf(fid, '\\end{tabular}\n');
    fprintf(fid, '\\end{table}\n');
end