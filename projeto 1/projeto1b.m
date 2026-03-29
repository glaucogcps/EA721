sim('Q1a.mdl');
plot (tout,simout, 'DisplayName', 'simout', 'YDataSource', 'simout');
figure(gcf)
xlim([0 10]);      
ylim([0 5]);
title('Resposta do sistema a referência r(t)=3u(t) com o controlador on/off');
xlabel('Tempo (s)');
ylabel('Saída');
valor_final = simout(end, 1);
referencia = 3;

fprintf('erro de regime: %.5f\n', referencia-valor_final);

t = tout;
y = simout(:,1);


y_final = y(end);


y_10 = 0.1 * y_final;
y_90 = 0.9 * y_final;


idx_10 = find(y >= y_10, 1, 'first');
idx_90 = find(y >= y_90, 1, 'first');

if isempty(idx_10) || isempty(idx_90)
    error('Não foi possível encontrar os pontos de 10%% ou 90%% da resposta.');
end


t10 = t(idx_10);
t90 = t(idx_90);

tempo_subida = t90 - t10;

fprintf('Tempo de subida (10%% a 90%% do valor final): %.4f s\n', tempo_subida);

tolerancia = 0.02 * abs(y_final);

dt = t(2) - t(1);                   
janela_estabilidade = round(0.5 / dt); 


Ts = NaN;
for i = 1:length(y) - janela_estabilidade
    trecho = y(i:i+janela_estabilidade);
    if all(abs(trecho - y_final) <= tolerancia)
        Ts = t(i);
        break
    end
end


if ~isnan(Ts)
    fprintf('Tempo de estabilização (2%%): %.4f s\n', Ts);
else
    fprintf('A resposta não estabilizou dentro de 2%% da tolerância.\n');
end
