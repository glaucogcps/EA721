% Limpa o workspace e a janela de comando
clear; clc;

% --- 1. Definir as variáveis simbólicas e parâmetros do sistema ---
syms s t;

m1 = 2500; % kg
m2 = 320; % kg
k1 = 80000; % N/m 
k2 = 500000; % N/m
b1 = 350; % Ns/m
b2 = 15020; % Ns/m

% --- 2. Recalcular Gu(s) como objeto tf (Função de Transferência) ---
% Parcelas de X2(s)
Hw2_sym = (b2*s^3) + (k2 + b1*b2/m1)*s^2 + (b1*k2/m1 + b2*k1/m1)*s + k1*k2/m1;
Hx2_sym = m2*s^4 + (b2 + m2*b1/m1+ b1)*s^3 + (k2 + b1*b2/m1 + m2*k1/m1 + k1)*s^2 + (b1*k2/m1 + b2*k1/m1)*s + k1*k2/m1;

% Parcelas de X1(s)
Hx1_sym = (m2*s^2 + b2*s + k2)/(m1*Hx2_sym);

% Definição da função de transferência Gu (simbólica)
Gu_sym = Hx1_sym + s^2/Hx2_sym;

% Conversão de Gu_sym para objeto tf
[numGu_sym, denGu_sym] = numden(Gu_sym);
numGu_coeffs = double(fliplr(coeffs(numGu_sym, s)));
denGu_coeffs = double(fliplr(coeffs(denGu_sym, s)));

Gu = tf(numGu_coeffs, denGu_coeffs);


% --- 3. Ganho k projetado anteriormente (do item d) ---
k_dB = 160; 
k = 10^(k_dB / 20);

fprintf('Ganho k utilizado: %.4e\n', k);

% --- 4. Implementar o controlador de avanço C(s) ---
tau = 0.0023;
alpha = 0.2596;
num_C = [tau, 1];
den_C = [alpha*tau, 1];
C = tf(num_C, den_C);

% --- 5. Função de malha aberta compensada L_nova(s) = k * C(s) * Gu(s) ---
L_nova = k * C * Gu;

fprintf('Função de Malha Aberta Compensada L_nova(s):\n');
disp(L_nova);

% --- 6. Calcular as funções F e S ---
F = feedback(L_nova, 1); % F = L_nova / (1 + L_nova)
S = 1 / (1 + L_nova);   % S = 1 / (1 + L_nova)

fprintf('\nFunção de Sensibilidade Complementar F(s):\n');
disp(F);
fprintf('\nFunção de Sensibilidade S(s):\n');
disp(S);

% --- 7. Plotar os diagramas de Bode de F e S ---

% Criar uma figura para o diagrama de Bode de F
figure;
bode(F);
grid on;
title('Diagrama de Bode da Função de Sensibilidade Complementar F(s)');

% Criar uma figura para o diagrama de Bode de S
figure;
bode(S);
grid on;
title('Diagrama de Bode da Função de Sensibilidade S(s)');

% --- 8. Análise rápida dos picos de F e S (opcional, para discussão) ---
[magF, ~, wF] = bode(F);
[magS, ~, wS] = bode(S);

% Converter magnitude para escala linear e encontrar o pico
magF_linear = squeeze(magF); % Remove dimensões singleton
magS_linear = squeeze(magS);

[peakF_mag_linear, idxF] = max(magF_linear);
peakF_freq = wF(idxF);
peakF_mag_dB = 20*log10(peakF_mag_linear);

[peakS_mag_linear, idxS] = max(magS_linear);
peakS_freq = wS(idxS);
peakS_mag_dB = 20*log10(peakS_mag_linear);

fprintf('\n--- Análise dos Picos ---\n');
fprintf('Pico da Função de Sensibilidade Complementar F(s):\n');
fprintf('  Magnitude: %.2f dB (em %.2f rad/s)\n', peakF_mag_dB, peakF_freq);
fprintf('Pico da Função de Sensibilidade S(s):\n');
fprintf('  Magnitude: %.2f dB (em %.2f rad/s)\n', peakS_mag_dB, peakS_freq);

% Interpretação dos picos
if peakF_mag_dB > 3 % Geralmente, um pico > 3dB em F indica ressonância
    fprintf('  O pico em F(s) sugere uma ressonância na resposta de malha fechada.\n');
end
if peakS_mag_dB > 3 % Geralmente, um pico > 3dB em S indica alta sensibilidade
    fprintf('  O pico em S(s) sugere alta sensibilidade a distúrbios/incertezas nessa frequência.\n');
end