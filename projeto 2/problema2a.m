% Limpa o workspace e a janela de comando
clear; clc;

% Define as variáveis simbólicas
syms s t;

% Parâmetros do sistema
m1 = 2500; % kg
m2 = 320; % kg
k1 = 80000; % N/m 
k2 = 500000; % N/m
b1 = 350; % Ns/m
b2 = 15020; % Ns/m

% Parcelas de X2(s)
% Hw2 e Hx2 são polinômios que provavelmente representam partes do numerador e denominador
% de funções de transferência do sistema.
Hw2 = (b2*s^3) + (k2 + b1*b2/m1)*s^2 + (b1*k2/m1 + b2*k1/m1)*s + k1*k2/m1;
Hx2 = m2*s^4 + (b2 + m2*b1/m1 + b1)*s^3 + (k2 + b1*b2/m1 + m2*k1/m1 + k1)*s^2 + (b1*k2/m1 + b2*k1/m1)*s + k1*k2/m1;

% Parcelas de X1(s)
% Hw1 e Hx1 são combinações de termos que levam às funções de transferência finais.
Hw1 = (b2*s + k2)/(m1*s^2) - (m2*s^2 + b2*s + k2)*Hw2/(m1*(s^2)*Hx2);
Hx1 = (m2*s^2 + b2*s + k2)/(m1*Hx2);

% Definição das funções de transferência Gu e Gw
% Assumindo que Gu e Gw são as funções de transferência finais que você deseja obter.
Gu = Hx1 + s^2/Hx2;
Gw = Hw1 - Hw2/Hx2;

% --- Impressão dos coeficientes no terminal com notação científica ---

fprintf('--------------------------------------------------\n');
fprintf('Análise dos Coeficientes da Função de Transferência Gu(s)\n');
fprintf('--------------------------------------------------\n');

% Obtém o numerador e o denominador de Gu(s) como polinômios
% A função numden simplifica a expressão para uma única fração P(s)/Q(s)
[numGu, denGu] = numden(Gu);

% Extrai os coeficientes do numerador e denominador
% A função coeffs retorna os coeficientes em ordem crescente de potências de s
% (ou seja, do termo constante para o termo de maior grau)
coeffsNumGu = coeffs(numGu, s);
coeffsDenGu = coeffs(denGu, s);

fprintf('Coeficientes do Numerador de Gu(s) (do menor para o maior grau de s):\n');
for i = 1:length(coeffsNumGu)
    fprintf('  s^%d: %.4e\n', i-1, coeffsNumGu(i));
end

fprintf('\nCoeficientes do Denominador de Gu(s) (do menor para o maior grau de s):\n');
for i = 1:length(coeffsDenGu)
    fprintf('  s^%d: %.4e\n', i-1, coeffsDenGu(i));
end

fprintf('\n--------------------------------------------------\n');
fprintf('Análise dos Coeficientes da Função de Transferência Gw(s)\n');
fprintf('--------------------------------------------------\n');

% Obtém o numerador e o denominador de Gw(s) como polinômios
[numGw, denGw] = numden(Gw);

% Extrai os coeficientes do numerador e denominador
coeffsNumGw = coeffs(numGw, s);
coeffsDenGw = coeffs(denGw, s);

fprintf('Coeficientes do Numerador de Gw(s) (do menor para o maior grau de s):\n');
for i = 1:length(coeffsNumGw)
    fprintf('  s^%d: %.4e\n', i-1, coeffsNumGw(i));
end

fprintf('\nCoeficientes do Denominador de Gw(s) (do menor para o maior grau de s):\n');
for i = 1:length(coeffsDenGw)
    fprintf('  s^%d: %.4e\n', i-1, coeffsDenGw(i));
end

fprintf('\n--------------------------------------------------\n');
fprintf('Fim da Análise dos Coeficientes.\n');
fprintf('--------------------------------------------------\n');

% --- Conversão para objetos de Função de Transferência (tf) ---

% Para Gu(s)
[numGu_sym, denGu_sym] = numden(Gu); % Obtém numerador e denominador simbólicos
% Extrai os coeficientes e os converte para double, invertendo a ordem
% (coeffs retorna do menor para o maior grau, tf espera do maior para o menor)
numGu_coeffs = double(fliplr(coeffs(numGu_sym, s)));
denGu_coeffs = double(fliplr(coeffs(denGu_sym, s)));

% Cria o objeto de função de transferência para Gu
Gu_tf = tf(numGu_coeffs, denGu_coeffs);

% Para Gw(s)
[numGw_sym, denGw_sym] = numden(Gw); % Obtém numerador e denominador simbólicos
% Extrai os coeficientes e os converte para double, invertendo a ordem
numGw_coeffs = double(fliplr(coeffs(numGw_sym, s)));
denGw_coeffs = double(fliplr(coeffs(denGw_sym, s)));

% Cria o objeto de função de transferência para Gw
Gw_tf = tf(numGw_coeffs, denGw_coeffs);

% --- Plotagem dos Diagramas de Bode ---

% Diagrama de Bode para Gu(s)
figure; % Abre uma nova figura
margin(Gu_tf);
grid on; % Adiciona grade ao gráfico
title('Diagrama de Bode para G_u(s)'); % Título do gráfico

% Diagrama de Bode para Gw(s)
figure; % Abre uma nova figura
margin(Gw_tf);
grid on; % Adiciona grade ao gráfico
title('Diagrama de Bode para G_w(s)'); % Título do gráfico
