function varargout = exportFigurePro(fig, filename, varargin)
% =========================================================================
%  exportFigurePro — Kapsamlı MATLAB Figür Dışa Aktarma Fonksiyonu
% =========================================================================
%
%  KULLANIM:
%    exportFigurePro(fig, 'grafik')
%    exportFigurePro(fig, 'grafik', 'Resolution', '4K')
%    exportFigurePro(fig, 'grafik', 'Resolution', 'FHD', 'Format', 'png')
%    exportFigurePro(fig, 'grafik', 'Resolution', [3840 2160], 'Format', {'png','pdf'})
%    exportFigurePro(fig, 'grafik', 'Resolution', 'all', 'Format', 'all')
%
%  GİRİŞLER:
%    fig      - Figure handle (gcf kullanabilirsiniz)
%    filename - Dosya adı (uzantısız). Windows/Linux/Mac için geçersiz
%               karakterler (\ / : * ? " < > |) otomatik olarak '_' ile
%               değiştirilir, bu yüzden ':' gibi karakterler içeren
%               başlıkları doğrudan filename olarak geçebilirsiniz.
%
%  SEÇENEKLER (isim-değer çiftleri):
%    'Resolution'  - Çözünürlük seçeneği:
%                    'FHD'        → 1920x1080
%                    'QHD'        → 2560x1440
%                    '4K'         → 3840x2160
%                    '8K'         → 7680x4320
%                    'A4'         → 2480x3508 (300 DPI)
%                    'print'      → 300 DPI (baskı kalitesi)
%                    'screen'     → 96 DPI (ekran kalitesi)
%                    [W H]        → Özel piksel boyutu [genişlik yükseklik]
%                    'all'        → Tüm ön tanımlı çözünürlükler
%                    (varsayılan: 'FHD')
%
%    'Format'      - Dosya formatı:
%                    'png'   → Kayıpsız, şeffaflık destekli
%                    'jpg'   → JPEG sıkıştırmalı
%                    'pdf'   → Vektörel (tez/makale için ideal)
%                    'svg'   → Vektörel, web için
%                    'eps'   → PostScript, yayın için
%                    'tiff'  → Yüksek kalite baskı
%                    'all'   → Tüm formatlar
%                    cell    → {'png','pdf'} gibi birden fazla
%                    (varsayılan: 'png')
%
%    'OutputDir'   - Kayıt klasörü (varsayılan: mevcut klasör)
%
%    'AspectRatio' - En-boy oranı kilidi:
%                    'auto'   → Mevcut figure oranını koru (varsayılan)
%                    '16:9'   → Zorla 16:9
%                    '4:3'    → Zorla 4:3
%                    '1:1'    → Kare
%
%    'Background'  - Arka plan rengi:
%                    'white'  → Beyaz (varsayılan)
%                    'none'   → Şeffaf (sadece PNG)
%                    'current'→ Mevcut figure rengini koru
%
%    'Quality'     - JPEG kalitesi 1-100 (varsayılan: 95)
%
%    'Preview'     - true/false, kayıt sonrası önizleme aç (varsayılan: false)
%
%    'Verbose'     - true/false, detaylı çıktı (varsayılan: true)
%
%  ÇIKTILAR:
%    Dosyalar belirtilen klasöre kaydedilir.
%    Fonksiyon kayıt edilen dosya yollarını döndürür (nargout > 0 ise).
%
%  ÖRNEKLER:
%    % Basit kullanım — FHD PNG
%    fig = figure; plot(sin(0:0.1:2*pi)); 
%    exportFigurePro(fig, 'sinus_dalga')
%
%    % Tez figürü — 4K PNG + vektörel PDF
%    exportFigurePro(fig, 'tez_figur_3', ...
%        'Resolution', '4K', ...
%        'Format', {'png','pdf'}, ...
%        'OutputDir', 'figures/', ...
%        'Background', 'white')
%
%    % Yayın kalitesi — tüm formatlar
%    exportFigurePro(fig, 'yayin_figur', ...
%        'Resolution', 'print', ...
%        'Format', 'all', ...
%        'AspectRatio', '16:9')
%
%    % Özel boyut
%    exportFigurePro(fig, 'ozel', 'Resolution', [2560 1600])
%
%    % Başlıkta ':' geçen bir isim — otomatik temizlenir
%    exportFigurePro(fig, 'Figure 1: Sekil8', 'Resolution', 'QHD')
%      → kaydedilen dosya adı: 'Figure 1_ Sekil8.png'
%
% =========================================================================
%  Yazar  : exportFigurePro v2.1
%  Tarih  : 2025
% =========================================================================

    %% ── Giriş doğrulama ──────────────────────────────────────────────────
    if nargin < 2
        error('exportFigurePro: En az 2 giriş gerekli: fig ve filename.');
    end
    if ~isgraphics(fig, 'figure')
        error('exportFigurePro: İlk giriş geçerli bir figure handle olmalı.');
    end

    %% ── Dosya adını temizle (Windows/Linux/Mac uyumlu) ────────────────────
    % Windows'ta yasaklı karakterler: \ / : * ? " < > |
    % Bunlara ek olarak başta/sonda boşluk ve nokta da sorun çıkarabilir.
    origFilename = filename;
    filename = regexprep(filename, '[\\/:*?"<>|]', '_');
    filename = strtrim(filename);
    filename = regexprep(filename, '\.+$', '');  % sondaki noktaları temizle

    if ~strcmp(filename, origFilename)
        fprintf('ℹ️  Dosya adı geçersiz karakterler içeriyordu, temizlendi:\n');
        fprintf('    "%s"  →  "%s"\n', origFilename, filename);
    end

    if isempty(filename)
        error('exportFigurePro: Geçersiz karakterler temizlendikten sonra dosya adı boş kaldı.');
    end

    %% ── Çözünürlük ön tanımları (piksel) ────────────────────────────────
    RESOLUTIONS = struct( ...
        'FHD',    [1920, 1080], ...
        'QHD',    [2560, 1440], ...
        'K4',     [3840, 2160], ...
        'K8',     [7680, 4320], ...
        'A4',     [2480, 3508], ...
        'print',  [],           ...   % DPI tabanlı, aşağıda hesaplanır
        'screen', []            ...   % DPI tabanlı
    );

    RESOLUTION_NAMES = {'FHD', 'QHD', '4K', '8K', 'A4'};

    %% ── Format ön tanımları ──────────────────────────────────────────────
    FORMAT_FLAGS = struct( ...
        'png',  '-dpng',  ...
        'jpg',  '-djpeg', ...
        'pdf',  '-dpdf',  ...
        'svg',  '-dsvg',  ...
        'eps',  '-depsc', ...
        'tiff', '-dtiff'  ...
    );
    ALL_FORMATS = {'png', 'jpg', 'pdf', 'svg', 'eps', 'tiff'};

    %% ── Varsayılan parametreler ──────────────────────────────────────────
    p = inputParser();
    p.CaseSensitive = false;
    addParameter(p, 'Resolution',  'FHD',    @(x) true);
    addParameter(p, 'Format',      'png',    @(x) true);
    addParameter(p, 'OutputDir',   '',       @ischar);
    addParameter(p, 'AspectRatio', 'auto',   @ischar);
    addParameter(p, 'Background',  'white',  @ischar);
    addParameter(p, 'Quality',     95,       @(x) isnumeric(x) && x>=1 && x<=100);
    addParameter(p, 'Preview',     false,    @islogical);
    addParameter(p, 'Verbose',     true,     @islogical);
    parse(p, varargin{:});
    opts = p.Results;

    %% ── Çıktı klasörünü hazırla ──────────────────────────────────────────
    if ~isempty(opts.OutputDir)
        if ~exist(opts.OutputDir, 'dir')
            mkdir(opts.OutputDir);
            logMsg(opts.Verbose, '📁 Klasör oluşturuldu: %s', opts.OutputDir);
        end
    end

    %% ── Formatları listele ───────────────────────────────────────────────
    fmtInput = opts.Format;
    if ischar(fmtInput)
        if strcmpi(fmtInput, 'all')
            formats = ALL_FORMATS;
        else
            formats = {lower(fmtInput)};
        end
    elseif iscell(fmtInput)
        formats = lower(fmtInput);
    else
        error('exportFigurePro: ''Format'' string veya cell array olmalı.');
    end

    % Format doğrula
    for i = 1:numel(formats)
        if ~isfield(FORMAT_FLAGS, formats{i})
            error('exportFigurePro: Tanımsız format: ''%s''. Geçerliler: %s', ...
                  formats{i}, strjoin(ALL_FORMATS, ', '));
        end
    end

    %% ── Çözünürlükleri listele ───────────────────────────────────────────
    resInput = opts.Resolution;
    if isnumeric(resInput)
        % Kullanıcı [W H] verdi
        if numel(resInput) ~= 2
            error('exportFigurePro: Sayısal ''Resolution'' [genişlik yükseklik] olmalı.');
        end
        resList = {struct('name', sprintf('%dx%d', resInput(1), resInput(2)), ...
                          'px',   resInput)};

    elseif ischar(resInput)
        resInputUp = upper(resInput);

        if strcmpi(resInputUp, 'ALL')
            resList = {};
            for i = 1:numel(RESOLUTION_NAMES)
                rn = RESOLUTION_NAMES{i};
                key = strrep(rn, 'K', 'K'); % struct field: '4K' -> 'K4'
                key = regexprep(rn, '(\d+)K', 'K$1');
                if isfield(RESOLUTIONS, key)
                    resList{end+1} = struct('name', rn, 'px', RESOLUTIONS.(key)); %#ok
                end
            end

        elseif strcmpi(resInputUp, 'PRINT')
            resList = {struct('name', 'print_300dpi', 'px', [], 'dpi', 300)};

        elseif strcmpi(resInputUp, 'SCREEN')
            resList = {struct('name', 'screen_96dpi', 'px', [], 'dpi', 96)};

        elseif strcmpi(resInputUp, 'FHD')
            resList = {struct('name', 'FHD', 'px', [1920 1080])};
        elseif strcmpi(resInputUp, 'QHD')
            resList = {struct('name', 'QHD', 'px', [2560 1440])};
        elseif strcmpi(resInputUp, '4K')
            resList = {struct('name', '4K', 'px', [3840 2160])};
        elseif strcmpi(resInputUp, '8K')
            resList = {struct('name', '8K', 'px', [7680 4320])};
        elseif strcmpi(resInputUp, 'A4')
            resList = {struct('name', 'A4_300dpi', 'px', [2480 3508])};
        else
            error('exportFigurePro: Tanımsız çözünürlük: ''%s''.\nGeçerliler: FHD, QHD, 4K, 8K, A4, print, screen, all, veya [W H]', resInput);
        end
    else
        error('exportFigurePro: ''Resolution'' string veya [W H] sayısal dizi olmalı.');
    end

    %% ── Figure'ı kaydet ─────────────────────────────────────────────────
    savedFiles = {};
    origUnits    = fig.Units;
    origPosition = fig.Position;
    origColor    = fig.Color;
    origPaperPos = get(fig, 'PaperPosition');
    origPaperMode= get(fig, 'PaperPositionMode');

    try
        % Arka plan ayarla
        switch lower(opts.Background)
            case 'white'
                fig.Color = [1 1 1];
            case 'none'
                fig.Color = 'none';
            case 'current'
                % değiştirme
        end

        % Mevcut en-boy oranını al
        fig.Units = 'pixels';
        curPx = fig.Position(3:4);
        curAR = curPx(1) / curPx(2);

        for ri = 1:numel(resList)
            res = resList{ri};

            % Hedef piksel boyutunu belirle
            if isfield(res, 'dpi') && ~isempty(res.dpi)
                % DPI tabanlı — figure'ın inç boyutunu kullan
                fig.Units = 'inches';
                inchSz = fig.Position(3:4);
                targetW = round(inchSz(1) * res.dpi);
                targetH = round(inchSz(2) * res.dpi);
                dpiVal  = res.dpi;
            else
                targetW = res.px(1);
                targetH = res.px(2);

                % En-boy oranı uygula
                switch lower(opts.AspectRatio)
                    case '16:9',    targetH = round(targetW * 9/16);
                    case '4:3',     targetH = round(targetW * 3/4);
                    case '1:1',     targetH = targetW;
                    case 'auto'
                        % Verilen piksel içinde mevcut oranı koru
                        if (targetW / curAR) <= targetH
                            targetH = round(targetW / curAR);
                        else
                            targetW = round(targetH * curAR);
                        end
                end

                dpiVal = 96; % referans — exportgraphics için hesaplanacak
            end

            % Figure boyutunu ayarla
            inchW = targetW / 96;
            inchH = targetH / 96;
            fig.Units = 'inches';
            fig.Position = [fig.Position(1), fig.Position(2), inchW, inchH];

            % Kesin DPI hesapla
            exactDPI = round(targetW / inchW);

            % Her format için kaydet
            for fi = 1:numel(formats)
                fmt = formats{fi};
                flag = FORMAT_FLAGS.(fmt);

                % Dosya adı oluştur
                if numel(resList) > 1 && numel(formats) > 1
                    outName = sprintf('%s_%s.%s', filename, res.name, fmt);
                elseif numel(resList) > 1
                    outName = sprintf('%s_%s.%s', filename, res.name, fmt);
                elseif numel(formats) > 1
                    outName = sprintf('%s.%s', filename, fmt);
                else
                    outName = sprintf('%s.%s', filename, fmt);
                end

                if ~isempty(opts.OutputDir)
                    outPath = fullfile(opts.OutputDir, outName);
                else
                    outPath = outName;
                end

                % Dosya zaten varsa otomatik numara ekle (_1, _2, ...)
                if exist(outPath, 'file')
                    [fDir, fName, fExt] = fileparts(outPath);
                    counter = 1;
                    while exist(outPath, 'file')
                        newName = sprintf('%s_%d%s', fName, counter, fExt);
                        outPath = fullfile(fDir, newName);
                        counter = counter + 1;
                    end
                    logMsg(opts.Verbose, '⚠️  Mevcut dosyayla çakışma → yeni ad: %s', outPath);
                end

                % Kaydet
                tic;
                try
                    if ismember(fmt, {'pdf', 'svg', 'eps'})
                        % Vektörel — exportgraphics kullan (R2020a+)
                        if exist('exportgraphics', 'file')
                            exportgraphics(fig, outPath, 'ContentType', 'vector');
                        else
                            print(fig, outPath, flag);
                        end
                    elseif strcmp(fmt, 'jpg')
                        if exist('exportgraphics', 'file')
                            exportgraphics(fig, outPath, ...
                                'Resolution', exactDPI, ...
                                'ContentType', 'image', ...
                                'JPEGQuality', opts.Quality);
                        else
                            print(fig, strrep(outPath,'.jpg',''), flag, ...
                                  sprintf('-r%d', exactDPI));
                        end
                    else
                        if exist('exportgraphics', 'file')
                            exportgraphics(fig, outPath, 'Resolution', exactDPI);
                        else
                            print(fig, strrep(outPath,['.' fmt],''), flag, ...
                                  sprintf('-r%d', exactDPI));
                        end
                    end

                    elapsed = toc;

                    % Dosya boyutu
                    info = dir(outPath);
                    if ~isempty(info)
                        fsize = formatFileSize(info.bytes);
                    else
                        fsize = '?';
                    end

                    logMsg(opts.Verbose, ...
                        '✅ Kaydedildi: %-40s | %dx%d px | %s | %.2f sn', ...
                        outPath, targetW, targetH, fsize, elapsed);

                    savedFiles{end+1} = outPath; %#ok

                catch ME
                    warning('exportFigurePro: Kayıt hatası — %s\n  %s', outPath, ME.message);
                end
            end
        end

    catch ME
        % Figure'ı sıfırla, sonra hata fırlat
        fig.Units = origUnits;
        fig.Position = origPosition;
        fig.Color = origColor;
        rethrow(ME);
    end

    %% ── Figure'ı eski haline getir ───────────────────────────────────────
    fig.Units    = origUnits;
    fig.Position = origPosition;
    fig.Color    = origColor;
    set(fig, 'PaperPosition',     origPaperPos);
    set(fig, 'PaperPositionMode', origPaperMode);

    %% ── Özet ─────────────────────────────────────────────────────────────
    if opts.Verbose && numel(savedFiles) > 1
        fprintf('\n📊 Toplam %d dosya kaydedildi.\n', numel(savedFiles));
    end

    %% ── Önizleme ─────────────────────────────────────────────────────────
    if opts.Preview && ~isempty(savedFiles)
        % İlk PNG veya JPG dosyasını aç
        imgFiles = savedFiles(cellfun(@(f) ...
            any(endsWith(f, {'.png','.jpg','.jpeg'})), savedFiles));
        if ~isempty(imgFiles)
            img = imread(imgFiles{1});
            figure('Name', ['Önizleme: ' imgFiles{1}], 'NumberTitle', 'off');
            imshow(img);
            title(imgFiles{1}, 'Interpreter', 'none');
        end
    end

    %% ── Çıktı ────────────────────────────────────────────────────────────
    if nargout > 0
        varargout{1} = savedFiles;
    end
end

%% ── Yardımcı: Log ────────────────────────────────────────────────────────
function logMsg(verbose, fmt, varargin)
    if verbose
        fprintf([fmt '\n'], varargin{:});
    end
end

%% ── Yardımcı: Dosya boyutu ───────────────────────────────────────────────
function str = formatFileSize(bytes)
    if bytes >= 1e6
        str = sprintf('%.1f MB', bytes/1e6);
    elseif bytes >= 1e3
        str = sprintf('%.1f KB', bytes/1e3);
    else
        str = sprintf('%d B', bytes);
    end
end

%% ── Yardımcı: String sonu kontrolü (R2016b öncesi uyumluluk) ────────────
function tf = endsWith(str, suffixes)
    if ischar(suffixes), suffixes = {suffixes}; end
    tf = false(1, numel(suffixes));
    for i = 1:numel(suffixes)
        s = suffixes{i};
        if numel(str) >= numel(s)
            tf(i) = strcmpi(str(end-numel(s)+1:end), s);
        end
    end
end