-- Kloset · categorías: imagen representativa administrada desde el panel.
ALTER TABLE categorias
  ADD COLUMN url_imagen_categoria VARCHAR(255) NULL
  AFTER descripcion_categoria;
