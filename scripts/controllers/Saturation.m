%% Şekil 6.4 - Satürasyon fonksiyonu
clc; clear; close all;

% s/delta aralığı
sigma = linspace(-3, 3, 1000);

% satürasyon fonksiyonu
sat_sigma = min(max(sigma, -1), 1);

% Grafik
figure('Color','w');

plot(sigma, sat_sigma, 'LineWidth', 2);
grid on;

xlabel('s / \delta');
ylabel('sat(s / \delta)');
title('Satürasyon Fonksiyonunun Kayma Yüzeyi Çevresindeki Davranışı');

xline(-1, '--', 'LineWidth', 1);
xline(1, '--', 'LineWidth', 1);
yline(-1, '--', 'LineWidth', 1);
yline(1, '--', 'LineWidth', 1);

xlim([-3 3]);
ylim([-1.3 1.3]);

exportgraphics(gcf, 'Sekil_6_4_Saturasyon_Fonksiyonu.png', 'Resolution', 300);