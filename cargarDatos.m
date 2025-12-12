function T = cargarDatos(nombreCSV)
  % Lee el CSV de OWID (texto + números) usando fopen/fgetl/textsplit

  fid = fopen(nombreCSV, 'r');
  if fid == -1
    error('No se pudo abrir el archivo %s', nombreCSV);
  end

  % Encabezado
  header = fgetl(fid);

  % Inicializar contenedores
  Entity = {};
  Code = {};
  Year = [];
  Recycling = [];

  % Leer línea por línea
  while true
    line = fgetl(fid);
    if ~ischar(line)
      break;
    end

    parts = strsplit(line, ',');

    if numel(parts) < 4
      continue;
    end

    Entity{end+1,1} = strtrim(parts{1});
    Code{end+1,1} = strtrim(parts{2});
    Year(end+1,1) = str2double(parts{3});
    Recycling(end+1,1) = str2double(parts{4});
  end

  fclose(fid);

  T.Entity = Entity;
  T.Code = Code;
  T.Year = Year;
  T.Recycling = Recycling;
end


