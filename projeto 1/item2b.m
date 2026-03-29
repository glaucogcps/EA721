% Definir o vetor de ganhos
ks = linspace(1, 1.7, 20);

% Configurar a figura
figure;
hold on;
grid on;

% Definir cores para melhor visualização

legendEntries = cell(1, length(ks));

k = 6.21;
% Executar simulações para cada valor de k
for i=1:length(ks)
    %k = ks(i);
    m = ks(i);
    
    % Simular o modelo
    sim('item2a.slx');
    
    % Plotar com cor específica
    plot(simout.Time, simout.Data);
    
    % Criar entrada para a legenda
    legendEntries{i} = ['m = ', num2str(m, '%.2f')];
    
    % Imprimir o valor de m e o valor final da saída va
    valorFinal = va.Data(end);
    fprintf('m = %.4f, Valor final de va = %.4f rad/s\n', m, valorFinal);
    
    % Alternativa: imprimir o valor máximo de va
    valorMaximo = max(simout.Data);
    fprintf('m = %.4f, Valor máximo de va = %.4f rad/s\n', m, valorMaximo);
    
    % Alternativa: imprimir o valor de va em um tempo específico (ex: t=2s)
    % Encontrar o índice mais próximo de t=2s
    [~, idx] = min(abs(simout.Time - 2));
    valorEm2s = simout.Data(idx);
    fprintf('m = %.4f, Valor de va em t=2s = %.4f rad/s\n\n', m, valorEm2s);
end

% Configurar os rótulos dos eixos
xlabel('Tempo (s)', 'FontWeight', 'bold');
ylabel('Velocidade angular (rad/s)', 'FontWeight', 'bold');
title('Resposta do Sistema para Diferentes Valores de m', 'FontWeight', 'bold');

% Adicionar legenda em um quadro separado
legend(legendEntries, 'Location', 'eastoutside', 'FontSize', 8);

% Ajustar limites do eixo x para garantir que mostre apenas até 5 segundos
xlim([0 5]);

