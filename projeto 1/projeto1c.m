

k_values = 1:0.2:2;


figure;
hold on;
colors = lines(length(k_values)); 

for i = 1:length(k_values)
    k = k_values(i); 


    sim('Q1c.mdl');


    t = tout;
    y = simout(:,1);


    plot(t, y, 'DisplayName', sprintf('k = %0.1f', k), 'Color', colors(i,:));
    xlim([0 10]);      
    ylim([-10 10]);
end


title('Respostas do sistema para diferentes valores de k');
xlabel('Tempo (s)');
ylabel('Saída do sistema');
legend show;
grid on;
hold off;
