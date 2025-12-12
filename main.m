clear all; clc;

nombreArchivo = 'municipal-waste-recycling-rate.csv';
fprintf('Cargando datos desde %s...\n', nombreArchivo);
T = cargarDatos(nombreArchivo);
fprintf('Datos cargados.\n');

paises = unique(T.Entity);

while true
  fprintf('\n==== MENU PRINCIPAL ====\n');
  fprintf('1) Listar paises\n');
  fprintf('2) Seleccionar pais para analizar\n');
  fprintf('0) Salir\n');
  op = input('Opcion: ');

  if op == 0
    fprintf('Saliendo...\n');
    break;

  elseif op == 1
    fprintf('\nPaises disponibles:\n');
    for i = 1:length(paises)
      fprintf('%3d) %s\n', i, paises{i});
    end

  elseif op == 2
    num = input('Ingrese numero de pais: ');
    if num < 1 || num > length(paises)
      fprintf('Numero invalido.\n');
      continue;
    end
    pais = paises{num};
    fprintf('\nPais seleccionado: %s\n', pais);
    analisisPais(T, pais);

  else
    fprintf('Opcion invalida.\n');
  end
end

