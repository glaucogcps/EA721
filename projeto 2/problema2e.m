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
Hx2_sym = m2*s^4 + (b2 + m2*b1/m1 + b1)*s^3 + (k2 + b1*b2/m1 + m2*k1/m1 + k1)*s^2 + (b1*k2/m1 + b2*k1/m1)*s + k1*k2/m1;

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

num_C = [tau, 1]; % Numerador: (tau*s + 1)
den_C = [alpha*tau, 1]; % Denominador: (alpha*tau*s + 1)

C = tf(num_C, den_C);

fprintf('\nControlador de Avanço C(s):\n');
disp(C);

% --- 5. Definir a nova função de malha aberta compensada L_nova(s) = k * C(s) * Gu(s) ---
L_nova = k * C * Gu;

fprintf('\nNova Função de Malha Aberta Compensada L_nova(s) = k * C(s) * Gu(s):\n');
disp(L_nova);

% --- 6. Validar o projeto com o comando margin ---
fprintf('\nValidando o projeto com o comando margin para L_nova(s)...\n');
figure;
margin(L_nova);
grid on;
title('Diagrama de Bode de L_{nova}(s) = k \cdot C(s) \cdot G_u(s)');

% Exibir as margens e frequências de cruzamento no Command Window
[Gm_nova, Pm_nova, Wcg_nova, Wcp_nova] = margin(L_nova);

fprintf('\n--- Resultados da Validação (margin) para L_nova(s) ---\n');
fprintf('Margem de Ganho (Gm): %.2f dB\n', Gm_nova);
fprintf('Margem de Fase (Pm): %.2f graus\n', Pm_nova);
fprintf('Frequência de Cruzamento de Ganho (Wcg): %.2f rad/s\n', Wcg_nova);
fprintf('Frequência de Cruzamento de Fase (Wcp): %.2f rad/s\n', Wcp_nova);

% Análise da validação
fprintf('\n--- Análise da Validação ---\n');
if Pm_nova > 0 && Gm_nova > 0
    fprintf('O sistema compensado (L_nova) é ESTÁVEL, pois ambas as margens (Pm e Gm) são positivas.\n');
else
    fprintf('ATENÇÃO: O sistema compensado (L_nova) é INSTÁVEL, pois uma ou ambas as margens são negativas.\n');
end

% O controlador de avanço tem como objetivo principal aumentar a margem de fase.
% Verifique se a Pm_nova é significativamente maior que a Pm de k*Gu (que era provavelmente negativa).
fprintf('O controlador de avanço C(s) foi projetado para aumentar a margem de fase.\n');
fprintf('Observe a Margem de Fase (Pm) obtida e compare-a com a de k*Gu (se disponível).\n');