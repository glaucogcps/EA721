
s = tf('s'); 
G = tf(5, [0.1 1.1 1], 'InputDelay', 0.2);
amplitudes = 0.1:0.05:1.0;
cores = jet(length(amplitudes));
figure;
hold on;
grid on;

for i = 1:length(amplitudes)
    A = amplitudes(i);      
    t = 0:0.01:10;           
    u = A * ones(size(t));   
    
    y = lsim(G, u, t);      
    plot(t, y, 'Color', cores(i,:), 'LineWidth', 1.5, 'DisplayName', sprintf('Degrau %.2f', A));
end

title('Resposta do sistema a degraus de diferentes amplitudes');
xlabel('Tempo (s)');
ylabel('Saída');
legend show;