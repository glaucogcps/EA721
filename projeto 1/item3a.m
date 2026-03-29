thetas = [1, 2, 5, 10];

% Definir cores para cada valor de theta
cores = [
    0, 0.4470, 0.7410;    % azul
    0.8500, 0.3250, 0.0980; % laranja
    0.9290, 0.6940, 0.1250; % amarelo
    0.4940, 0.1840, 0.5560  % roxo
];

figure;
hold on;
grid on;

legendEntries = cell(1, 2*length(thetas));
plotHandles = zeros(1, 2*length(thetas));

for i=1:length(thetas)
    theta = thetas(i);
    
    % Simular o modelo com saturação
    sim('item3a_sat.slx');
    
    % Armazenar os resultados da simulação com saturação
    tempo_sat = teta_m.Time;
    saida_sat = teta_m.Data;
    
    % Plotar a saída com saturação (linha contínua)
    h1 = plot(tempo_sat, saida_sat, 'LineWidth', 1.5, 'Color', cores(i,:));
    plotHandles(2*i-1) = h1;
    legendEntries{2*i-1} = ['\theta = ' num2str(theta) ' rad (com saturação)'];
    
    % Simular o modelo sem saturação
    sim('item3a_semsat.slx');
    
    % Armazenar os resultados da simulação sem saturação
    tempo_semsat = teta_m.Time;
    saida_semsat = teta_m.Data;
    
    % Plotar a saída sem saturação (linha tracejada da mesma cor)
    h2 = plot(tempo_semsat, saida_semsat, '--', 'LineWidth', 1.5, 'Color', cores(i,:));
    plotHandles(2*i) = h2;
    legendEntries{2*i} = ['\theta = ' num2str(theta) ' rad (sem saturação)'];
end

% Configurar os rótulos dos eixos
xlabel('Tempo (s)', 'FontWeight', 'bold');
ylabel('Posição angular \theta_m (rad)', 'FontWeight', 'bold');
title('Comparação das Respostas com e sem Saturação para Diferentes Referências', 'FontWeight', 'bold');

% Adicionar legenda com explicação clara
legend(plotHandles, legendEntries, 'Location', 'eastoutside', 'FontSize', 9);

% Ajustar os limites dos eixos para melhor visualização
if max(thetas) > 5
    ylim([0, max(thetas)*1.3]);
else
    ylim([0, max(thetas)*2.1]);
end

% Calcular e mostrar métricas de desempenho para cada caso
fprintf('Análise de Desempenho:\n');
fprintf('%-10s %-20s %-20s %-20s %-20s\n', 'Theta', 'Tempo Subida (sat)', 'Tempo Subida (sem sat)', 'Sobressinal (sat) %', 'Sobressinal (sem sat) %');
fprintf('%-10s %-20s %-20s %-20s %-20s\n', '-----', '----------------', '------------------', '----------------', '------------------');

for i=1:length(thetas)
    theta = thetas(i);
    
    % Simular com saturação
    sim('item3a_sat.slx');
    tempo_sat = teta_m.Time;
    saida_sat = teta_m.Data;
    
    % Calcular métricas com saturação
    [~, idx_90_sat] = min(abs(saida_sat - 0.9*theta));
    tempo_subida_sat = tempo_sat(idx_90_sat);
    sobressinal_sat = (max(saida_sat) - theta) / theta * 100;
    if sobressinal_sat < 0
        sobressinal_sat = 0;
    end
    
    % Simular sem saturação
    sim('item3a_semsat.slx');
    tempo_semsat = teta_m.Time;
    saida_semsat = teta_m.Data;
    
    % Calcular métricas sem saturação
    [~, idx_90_semsat] = min(abs(saida_semsat - 0.9*theta));
    tempo_subida_semsat = tempo_semsat(idx_90_semsat);
    sobressinal_semsat = (max(saida_semsat) - theta) / theta * 100;
    if sobressinal_semsat < 0
        sobressinal_semsat = 0;
    end
    
    fprintf('%-10.1f %-20.4f %-20.4f %-20.4f %-20.4f\n', theta, tempo_subida_sat, tempo_subida_semsat, sobressinal_sat, sobressinal_semsat);
end