-- ============================================
-- ENTREVERO — Esquema de base de datos (Postgres)
-- Corré este archivo completo en el editor SQL
-- de Neon (o Supabase) para crear las tablas.
-- ============================================

-- Puestos / categorías de la feria
CREATE TABLE IF NOT EXISTS categories (
  id            SERIAL PRIMARY KEY,
  slug          TEXT UNIQUE NOT NULL,       -- ej: 'hogar-deco'
  name          TEXT NOT NULL,              -- ej: 'Hogar & Deco'
  stall_number  INT NOT NULL,               -- ej: 1  ("Puesto 01")
  icon          TEXT,                       -- emoji o nombre de ícono
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Productos
CREATE TABLE IF NOT EXISTS products (
  id              SERIAL PRIMARY KEY,
  category_id     INT REFERENCES categories(id) ON DELETE SET NULL,
  name            TEXT NOT NULL,
  description     TEXT,
  price_cents     INT NOT NULL,             -- guardamos en centavos para evitar errores de redondeo
  compare_at_cents INT,                     -- precio anterior, si está en oferta (opcional)
  sku             TEXT UNIQUE,
  stock           INT NOT NULL DEFAULT 0,
  image_url       TEXT,
  is_featured     BOOLEAN NOT NULL DEFAULT false,
  is_active       BOOLEAN NOT NULL DEFAULT true,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_products_category ON products(category_id);
CREATE INDEX IF NOT EXISTS idx_products_featured ON products(is_featured) WHERE is_featured = true;

-- Suscriptores del newsletter (formulario "Sumate a la lista")
CREATE TABLE IF NOT EXISTS subscribers (
  id          SERIAL PRIMARY KEY,
  email       TEXT UNIQUE NOT NULL,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Mensajes de contacto (por si más adelante sumás un formulario de contacto)
CREATE TABLE IF NOT EXISTS contact_messages (
  id          SERIAL PRIMARY KEY,
  name        TEXT NOT NULL,
  email       TEXT NOT NULL,
  message     TEXT NOT NULL,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ============================================
-- Datos de ejemplo (opcional, para probar que
-- el sitio muestre algo real desde el día 1)
-- ============================================
INSERT INTO categories (slug, name, stall_number, icon) VALUES
  ('k-beauty',      'K-Beauty & Skincare',  1, '🧴'),
  ('indumentaria',  'Indumentaria',         2, '👕'),
  ('tecnologia',    'Tecnología',           3, '💻'),
  ('hogar-deco',    'Hogar & Deco',         4, '🏠'),
  ('aire-libre',    'Aire libre',           5, '🏕'),
  ('chicos',        'Chicos & Juguetes',    6, '🧸'),
  ('mascotas',      'Mascotas',             7, '🐾'),
  ('ferreteria',    'Ferretería',           8, '🔧')
ON CONFLICT (slug) DO NOTHING;

-- Productos de ejemplo, con K-Beauty marcado como destacado (is_featured)
INSERT INTO products (category_id, name, description, price_cents, sku, stock, is_featured) VALUES
  ((SELECT id FROM categories WHERE slug = 'k-beauty'), 'Rutina coreana básica · 5 pasos', 'Limpiador, tónico, sérum, crema y protector solar para empezar tu rutina.', 2650000, 'KB-RUT-001', 40, true),
  ((SELECT id FROM categories WHERE slug = 'k-beauty'), 'Sérum niacinamida + centella', 'Sérum calmante e iluminador, ideal para piel sensible.', 1420000, 'KB-SER-002', 60, true)
ON CONFLICT (sku) DO NOTHING;
