function mostrarRangos(years, y, coef, pais)
  fprintf('\n=== RANGOS VALIDOS PARA %s ===\n', pais);

  % Rango real (datos originales)
  minReal = min(y);
  maxReal = max(y);
  fprintf('Rango REAL de reciclaje segun los datos:\n');
  fprintf('  Min = %.2f %%\n', minReal);
  fprintf('  Max = %.2f %%\n\n', maxReal);

  % Verificar si hay polinomio calculado
  if isempty(coef)
    fprintf('Aun NO hay polinomio ajustado.\n');
    fprintf('Primero ejecute: 3) Ajuste polinomico.\n');
    return;
  end

  % Rango del modelo polinómico
  xx = linspace(years(1), years(end), 500);
  yy = polyval(coef, xx);

  minModel = min(yy);
  maxModel = max(yy);

  fprintf('Rango PREDICHO por el modelo polinomico:\n');
  fprintf('  Min = %.2f %%\n', minModel);
  fprintf('  Max = %.2f %%\n\n', maxModel);

  % Recomendación final
  fprintf('>> Puede ingresar un valor objetivo entre %.2f %% y %.2f %%\n', ...
          max(minReal, minModel), min(maxReal, maxModel));
end

