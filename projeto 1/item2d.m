% Definir os parâmetros do controlador
k = 6.21;
m = 1.66;
ki = 24;

% Configurar a figura
figure;
hold on;
grid on;

% Definir o tempo de simulação
tempo_simulacao = 10; % segundos

% Definir o momento da perturbação
tempo_perturbacao = 5; % segundos

% Simular o primeiro modelo (item2a.slx)
sim('item2a.slx');
% Armazenar os resultados do primeiro modelo
tempo_a = simout.Time;
saida_a = simout.Data;

% Simular o segundo modelo (item2c.slx)
sim('item2c.slx');
% Armazenar os resultados do segundo modelo
tempo_c = simout.Time;
saida_c = simout.Data;

% Plotar os resultados
% Modelo item2a em linha tracejada
plot(tempo_a, saida_a, '--', 'LineWidth', 2, 'Color', [0, 0.4470, 0.7410], 'DisplayName', 'Modelo sem compensador integral');

% Modelo item2c em linha cheia
plot(tempo_c, saida_c, '-', 'LineWidth', 1.5, 'Color', [0.8500, 0.3250, 0.0980], 'DisplayName', 'Modelo com compensador integral');

% Destacar o momento da perturbação com uma linha vertical
linha_perturbacao = line([tempo_perturbacao, tempo_perturbacao], ylim, 'LineWidth', 0.5, 'Color', 'r', 'LineStyle', '-.', 'DisplayName', 'Momento da perturbação');

% Configurar os rótulos dos eixos
xlabel('Tempo (s)', 'FontWeight', 'bold');
ylabel('Velocidade angular (rad/s)', 'FontWeight', 'bold');
title(['Comparação de Respostas com e sem Compensador Integral (k = ', num2str(k), ', ki = ', num2str(ki), ')'], 'FontWeight', 'bold');

% Adicionar legenda
legend('Location', 'best');


% Melhorar a aparência geral
set(gca, 'FontSize', 10);
box on;

% Calcular e mostrar o erro em regime permanente para ambos os modelos
erro_regime_a = abs(1 - saida_a(end));
erro_regime_c = abs(1 - saida_c(end));

% Adicionar informações sobre o erro em regime permanente
fprintf('Erro em regime permanente (sem compensador integral): %.6f\n', erro_regime_a);
fprintf('Erro em regime permanente (com compensador integral): %.6f\n', erro_regime_c);

% Adicionar anotação com os erros em regime permanente
annotation('textbox', [0.15, 0.7, 0.3, 0.1], 'String', ...
    {['Erro em regime (sem comp.): ', num2str(erro_regime_a, '%.6f')], ...
     ['Erro em regime (com comp.): ', num2str(erro_regime_c, '%.6f')]}, ...
    'EdgeColor', 'none', 'BackgroundColor', [0.9, 0.9, 0.9, 0.7], ...
    'FitBoxToText', 'on');

% Ajustar os limites dos eixos para melhor visualização
xlim([0, tempo_simulacao]);

