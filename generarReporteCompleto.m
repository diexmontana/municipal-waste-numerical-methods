function generarReporteCompleto(years, y, pais)

  % ==== CALCULOS BASICOS ====
  anioIni = years(1);
  anioFin = years(end);
  n = length(years);

  minReal   = min(y);
  maxReal   = max(y);
  promReal  = mean(y);
  mediana   = median(y);
  desvest   = std(y);

  incTotal  = y(end) - y(1);
  incAnual  = incTotal / (anioFin - anioIni);

  % ==== AJUSTE POLINOMICO (GRADO 2) ====
  grado = 2;
  coef  = polyfit(years, y, grado);
  yFit  = polyval(coef, years);

  errAbs    = abs(yFit - y);
  errRel    = errAbs ./ max(abs(y), 1e-6);
  ECM       = mean(errAbs.^2);
  errAbsMed = mean(errAbs);
  errRelMed = mean(errRel);

  % ==== DERIVADA NUMERICA ====
  dY   = diff(y);
  dT   = diff(years);
  tasa = dY ./ dT;

  [maxInc, idxMax] = max(tasa);
  anioIncIni = years(idxMax);
  anioIncFin = years(idxMax+1);

  [minInc, idxMin] = min(tasa);
  tieneDescenso = (minInc < 0);
  if tieneDescenso
    anioDescIni = years(idxMin);
    anioDescFin = years(idxMin+1);
  end

  % ==== INTEGRACION NUMERICA ====
  area        = trapz(years, y);
  promedioNum = area / (anioFin - anioIni);

  % ==== RANGOS (REAL Y MODELO POLINOMICO) ====
  xx = linspace(anioIni, anioFin, 500);
  yy = polyval(coef, xx);
  minModel = min(yy);
  maxModel = max(yy);

  minRecomendado = max(minReal, minModel);
  maxRecomendado = min(maxReal, maxModel);

  % ==== ESTADISTICAS AVANZADAS ====
  % Regresion lineal (grado 1)
  coefLin = polyfit(years, y, 1);   % y ≈ m*t + b
  pendienteLin = coefLin(1);
  interLin     = coefLin(2);

  % Correlacion tiempo-reciclaje
  if n >= 2
    R = corrcoef(years, y);
    if all(size(R) == [2,2])
      rPearson = R(1,2);
    else
      rPearson = NaN;
    end
  else
    rPearson = NaN;
  end

  % Variabilidad año a año
  meanAbsDY = mean(abs(dY));
  stdDY     = std(dY);

  % Suavizado (moving average) y outliers (si hay suficientes datos)
  tieneSuavizado = false;
  outlierYears   = [];

  if n >= 3
    win = 3; % ventana 3-anual
    kernel = ones(win,1)/win;
    yMA = conv(y, kernel, 'valid');       % longitud = n - 2
    yearsMA = years(2:end-1);             % centra la ventana

    % Residuos respecto al suavizado
    resMA = y(2:end-1) - yMA(:);
    stdResMA = std(resMA);
    idxOut = find(abs(resMA) > 2*stdResMA);
    outlierYears = yearsMA(idxOut);
    tieneSuavizado = true;
  end

  % Proyeccion a 10 años (polinomio y recta)
  horizonte = 10;
  yearsProj = (anioFin+1:anioFin+horizonte)';
  yProjPoly = polyval(coef, yearsProj);
  yProjLin  = polyval(coefLin, yearsProj);

  % ==== PREPARAR NOMBRES DE ARCHIVOS ====
  nombreBase = strrep(pais, ' ', '_');

  if exist('graficas', 'dir') ~= 7
    mkdir('graficas');
  end

  % ==== GRAFICA 1: ORIGINAL ====
  fig1 = figure('visible','off');
  plot(years, y, 'o-', 'LineWidth', 2);
  xlabel('Año');
  ylabel('% Reciclaje');
  title(['Datos reales - ', pais]);
  grid on;
  saveas(fig1, fullfile('graficas', ['grafica_original_', nombreBase, '.png']));
  close(fig1);

  % ==== GRAFICA 2: AJUSTE POLINOMICO ====
  fig2 = figure('visible','off');
  plot(years, y, 'o', 'LineWidth', 2); hold on;
  xx2 = linspace(anioIni, anioFin, 200);
  yy2 = polyval(coef, xx2);
  plot(xx2, yy2, '-', 'LineWidth', 2);
  xlabel('Año');
  ylabel('% Reciclaje');
  title(['Ajuste polinomico grado ', num2str(grado), ' - ', pais]);
  legend('Datos reales', 'Ajuste polinomico');
  grid on;
  saveas(fig2, fullfile('graficas', ['grafica_ajuste_', nombreBase, '.png']));
  close(fig2);

  % ==== GRAFICA 3: DERIVADA ====
  fig3 = figure('visible','off');
  stem(years(1:end-1), tasa, 'filled');
  xlabel('Año (inicio del intervalo)');
  ylabel('Δ(% Reciclaje)/Δt');
  title(['Tasa de cambio del reciclaje - ', pais]);
  grid on;
  saveas(fig3, fullfile('graficas', ['grafica_derivada_', nombreBase, '.png']));
  close(fig3);

  % ==== GRAFICA 4: INTERPOLACION SPLINE ====
  fig4 = figure('visible','off');
  xx3 = linspace(anioIni, anioFin, 300);
  yy3 = interp1(years, y, xx3, 'spline');

  plot(years, y, 'o', 'LineWidth', 2); hold on;
  plot(xx3, yy3, '-', 'LineWidth', 2);
  xlabel('Año');
  ylabel('% Reciclaje');
  title(['Interpolacion (spline) - ', pais]);
  legend('Datos reales', 'Spline');
  grid on;
  saveas(fig4, fullfile('graficas', ['grafica_interpolacion_', nombreBase, '.png']));
  close(fig4);

  % ==== GRAFICA 5: SUAVIZADO (MOVING AVERAGE) ====
  if tieneSuavizado
    fig5 = figure('visible','off');
    plot(years, y, 'o-', 'LineWidth', 1.5); hold on;
    plot(yearsMA, yMA, '-', 'LineWidth', 2);
    xlabel('Año');
    ylabel('% Reciclaje');
    title(['Suavizado (media movil 3 años) - ', pais]);
    legend('Datos reales', 'Media movil 3 años');
    grid on;
    saveas(fig5, fullfile('graficas', ['grafica_suavizado_', nombreBase, '.png']));
    close(fig5);
  end

  % ==== CREAR ARCHIVO DE REPORTE TXT ====
  nombreReporte = ['reporte_', nombreBase, '.txt'];
  fid = fopen(nombreReporte, 'w');

  fprintf(fid, 'REPORTE DE ANALISIS - %s\n', pais);
  fprintf(fid, '-----------------------------------------\n');
  fprintf(fid, '1. Informacion general\n');
  fprintf(fid, '   - Años analizados: %d – %d\n', anioIni, anioFin);
  fprintf(fid, '   - Numero de puntos de datos: %d\n\n', n);

  fprintf(fid, '2. Estadisticas basicas\n');
  fprintf(fid, '   - Min reciclaje observado: %.2f %%\n', minReal);
  fprintf(fid, '   - Max reciclaje observado: %.2f %%\n', maxReal);
  fprintf(fid, '   - Promedio real: %.2f %%\n', promReal);
  fprintf(fid, '   - Mediana: %.2f %%\n', mediana);
  fprintf(fid, '   - Desviacion estandar: %.2f\n', desvest);
  fprintf(fid, '   - Incremento total %d→%d: %.2f puntos porcentuales\n', ...
          anioIni, anioFin, incTotal);
  fprintf(fid, '   - Incremento promedio anual: %.2f puntos porcentuales/año\n\n', incAnual);

  fprintf(fid, '3. Ajuste polinomico (grado %d)\n', grado);
  fprintf(fid, '   p(t) = %.6e * t^2 + %.6e * t + %.6e\n', coef(1), coef(2), coef(3));
  fprintf(fid, '   - Error cuadratico medio (ECM): %.4f\n', ECM);
  fprintf(fid, '   - Error absoluto medio: %.4f\n', errAbsMed);
  fprintf(fid, '   - Error relativo medio: %.4f\n\n', errRelMed);

  fprintf(fid, '4. Derivada numerica (tasa de cambio)\n');
  fprintf(fid, '   - Mayor incremento: %.3f puntos porcentuales/año entre %d y %d\n', ...
          maxInc, anioIncIni, anioIncFin);
  if tieneDescenso
    fprintf(fid, '   - Mayor descenso: %.3f puntos porcentuales/año entre %d y %d\n\n', ...
            minInc, anioDescIni, anioDescFin);
  else
    fprintf(fid, '   - No se observo descenso en el periodo.\n\n');
  end

  fprintf(fid, '5. Integracion numerica\n');
  fprintf(fid, '   - Integral aproximada (trapecio): %.3f %%*años\n', area);
  fprintf(fid, '   - Promedio numerico en el periodo: %.3f %%\n\n', promedioNum);

  fprintf(fid, '6. Rangos validos para %% objetivo\n');
  fprintf(fid, '   - Rango REAL de reciclaje: [%.2f , %.2f] %%\n', minReal, maxReal);
  fprintf(fid, '   - Rango del modelo polinomico: [%.2f , %.2f] %%\n', minModel, maxModel);
  fprintf(fid, '   - Rango recomendado: [%.2f , %.2f] %%\n\n', ...
          minRecomendado, maxRecomendado);

  fprintf(fid, '7. Estadisticas avanzadas\n');
  fprintf(fid, '   - Regresion lineal: y ≈ m*t + b\n');
  fprintf(fid, '       m (pendiente) = %.6f\n', pendienteLin);
  fprintf(fid, '       b (interseccion) = %.6f\n', interLin);
  fprintf(fid, '   - Correlacion de Pearson (tiempo vs reciclaje): %.4f\n', rPearson);
  fprintf(fid, '   - Cambio absoluto medio año-a-año: %.3f puntos porcentuales\n', meanAbsDY);
  fprintf(fid, '   - Desviacion estandar de cambios año-a-año: %.3f\n', stdDY);
  if tieneSuavizado && ~isempty(outlierYears)
    fprintf(fid, '   - Posibles años atipicos (desviacion > 2*sigma del suavizado):\n');
    for k = 1:length(outlierYears)
      fprintf(fid, '       * %d\n', outlierYears(k));
    end
  elseif tieneSuavizado
    fprintf(fid, '   - No se detectaron años claramente atipicos respecto al suavizado.\n');
  else
    fprintf(fid, '   - No se calculo suavizado (pocos datos).\n');
  end
  fprintf(fid, '\n');

  fprintf(fid, '8. Proyeccion a %d años (modelo polinomico vs linea recta)\n', horizonte);
  fprintf(fid, '   Año   Polinomio   Recta\n');
  for i = 1:length(yearsProj)
    fprintf(fid, '   %4d   %9.3f   %9.3f\n', yearsProj(i), yProjPoly(i), yProjLin(i));
  end
  fprintf(fid, '   Nota: Las proyecciones son aproximadas y solo ilustrativas.\n\n');

  fprintf(fid, '9. Archivos de graficas generados\n');
  fprintf(fid, '   - graficas/grafica_original_%s.png\n',      nombreBase);
  fprintf(fid, '   - graficas/grafica_ajuste_%s.png\n',        nombreBase);
  fprintf(fid, '   - graficas/grafica_derivada_%s.png\n',      nombreBase);
  fprintf(fid, '   - graficas/grafica_interpolacion_%s.png\n', nombreBase);
  if tieneSuavizado
    fprintf(fid, '   - graficas/grafica_suavizado_%s.png\n',   nombreBase);
  end

  fprintf(fid, '\n-----------------------------------------\n');
  fprintf(fid, 'Generado automaticamente por el programa en Octave.\n');

  fclose(fid);

  fprintf('\nReporte generado: %s\n', nombreReporte);
  fprintf('Graficas guardadas en carpeta "graficas".\n');

end

