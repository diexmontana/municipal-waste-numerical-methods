function [years, y] = filtrarPais(T, pais)
  idx = strcmp(T.Entity, pais);
  years = T.Year(idx);
  y = T.Recycling(idx);

  % Ordenar por año
  [years, ord] = sort(years);
  y = y(ord);
end

