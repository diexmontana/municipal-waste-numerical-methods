function encontrarAnioObjetivo(coef, years, pais)
  fprintf('\n=== ECUACION NO LINEAL (%s) ===\n', pais);

  objetivo = input('Ingrese % de reciclaje objetivo (ej. 30): ');
  % Polinomio p(t) - objetivo = 0
  f = @(t) polyval(coef, t) - objetivo;

  % Comprobar rango
  xx = linspace(years(1), years(end), 200);
  yy = polyval(coef, xx);
  if objetivo < min(yy) || objetivo > max(yy)
    fprintf('El objetivo %.2f%% esta fuera del rango del modelo.\n', objetivo);
    return;
  end

  t0 = mean(years); % punto inicial
  try
    anio = fzero(f, t0);
    fprintf('El modelo predice que se alcanza %.2f%% alrededor del año %.2f.\n', ...
      objetivo, anio);
  catch
    fprintf('No se pudo encontrar una raiz numericamente.\n');
  end
end

