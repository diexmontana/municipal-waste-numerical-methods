function analisisPais(T, pais)
  % Filtrar datos del país
  [years, y] = filtrarPais(T, pais);

  fprintf('\n=== ANALISIS PARA %s ===\n', pais);
  fprintf('Años disponibles: %d a %d (N = %d)\n', years(1), years(end), length(years));

  coefAjuste = [];   % Se llenará después de realizar el ajuste polinómico

  while true
    fprintf('\n--- MENU ANALISIS (%s) ---\n', pais);
    fprintf('1) Ver datos y grafica original\n');
    fprintf('2) Interpolacion y errores\n');
    fprintf('3) Ajuste polinomico y errores\n');
    fprintf('4) Derivada numerica (tasa de cambio)\n');
    fprintf('5) Integracion numerica (promedio)\n');
    fprintf('6) Encontrar año para un %% objetivo (usa el polinomio)\n');
    fprintf('7) Mostrar rango valido para ingresar %% objetivo\n');
    fprintf('8) Generar reporte completo (TXT + graficas)\n');
    fprintf('0) Volver\n');

    op = input('Opcion: ');

    if op == 0
      break;

    elseif op == 1
      fprintf('\nPrimeros datos disponibles:\n');
      n = min(10, length(years));
      disp([years(1:n), y(1:n)]);

      figure;
      plot(years, y, 'o-', 'LineWidth', 2);
      xlabel('Año');
      ylabel('% Reciclaje');
      title(['Datos reales - ', pais]);
      grid on;

    elseif op == 2
      interpolarReciclaje(years, y, pais);

    elseif op == 3
      coefAjuste = ajustarPolinomioReciclaje(years, y, pais);

    elseif op == 4
      derivadaReciclaje(years, y, pais);

    elseif op == 5
      integrarReciclaje(years, y, pais);

    elseif op == 6
      if isempty(coefAjuste)
        fprintf('Primero realiza el ajuste polinomico (opcion 3).\n');
      else
        encontrarAnioObjetivo(coefAjuste, years, pais);
      end

    elseif op == 7
      mostrarRangos(years, y, coefAjuste, pais);

    elseif op == 8
      generarReporteCompleto(years, y, pais);

    else
      fprintf('Opcion invalida.\n');
    end
  end
end


