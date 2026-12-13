%Programa para 'ejecutar' el modelo de seguimiento de trayectoria con
%evitacion de obstaculos (EvitarObstaculo_traj.slx) y comparar la
%trayectoria del robot con la referencia

clear; close all;

%Tiempo de muestreo
Ts = 100e-3;

% Posicion y orientacion iniciales de la trayectoria de referencia
% (separada 0.1 m del robot para que no salte la condicion de parada)
x_0  = 0.1;
y_0  = 0;
th_0 = 0;

% Posicion del obstaculo (dentro del primer lazo de la trayectoria)
obsx = 1.75;
obsy = 0.7;

% Ejecutar la simulacion
sim('EvitarObstaculo_traj.slx');

% Trayectoria del robot
x = salida_x.signals.values;
y = salida_y.signals.values;

% Referencia exportada por el modelo (bloques To Workspace xref e yref)
xr = xref.signals.values;
yr = yref.signals.values;

figure;
grid on; hold on; axis equal;
plot(x, y, 'b', 'LineWidth', 1.5);                          % robot
plot(x(1), y(1), 'bo', 'MarkerFaceColor', 'b');             % inicio robot
plot(xr, yr, 'r--', 'LineWidth', 1.5);                      % referencia
plot(x_0, y_0, 'rx', 'MarkerSize', 10, 'LineWidth', 2);     % inicio referencia
plot(x(end), y(end), 'bs', 'MarkerFaceColor', 'b');         % fin robot
plot(xr(end), yr(end), 'rs', 'MarkerFaceColor', 'r');       % fin referencia
plot(obsx, obsy, 'ko', 'MarkerSize', 10, 'LineWidth', 2);   % obstaculo
xlabel('x (m)');
ylabel('y (m)');
legend({'Robot', 'Inicio robot', 'Referencia', 'Inicio referencia', ...
    'Fin robot', 'Fin referencia', 'Obstáculo'}, 'Location', 'bestoutside');
