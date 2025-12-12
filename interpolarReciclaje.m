function interpolarReciclaje(years, y, pais)
  fprintf('\n=== INTERPOLACION (%s) ===\n', pais);

  yearMin = years(1);
  yearMax = years(end);
  yearsFull = (yearMin:yearMax)';

  % Interpolación spline (puedes cambiar a 'linear' si quieres)
  yInterpFull = interp1(years, y, yearsFull, 'spline');

  % Errores solo en años donde hay dato real
  yInterpReal = interp1(years, y, years, 'spline');
  errAbs = abs(yInterpReal - y);
  errRel = errAbs ./ abs(y);

  fprintf('Algunos errores (años reales):\n');
  n = min(5, length(years));
  for i = 1:n
    fprintf('Año %4d: real = %6.2f, interp = %6.2f, errAbs = %6.3f, errRel = %6.3f\n', ...
      years(i), y(i), yInterpReal(i), errAbs(i), errRel(i));
  end

  % Gráfica
  figure;
  plot(years, y, 'o', 'LineWidth', 2); hold on;
  plot(yearsFull, yInterpFull, '-', 'LineWidth', 2);
  xlabel('Año');
  ylabel('% Reciclaje');
  title(['Interpolación (spline) - ', pais]);
  grid on;
  legend('Datos reales', 'Interpolación');
end

