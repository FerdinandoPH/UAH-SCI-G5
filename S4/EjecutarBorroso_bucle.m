%Programa para 'ejecutar' el modelo de Simulink con varias referencias
%aleatorias seguidas (apartado c, "introduzca un bucle en el codigo")

clear; close all;

%Numero de referencias a probar
N=8;
% Semilla fija para que las referencias sean siempre las mismas
rng(3);   % rng(semilla): reinicia el generador de numeros aleatorios

fig=figure;   % figura comun con todas las trayectorias
ax=axes(fig);   % axes(fig): crea unos ejes dentro de la figura fig
grid(ax,'on');
hold(ax,'on');
axis(ax,'equal');
colores=lines(N);   % lines(N): matriz N x 3 con N colores distintos (RGB)
resultados=zeros(N,4);   % columnas: refx, refy, error final, tiempo

for k=1:N
    % EjecutarBorroso es un script, asi que comparte el workspace: genera
    % refx y refy, simula y deja x, y, E_d y tout disponibles aqui
    EjecutarBorroso;
    close(gcf);   % cierra la figura que abre EjecutarBorroso en cada llamada
    plot(ax,x,y,'Color',colores(k,:),'LineWidth',1.5);
    plot(ax,refx,refy,'x','Color',colores(k,:),'MarkerSize',10,'LineWidth',2);
    % Guardar resultados: E_d en el ultimo instante y duracion de la simulacion
    resultados(k,:)=[refx, refy, E_d.signals.values(end), tout(end)];
end
plot(ax,0,0,'ko','MarkerFaceColor','k');   % posicion inicial del robot
xlabel(ax,'x (m)');
ylabel(ax,'y (m)');
title(ax,'Trayectorias para 8 referencias aleatorias');

% Tabla de resultados
disp('     refx      refy   error(m)  tiempo(s)');
disp(resultados);
