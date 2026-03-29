% Definir o valor de referência para análise
theta_ref = 5;

% Definir valores de Kbc para análise
Kbc_valores = linspace(1, 10, 10);

% Configurar a figura
figure;
hold on;
grid on;

% Definir cores para melhor visualização
cores = jet(length(Kbc_valores));
legendEntries = cell(length(Kbc_valores) + 2, 1); % +2 para as curvas de referência
plotHandles = zeros(length(Kbc_valores) + 2, 1);

% Primeiro, simular e plotar os casos de referência do item anterior (sem saturação e com saturação sem back-calculation)
% Caso 1: Sem saturação (item3a_semsat.slx)
theta = theta_ref;
sim('item3a_semsat.slx');
tempo_semsat = teta_m.Time;
saida_semsat = teta_m.Data;
h1 = plot(tempo_semsat, saida_semsat, 'k--', 'LineWidth', 2);
plotHandles(1) = h1;
legendEntries{1} = 'Sem saturação (referência)';

% Caso 2: Com saturação sem back-calculation (item3a_sat.slx)
sim('item3a_sat.slx');
tempo_sat = teta_m.Time;
saida_sat = teta_m.Data;
h2 = plot(tempo_sat, saida_sat, 'k-', 'LineWidth', 2);
plotHandles(2) = h2;
legendEntries{2} = 'Com saturação sem back-calculation';

% Agora, simular para diferentes valores de Kbc
for i = 1:length(Kbc_valores)
    Kbc = 1 / Kbc_valores(i);
   
    % Simular o modelo com back-calculation
    sim('item3b.slx');
    
    % Armazenar os resultados
    tempo_bc = teta_m.Time;
    saida_bc = teta_m.Data;
    
    % Plotar a resposta com uma cor específica
    h = plot(tempo_bc, saida_bc, 'LineWidth', 1.5, 'Color', cores(i,:));
    plotHandles(i+2) = h;
    legendEntries{i+2} = ['K_{bc} = ', num2str(Kbc, '%.1f')];
    
    % Calcular métricas de desempenho
    [~, idx_90] = min(abs(saida_bc - 0.9*theta_ref));
    tempo_subida = tempo_bc(idx_90);
    
    % Calcular sobressinal
    sobressinal = (max(saida_bc) - theta_ref) / theta_ref * 100;
    if sobressinal < 0
        sobressinal = 0;
    end
    
    % Calcular tempo de acomodação (2%)
    idx_estavel = find(abs(saida_bc - theta_ref) <= 0.02*theta_ref & tempo_bc > tempo_bc(idx_90), 1, 'first');
    if ~isempty(idx_estavel)
        tempo_acomodacao = tempo_bc(idx_estavel);
    else
        tempo_acomodacao = NaN;
    end
    
    % Armazenar métricas para análise posterior
    metricas(i,:) = [Kbc, tempo_subida, sobressinal, tempo_acomodacao];
    
    fprintf('Kbc = %.1f: Tempo de subida = %.3f s, Sobressinal = %.2f%%, Tempo de acomodação = %.3f s\n', ...
        Kbc, tempo_subida, sobressinal, tempo_acomodacao);
end

% Configurar os rótulos dos eixos
xlabel('Tempo (s)', 'FontWeight', 'bold');
ylabel('Posição angular \theta_m (rad)', 'FontWeight', 'bold');
title(['Efeito do Ganho de Back-Calculation (K_{bc}) na Resposta do Sistema - \theta = ', num2str(theta_ref), ' rad'], 'FontWeight', 'bold');

% Adicionar legenda com explicação clara
legend(plotHandles, legendEntries, 'Location', 'eastoutside', 'FontSize', 9);

% Adicionar texto explicativo sobre o back-calculation
%annotation('textbox', [0.15, 0.15, 0.3, 0.15], 'String', ...
 %   {'Efeito do Back-Calculation:', ...
  %   '- Reduz o efeito windup do integrador', ...
  %   '- Valores maiores de K_{bc} aceleram a recuperação', ...
   %  '- Valores muito altos podem causar oscilações'}, ...
    %'EdgeColor', 'k', 'BackgroundColor', [0.95, 0.95, 0.95, 0.7], ...
    %'FitBoxToText', 'on');

% Melhorar a aparência geral
set(gca, 'FontSize', 10);
box on;

% Ajustar os limites dos eixos para melhor visualização
ylim([0, theta_ref*1.5]);
xlim([0, max(tempo_bc)]);

% Criar uma segunda figura para análise das métricas
figure;

% Subplot para tempo de subida
subplot(3,1,1);
plot(Kbc_valores, metricas(:,2), 'o-', 'LineWidth', 1.5, 'MarkerFaceColor', 'auto');
grid on;
xlabel('Ganho de Back-Calculation (K_{bc})', 'FontWeight', 'bold');
ylabel('Tempo de Subida (s)', 'FontWeight', 'bold');
title('Efeito do K_{bc} no Tempo de Subida', 'FontWeight', 'bold');

% Subplot para sobressinal
subplot(3,1,2);
plot(Kbc_valores, metricas(:,3), 'o-', 'LineWidth', 1.5, 'MarkerFaceColor', 'auto');
grid on;
xlabel('Ganho de Back-Calculation (K_{bc})', 'FontWeight', 'bold');
ylabel('Sobressinal (%)', 'FontWeight', 'bold');
title('Efeito do K_{bc} no Sobressinal', 'FontWeight', 'bold');

% Subplot para tempo de acomodação
subplot(3,1,3);
plot(Kbc_valores, metricas(:,4), 'o-', 'LineWidth', 1.5, 'MarkerFaceColor', 'auto');
grid on;
xlabel('Ganho de Back-Calculation (K_{bc})', 'FontWeight', 'bold');
ylabel('Tempo de Acomodação (s)', 'FontWeight', 'bold');
title('Efeito do K_{bc} no Tempo de Acomodação', 'FontWeight', 'bold');

% Ajustar layout
set(gcf, 'Position', [100, 100, 800, 600]);

% Criar tabela com os resultados
tabelaResultados = array2table(metricas, 'VariableNames', {'Kbc', 'TempoSubida', 'Sobressinal', 'TempoAcomodacao'});

% Exibir tabela no console
disp('Tabela de Resultados:');
disp(tabelaResultados);

% Encontrar o valor ótimo de Kbc (menor tempo de acomodação com sobressinal aceitável)
idx_validos = ~isnan(metricas(:,4)) & metricas(:,3) < 10; % Sobressinal menor que 10%
if any(idx_validos)
    [~, idx_otimo] = min(metricas(idx_validos,4));
    idx_otimos = find(idx_validos);
    Kbc_otimo = metricas(idx_otimos(idx_otimo),1);
    
    fprintf('\nValor ótimo de Kbc = %.1f (menor tempo de acomodação com sobressinal < 10%%)\n', Kbc_otimo);
    fprintf('Tempo de subida = %.3f s, Sobressinal = %.2f%%, Tempo de acomodação = %.3f s\n', ...
        metricas(idx_otimos(idx_otimo),2), metricas(idx_otimos(idx_otimo),3), metricas(idx_otimos(idx_otimo),4));
else
    fprintf('\nNenhum valor de Kbc atende aos critérios de otimização.\n');
end