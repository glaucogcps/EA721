

ki_values = 0.1:0.2:1.2;


figure;
hold on;
colors = lines(length(ki_values)); 

for i = 1:length(ki_values)
    k_i = ki_values(i);  


    simOut = sim('projetod');


    t = tout;
    y = simout(:,1);


    plot(t, y, 'DisplayName', sprintf('ki = %0.1f', k_i), 'Color', colors(i,:));
end


title('Respostas do sistema para diferentes valores de ki');
xlabel('Tempo (s)');
ylabel('Saída do sistema');
legend show;
grid on;
hold off;
