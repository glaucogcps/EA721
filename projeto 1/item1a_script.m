finais = 0:0.1:1;
figure;
hold on;
legend_entries = cell(1, length(finais));
for i = 1:length(finais)
    final = finais(i);
    sim('item1a.slx');
    plot(simout);
    legend_entries{i} = sprintf('Valor final da entrada = %.1f', final);
end
legend(legend_entries);
xlabel ('Tempo (s)');
ylabel('Resposta');
grid on;
hold off;

