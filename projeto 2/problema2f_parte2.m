% Limpa o workspace, a janela de comando e fecha todas as figuras
clear; clc; 

% --- 1. Definir as variáveis simbólicas e parâmetros do sistema ---
syms s; % Variável simbólica para a frequência complexa 's'

m1 = 2500; % kg
m2 = 320; % kg
k1 = 80000; % N/m 
k2 = 500000; % N/m
b1 = 350; % Ns/m
b2 = 15020; % Ns/m

% --- 2. Calcular expressões simbólicas para termos comuns (polinômios) ---
% Denominador comum para Gu e Gw
Hx2_sym = m2*s^4 + (b2 + m2*b1/m1)*s^3 + (k2 + b1*b2/m1 + m2*k1/m1 + k1)*s^2 + (b1*k2/m1 + b2*k1/m1)*s + k1*k2/m1;
% Numerador de um dos termos de Gw
Hw2_sym = (b2*s^3) + (k2 + b1*b2/m1+ b1)*s^2 + (b1*k2/m1 + b2*k1/m1)*s + k1*k2/m1;

% --- 3. Calcular a expressão simbólica para Gu(s) (da suspensão) ---
Hx1_sym_num = (m2*s^2 + b2*s + k2);
Gu_sym = Hx1_sym_num/(m1*Hx2_sym) + s^2/Hx2_sym;
Gu_sym = simplify(Gu_sym); % Simplifica a expressão simbólica

% --- 4. Calcular a expressão simbólica para Gw(s) (da perturbação) ---
Hw1_term1_sym = (b2*s + k2)/(m1*s^2);
Hw1_term2_sym_num = (m2*s^2 + b2*s + k2) * Hw2_sym;
Hw1_term2_sym_den = m1*s^2 * Hx2_sym;
Hw1_term2_sym = Hw1_term2_sym_num / Hw1_term2_sym_den;
Hw1_sym = Hw1_term1_sym - Hw1_term2_sym;
Hw1_sym = simplify(Hw1_sym); % Simplifica a expressão simbólica

Gw_sym = Hw1_sym - Hw2_sym/Hx2_sym;
Gw_sym = simplify(Gw_sym); % Simplifica a expressão simbólica

% --- 5. Converter expressões simbólicas para objetos tf (função de transferência) ---
% Para Gu(s)
[numGu_sym, denGu_sym] = numden(Gu_sym);
numGu_coeffs = double(fliplr(coeffs(numGu_sym, s)));
denGu_coeffs = double(fliplr(coeffs(denGu_sym, s)));
Gu = tf(numGu_coeffs, denGu_coeffs);

% Para Gw(s)
[numGw_sym, denGw_sym] = numden(Gw_sym);
numGw_coeffs = double(fliplr(coeffs(numGw_sym, s)));
denGw_coeffs = double(fliplr(coeffs(denGw_sym, s)));
Gw = tf(numGw_coeffs, denGw_coeffs);

fprintf('Função de Transferência Gu(s):\n');
disp(Gu);
fprintf('Função de Transferência Gw(s):\n');
disp(Gw);

% --- 6. Definir o ganho k e o controlador de avanço C(s) (dos itens anteriores) ---
k_dB = 160; 
k = 10^(k_dB / 20);

fprintf('Ganho k utilizado: %.4e\n', k);

% --- 4. Implementar o controlador de avanço C(s) ---
tau = 0.0023;
alpha = 0.2596;
num_C = [tau, 1]; 
den_C = [alpha*tau, 1]; 
C = tf(num_C, den_C);

fprintf('\nGanho k utilizado: %.4e\n', k);
fprintf('Controlador de Avanço C(s):\n');
disp(C);

% --- 7. Calcular a função de malha aberta compensada L_nova(s) = k * C(s) * Gu(s) ---
L_nova = k * C * Gu;

fprintf('\nFunção de Malha Aberta Compensada L_nova(s) = k * C(s) * Gu(s):\n');
disp(L_nova);

% --- 8. Calcular F(s) (Função de Sensibilidade Complementar) ---
% F(s) = L_nova(s) / (1 + L_nova(s))
F = L_nova / (1 + L_nova);

% --- 9. Calcular S(s) (Função de Sensibilidade) ---
% S(s) = 1 / (1 + L_nova(s))
S = 1 / (1 + L_nova);

% --- 10. Calcular S(s) * Gw(s) ---
% Esta função representa a transmissão de distúrbios na entrada da planta para a saída
SGw = S * Gw;

% --- 11. Plotar os Diagramas de Bode ---

% Diagrama de Bode para F(s)
figure;
bode(F);
grid on;
title('Diagrama de Bode da Função de Sensibilidade Complementar F(s)');

% Diagrama de Bode para S(s)
figure;
bode(S);
grid on;
title('Diagrama de Bode da Função de Sensibilidade S(s)');

% Diagrama de Bode para S(s) * Gw(s)
figure;
margin(SGw);
grid on;
title('Diagrama de Bode da Função S(s) * G_w(s)');

fprintf('\nOs diagramas de Bode para F(s), S(s) e S(s)*Gw(s) foram plotados.\n');