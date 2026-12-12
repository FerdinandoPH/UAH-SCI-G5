% Barrido de los valores del controlador sin obstáculo (ControlBorroso.fis):
%  - a: final de MUY_PEQUEÑO de E_d (distancia a la que empieza a frenar)
%  - w: semiancho de CERO de V (cuánto se para de verdad)

Ts = 100e-3;
N = 30;                          % referencias aleatorias por variante
rng(1);
refs = 10*rand(N,2) - 5;

modelo = 'PositionControl';
% El bloque borroso esta dentro del subsistema Fuzzy_Controller (Mux + FLC + Demux)
bloque = [modelo '/Fuzzy_Controller/Fuzzy Logic ' newline 'Controller'];
fis_base = readfis('ControlBorroso.fis');

a_vals = [0.3 0.6 1.0 1.5];
w_vals = [0.05 0.1 0.2 0.3];

variantes = {};  nombres = {};
for a = a_vals
    f = fis_base;
    f.Inputs(1).MembershipFunctions(1).Parameters = [-1 0 a];
    variantes{end+1} = f;  nombres{end+1} = sprintf('MUY_PEQ E_d hasta %.2f', a);
end
for w = w_vals
    f = fis_base;
    f.Outputs(1).MembershipFunctions(1).Parameters = [-w 0 w];
    variantes{end+1} = f;  nombres{end+1} = sprintf('CERO V [-%.2f 0 %.2f]', w, w);
end

load_system(modelo);
set_param(bloque, 'FIS', 'fis_barrido');

nv = numel(variantes);
llegan = zeros(nv,1);  t_medio = zeros(nv,1);
for i = 1:nv
    fis_barrido = variantes{i};
    t_ok = [];
    for j = 1:N
        refx = refs(j,1);  refy = refs(j,2);
        sim(modelo);
        x = salida_x.signals.values;  y = salida_y.signals.values;
        if hypot(x(end) - refx, y(end) - refy) < 0.05   % ha saltado el Stop
            t_ok(end+1) = salida_x.time(end);
        end
    end
    llegan(i) = numel(t_ok);
    t_medio(i) = mean(t_ok);
    fprintf('%-26s llega %2d/%d\n', nombres{i}, llegan(i), N);
end
close_system(modelo, 0);

disp(table(nombres', llegan, t_medio, 'VariableNames', {'variante', 'llegan', 't_medio'}));

figure;
bar(categorical(nombres, nombres), 100*llegan/N);
ylabel('% de referencias alcanzadas'); grid on;
title(sprintf('Barrido de ControlBorroso.fis (%d referencias)', N));
