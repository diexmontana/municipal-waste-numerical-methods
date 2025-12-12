function integrarReciclaje(years, y, pais)
  fprintf('\n=== INTEGRACION NUMERICA (%s) ===\n', pais);

  % Regla del trapecio sobre los datos reales
  area = trapz(years, y);
  duracion = years(end) - years(1);
  promedio = area / duracion;

  fprintf('Integral aproximada (trapecio) sobre el periodo: %.3f (%%*años)\n', area);
  fprintf('Promedio aproximado de reciclaje en el periodo: %.3f %%\n', promedio);
end

