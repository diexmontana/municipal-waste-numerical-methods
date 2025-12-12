function coef = ajustarPolinomioReciclaje(years, y, pais)
  fprintf('\n=== AJUSTE POLINOMICO (%s) ===\n', pais);

  grado = 2;  % Puedes cambiar a 3 si quieres
  coef = polyfit(years, y, grado);
  yFit = polyval(coef, years);

  errAbs = abs(yFit - y);
  errRel = errAbs ./ abs(y);
  ECM = mean(errAbs.^2);

  fprintf('Polinomio de grado %d:\n', grado);
  % Mostrar tipo: a*t^2 + b*t + c
  if grado == 2
    fprintf('p(t) = %.6e * t^2 + %.6e * t + %.6e\n', coef(1), coef(2), coef(3));
  else
    disp(coef);
  end

  fprintf('Error cuadratico medio (ECM): %.6f\n', ECM);
  fprintf('Error absoluto medio: %.6f\n', mean(errAbs));
  fprintf('Error relativo medio: %.6f\n', mean(errRel));

  % Mostrar algunos valores
  n = min(5, length(years));
  fprintf('\nAño   Real   Ajuste   ErrAbs   ErrRel\n');
  for i = 1:n
    fprintf('%4d  %6.2f  %6.2f  %7.3f  %7.3f\n', ...
      years(i), y(i), yFit(i), errAbs(i), errRel(i));
  end

  % Gráfica
  figure;
  plot(years, y, 'o', 'LineWidth', 2); hold on;
  xx = linspace(years(1), years(end), 200);
  yy = polyval(coef, xx);
  plot(xx, yy, '-', 'LineWidth', 2);
  xlabel('Año');
  ylabel('% Reciclaje');
  title(['Ajuste polinómico grado ', num2str(grado), ' - ', pais]);
  grid on;
  legend('Datos reales', 'Ajuste polinómico');
end

