% Definir o vetor de ganhos
ks = linspace(1, 30, 30);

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
    ki = ks(i);
    
    % Simular o modelo
    sim('item2c.slx');
    
    % Plotar com cor específica
    plot(simout.Time, simout.Data);
    
    % Criar entrada para a legenda
    legendEntries{i} = ['ki = ', num2str(ki, '%.2f')];
    
    % Imprimir o valor de m e o valor final da saída va
    valorFinal = va.Data(end);
    fprintf('ki = %.4f, Valor final de va = %.4f rad/s\n', ki, valorFinal);
    
end

% Configurar os rótulos dos eixos
xlabel('Tempo (s)', 'FontWeight', 'bold');
ylabel('Velocidade angular (rad/s)', 'FontWeight', 'bold');
title('Resposta do Sistema para Diferentes Valores de ki', 'FontWeight', 'bold');

% Adicionar legenda em um quadro separado
legend(legendEntries, 'Location', 'eastoutside', 'FontSize', 8);

% Ajustar limites do eixo x para garantir que mostre apenas até 5 segundos
xlim([0 5]);

