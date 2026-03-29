% Limpa o workspace, a janela de comando e fecha todas as figuras
clear; clc; close all;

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
Hw2_sym = (b2*s^3) + (k2 + b2*b1/m1 + b1)*s^2 + (b1*k2/m1 + b2*k1/m1)*s + k1*k2/m1;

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

% --- 7. Calcular a função de malha aberta compensada L_nova(s) = k * C(s) * Gu(s) ---
L_nova = k * C * Gu;

% --- 8. Calcular S(s) (Função de Sensibilidade) ---
S = 1 / (1 + L_nova);

% --- 9. Calcular S(s) * Gw(s) (Transmissão de distúrbios na suspensão compensada) ---
SGw = S * Gw;

fprintf('Função de Transferência da Suspensão Não Compensada (Gw):\n');
disp(Gw);
fprintf('Função de Transferência da Suspensão Compensada (S*Gw):\n');
disp(SGw);

% --- 10. Simulações de Resposta ---

% Parâmetros de tempo para simulações
t_step_pulse = 0:0.001:10; % 2 segundos de simulação
t_sinusoidal = 0:0.01:10; % 0.5 segundos para ver múltiplos ciclos

% --- 10.1 Resposta a Perturbação do Tipo Degrau ---
figure;
% Obter os dados da resposta ao degrau
[y_gw_step, t_out_gw_step] = step(Gw, t_step_pulse);
[y_sgw_step, t_out_sgw_step] = step(SGw, t_step_pulse);

% Plotar usando plotyy
[ax, h1, h2] = plotyy(t_out_gw_step, y_gw_step, t_out_sgw_step, y_sgw_step);
title('Resposta a Perturbação do Tipo Degrau');
xlabel(ax(1), 'Tempo (s)');
set(get(ax(1),'Ylabel'),'String','Saída Não Compensada');
set(get(ax(2),'Ylabel'),'String','Saída Compensada');
set(h1, 'LineStyle', '-', 'Color', 'b', 'DisplayName', 'Não Compensada (Gw)');
set(h2, 'LineStyle', '-', 'Color', 'r', 'DisplayName', 'Compensada (S*Gw)');
grid on;
legend([h1; h2], {'Não Compensada (Gw)', 'Compensada (S*Gw)'}, 'Location', 'best');


% --- 10.2 Resposta a Perturbação do Tipo Pulso ---
figure;
pulse_duration = 0.05; % Duração do pulso em segundos
pulse_amplitude = 1; % Amplitude do pulso
pulse_input = (t_step_pulse >= 0 & t_step_pulse <= pulse_duration) * pulse_amplitude;

% Obter os dados da resposta ao pulso
[y_gw_pulse, t_gw_pulse] = lsim(Gw, pulse_input, t_step_pulse);
[y_sgw_pulse, t_sgw_pulse] = lsim(SGw, pulse_input, t_step_pulse);

% Plotar usando plotyy
[ax, h1, h2] = plotyy(t_gw_pulse, y_gw_pulse, t_sgw_pulse, y_sgw_pulse);
title('Resposta a Perturbação do Tipo Pulso');
xlabel(ax(1), 'Tempo (s)');
set(get(ax(1),'Ylabel'),'String','Saída Não Compensada');
set(get(ax(2),'Ylabel'),'String','Saída Compensada');
set(h1, 'LineStyle', '-', 'Color', 'b', 'DisplayName', 'Não Compensada (Gw)');
set(h2, 'LineStyle', '-', 'Color', 'r', 'DisplayName', 'Compensada (S*Gw)');
grid on;
legend([h1; h2], {'Não Compensada (Gw)', 'Compensada (S*Gw)'}, 'Location', 'best');


% --- 10.3 Resposta a Perturbações Senoidais (Pior Caso) ---
% Pior caso para o sistema não compensado: w = 5.26 rad/s
w_uncompensated_worst = 5.26;
input_uncompensated = sin(w_uncompensated_worst * t_sinusoidal);
[y_uncompensated_sin, t_uncompensated_sin] = lsim(Gw, input_uncompensated, t_sinusoidal);

% Pior caso para o sistema compensado: w = 927 rad/s
w_compensated_worst = 797;
input_compensated = sin(w_compensated_worst * t_sinusoidal);
[y_compensated_sin, t_compensated_sin] = lsim(SGw, input_compensated, t_sinusoidal);

% Plotar usando plotyy
figure;
[ax, h1, h2] = plotyy(t_sinusoidal, y_uncompensated_sin, t_sinusoidal, y_compensated_sin);
title(sprintf('Resposta Senoidal (Pior Caso) - Não Compensada (%.2f rad/s) vs Compensada (%.2f rad/s)', w_uncompensated_worst, w_compensated_worst));
xlabel(ax(1), 'Tempo (s)');
set(get(ax(1),'Ylabel'),'String','Saída Não Compensada');
set(get(ax(2),'Ylabel'),'String','Saída Compensada');
set(h1, 'LineStyle', '-', 'Color', 'black', 'DisplayName', 'Não Compensada (Gw)');
set(h2, 'LineStyle', '--', 'Color', 'yellow', 'DisplayName', 'Compensada (S*Gw)');
grid on;
legend([h1; h2], {'Não Compensada (Gw)', 'Compensada (S*Gw)'}, 'Location', 'best');

fprintf('\nAs simulações foram realizadas e os gráficos foram plotados usando plotyy.\n');