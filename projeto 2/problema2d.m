% Assumindo que Gu já foi definida como um objeto tf no script anterior
Gu = tf(numGu_coeffs, denGu_coeffs);

k = 10^(160/20); % Calcula o valor de k

L = k * Gu; % Define a função de malha aberta compensada

% Valida com o comando margin
margin(L);