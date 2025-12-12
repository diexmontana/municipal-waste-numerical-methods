function derivadaReciclaje(years, y, pais)
  fprintf('\n=== DERIVADA NUMERICA (%s) ===\n', pais);

  if length(years) < 2
    fprintf('No hay suficientes datos para derivar.\n');
    return;
  end

  % Diferencias hacia adelante (simple)
  dY = diff(y);
  dT = diff(years);
  tasa = dY ./ dT;           % longitud = length(years) - 1

  % Buscar mayor incremento
  [maxInc, idxMax] = max(tasa);
  anioIniMax = years(idxMax);
  anioFinMax  = years(idxMax+1);

  fprintf('Mayor incremento entre %d y %d: %.3f puntos porcentuales por año.\n', ...
    anioIniMax, anioFinMax, maxInc);

  % Mayor descenso (si existe)
  [minInc, idxMin] = min(tasa);
  if minInc < 0
    anioIniMin = years(idxMin);
    anioFinMin = years(idxMin+1);
    fprintf('Mayor descenso entre %d y %d: %.3f puntos porcentuales por año.\n', ...
      anioIniMin, anioFinMin, minInc);
  end

  % Gráfica de tasa de cambio
  figure;
  stem(years(1:end-1), tasa, 'filled');
  xlabel('Año (inicio del intervalo)');
  ylabel('Δ(% Reciclaje)/Δt');
  title(['Tasa de cambio del reciclaje - ', pais]);
  grid on;
end


