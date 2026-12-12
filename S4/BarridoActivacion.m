% Barrido de la distancia a la que se activa la evitación de obstáculos
% (final de la transición PEQUEÑO/GRANDE de E_d_obs)

Ts = 100e-3;
refx = 4;  refy = 0;
obsx = 2;  obsy = 0;

d_act = [0.6 0.8 1.0 1.5 2.0 3.0];
modelo = 'EvitarObstaculo';
% El bloque borroso esta dentro del subsistema Fuzzy_Controller (Mux + FLC + Demux)
bloque = [modelo '/Fuzzy_Controller/Fuzzy Logic ' newline 'Controller'];

fis_base = readfis('ControlBorrosoObs.fis');
load_system(modelo);
set_param(bloque, 'FIS', 'fis_barrido');   % el bloque usa la variable en vez del .fis

n = numel(d_act);
d_min = zeros(n,1);  t_llegada = zeros(n,1);  longitud = zeros(n,1);
figure; hold on; grid on; axis equal;
for i = 1:n
    fis_barrido = fis_base;
    fis_barrido.Inputs(3).MembershipFunctions(1).Parameters = [0 0 0.4 d_act(i)];
    fis_barrido.Inputs(3).MembershipFunctions(2).Parameters = [0.4 d_act(i) 15 15];

    sim(modelo);
    x = salida_x.signals.values;
    y = salida_y.signals.values;
    t = salida_x.time;

    d_min(i) = min(hypot(x - obsx, y - obsy));
    k = find(hypot(x - refx, y - refy) < 0.1, 1);
    if isempty(k), t_llegada(i) = NaN; else, t_llegada(i) = t(k); end
    longitud(i) = sum(hypot(diff(x), diff(y)));

    plot(x, y, 'DisplayName', sprintf('d_{act} = %.1f', d_act(i)));
end
close_system(modelo, 0);   % cierra sin guardar: el .slx sigue apuntando al .fis

plot(refx, refy, 'rx', 'MarkerSize', 10, 'LineWidth', 2, 'DisplayName', 'Destino');
plot(obsx, obsy, 'ko', 'MarkerSize', 10, 'LineWidth', 2, 'DisplayName', 'Obstáculo');
legend show; xlabel('x (m)'); ylabel('y (m)');
title('Trayectorias según la distancia de activación');

disp(table(d_act', d_min, t_llegada, longitud, ...
    'VariableNames', {'d_act', 'd_min_obs', 't_llegada', 'longitud'}));
