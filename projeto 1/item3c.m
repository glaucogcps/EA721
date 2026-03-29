% Definir o valor de Kbc otimizado
Kbc = 0.1;

% Definir os valores de theta para análise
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

legendEntries = cell(1, 3*length(thetas));
plotHandles = zeros(1, 3*length(thetas));

for i=1:length(thetas)
    theta = thetas(i);
    % Simular o modelo com saturação
    sim('item3a_sat.slx');
    
    % Armazenar os resultados da simulação com saturação
    tempo_sat = teta_m.Time;
    saida_sat = teta_m.Data;
    
    % Plotar a saída com saturação (linha contínua)
    h1 = plot(tempo_sat, saida_sat, 'LineWidth', 1.5, 'Color', cores(i,:));
    plotHandles(3*i-2) = h1;
    legendEntries{3*i-2} = ['\theta = ' num2str(theta) ' rad (com saturação)'];
    
    % Simular o modelo sem saturação
    sim('item3a_semsat.slx');
    
    % Armazenar os resultados da simulação sem saturação
    tempo_semsat = teta_m.Time;
    saida_semsat = teta_m.Data;
    
    % Plotar a saída sem saturação (linha tracejada da mesma cor)
    h2 = plot(tempo_semsat, saida_semsat, '--', 'LineWidth', 1.5, 'Color', cores(i,:));
    plotHandles(3*i-1) = h2;
   legendEntries{3*i-1} = ['\theta = ' num2str(theta) ' rad (sem saturação)'];
    
    % 3. Simular o modelo com saturação e back-calculation (Kbc = 0.1)
    sim('item3b.slx');
    
    % Armazenar os resultados da simulação com back-calculation
    tempo_bc = teta_m.Time;
    saida_bc = teta_m.Data;
    
    % Plotar a saída com back-calculation (linha pontilhada)
    h3 = plot(tempo_bc, saida_bc, '-.', 'LineWidth', 1.5, 'Color', cores(i,:));
    plotHandles(3*i) = h3;
    legendEntries{3*i} = ['\theta = ' num2str(theta) ' rad (com back-calculation, K_{bc}=' num2str(Kbc) ')'];
    
    % Calcular métricas de desempenho para análise comparativa
    % Para o sistema com saturação sem back-calculation
    [~, idx_90_sat] = min(abs(saida_sat - 0.9*theta));
    tempo_subida_sat = tempo_sat(idx_90_sat);
    sobressinal_sat = (max(saida_sat) - theta) / theta * 100;
    if sobressinal_sat < 0
        sobressinal_sat = 0;
    end
    
    % Para o sistema sem saturação
    [~, idx_90_semsat] = min(abs(saida_semsat - 0.9*theta));
    tempo_subida_semsat = tempo_semsat(idx_90_semsat);
    sobressinal_semsat = (max(saida_semsat) - theta) / theta * 100;
    if sobressinal_semsat < 0
        sobressinal_semsat = 0;
    end
    
    % Para o sistema com back-calculation
    [~, idx_90_bc] = min(abs(saida_bc - 0.9*theta));
    tempo_subida_bc = tempo_bc(idx_90_bc);
    sobressinal_bc = (max(saida_bc) - theta) / theta * 100;
    if sobressinal_bc < 0
        sobressinal_bc = 0;
    end
    
    % Calcular tempo de acomodação (2%)
    idx_estavel_sat = find(abs(saida_sat - theta) <= 0.02*theta & tempo_sat > tempo_sat(idx_90_sat), 1, 'first');
    if ~isempty(idx_estavel_sat)
        tempo_acomodacao_sat = tempo_sat(idx_estavel_sat);
    else
        tempo_acomodacao_sat = NaN;
    end
    
    idx_estavel_semsat = find(abs(saida_semsat - theta) <= 0.02*theta & tempo_semsat > tempo_semsat(idx_90_semsat), 1, 'first');
    if ~isempty(idx_estavel_semsat)
        tempo_acomodacao_semsat = tempo_semsat(idx_estavel_semsat);
    else
        tempo_acomodacao_semsat = NaN;
    end
    
    idx_estavel_bc = find(abs(saida_bc - theta) <= 0.02*theta & tempo_bc > tempo_bc(idx_90_bc), 1, 'first');
    if ~isempty(idx_estavel_bc)
        tempo_acomodacao_bc = tempo_bc(idx_estavel_bc);
    else
        tempo_acomodacao_bc = NaN;
    end
    
    % Exibir métricas no console
    fprintf('Theta = %.1f°:\n', theta);
    fprintf('  Tempo de subida (s): Saturação = %.3f, Sem saturação = %.3f, Back-calculation = %.3f\n', ...
        tempo_subida_sat, tempo_subida_semsat, tempo_subida_bc);
    fprintf('  Sobressinal (%%): Saturação = %.2f, Sem saturação = %.2f, Back-calculation = %.2f\n', ...
        sobressinal_sat, sobressinal_semsat, sobressinal_bc);
    fprintf('  Tempo de acomodação (s): Saturação = %.3f, Sem saturação = %.3f, Back-calculation = %.3f\n\n', ...
        tempo_acomodacao_sat, tempo_acomodacao_semsat, tempo_acomodacao_bc);
end

% Configurar os rótulos dos eixos
xlabel('Tempo (s)', 'FontWeight', 'bold');
ylabel('Posição angular \theta_m (rad)', 'FontWeight', 'bold');
title(['Comparação das Respostas para Diferentes Valores de \theta com Back-Calculation (K_{bc} = ', num2str(Kbc), ')'], 'FontWeight', 'bold');

% Adicionar legenda com explicação clara
legend(plotHandles, legendEntries, 'Location', 'eastoutside', 'FontSize', 8);

% Melhorar a aparência geral
set(gca, 'FontSize', 10);
box on;

% Ajustar os limites dos eixos para melhor visualização
if max(thetas) > 5
    ylim([0, max(thetas)*1.2]);
else
    ylim([0, max(thetas)*1.5]);
end

