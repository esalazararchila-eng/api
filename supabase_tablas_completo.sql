-- ================================================
-- 🗄️ TABLAS COMPLETAS PARA BOT WHATSAPP
-- Pega esto en Supabase → SQL Editor → Run
-- ================================================

-- 1. USUARIOS
CREATE TABLE IF NOT EXISTS usuarios (
  id        BIGSERIAL PRIMARY KEY,
  phone     TEXT UNIQUE NOT NULL,
  nombre    TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. CONVERSACIONES (historial del chat con la IA)
CREATE TABLE IF NOT EXISTS conversaciones (
  id         BIGSERIAL PRIMARY KEY,
  phone      TEXT NOT NULL REFERENCES usuarios(phone) ON DELETE CASCADE,
  role       TEXT NOT NULL CHECK (role IN ('user', 'assistant')),
  content    TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. PRODUCTOS (catálogo)
CREATE TABLE IF NOT EXISTS productos (
  id          BIGSERIAL PRIMARY KEY,
  nombre      TEXT NOT NULL,
  descripcion TEXT,
  precio      DECIMAL(10,2) NOT NULL,
  categoria   TEXT,
  disponible  BOOLEAN DEFAULT true,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- 4. PEDIDOS
CREATE TABLE IF NOT EXISTS pedidos (
  id         BIGSERIAL PRIMARY KEY,
  numero     TEXT UNIQUE NOT NULL DEFAULT 'PED-' || to_char(NOW(), 'YYYYMMDD') || '-' || floor(random()*9000+1000)::TEXT,
  phone      TEXT NOT NULL REFERENCES usuarios(phone) ON DELETE CASCADE,
  productos  JSONB NOT NULL DEFAULT '[]',
  total      DECIMAL(10,2) DEFAULT 0,
  estado     TEXT NOT NULL DEFAULT 'recibido'
               CHECK (estado IN ('recibido','confirmado','preparacion','enviado','entregado')),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. NOTIFICACIONES (registro de mensajes enviados por WhatsApp)
CREATE TABLE IF NOT EXISTS notificaciones (
  id         BIGSERIAL PRIMARY KEY,
  phone      TEXT NOT NULL,
  pedido_id  BIGINT REFERENCES pedidos(id) ON DELETE SET NULL,
  mensaje    TEXT NOT NULL,
  enviado    BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ================================================
-- 📊 ÍNDICES (para búsquedas rápidas)
-- ================================================
CREATE INDEX IF NOT EXISTS idx_conversaciones_phone ON conversaciones(phone);
CREATE INDEX IF NOT EXISTS idx_conversaciones_fecha ON conversaciones(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_pedidos_phone        ON pedidos(phone);
CREATE INDEX IF NOT EXISTS idx_pedidos_estado       ON pedidos(estado);
CREATE INDEX IF NOT EXISTS idx_productos_categoria  ON productos(categoria);
CREATE INDEX IF NOT EXISTS idx_notificaciones_phone ON notificaciones(phone);

-- ================================================
-- 🔒 SEGURIDAD (Row Level Security)
-- ================================================
ALTER TABLE usuarios       ENABLE ROW LEVEL SECURITY;
ALTER TABLE conversaciones ENABLE ROW LEVEL SECURITY;
ALTER TABLE pedidos        ENABLE ROW LEVEL SECURITY;
ALTER TABLE productos      ENABLE ROW LEVEL SECURITY;
ALTER TABLE notificaciones ENABLE ROW LEVEL SECURITY;

-- Permitir acceso total desde el backend (service role key)
CREATE POLICY "Backend acceso total" ON usuarios       FOR ALL USING (true);
CREATE POLICY "Backend acceso total" ON conversaciones FOR ALL USING (true);
CREATE POLICY "Backend acceso total" ON pedidos        FOR ALL USING (true);
CREATE POLICY "Backend acceso total" ON productos      FOR ALL USING (true);
CREATE POLICY "Backend acceso total" ON notificaciones FOR ALL USING (true);

-- ================================================
-- 🧪 DATOS DE PRUEBA (productos de ejemplo)
-- ================================================
INSERT INTO productos (nombre, descripcion, precio, categoria, disponible) VALUES
  ('Producto A', 'Descripción del producto A', 15000, 'Categoria 1', true),
  ('Producto B', 'Descripción del producto B', 25000, 'Categoria 1', true),
  ('Producto C', 'Descripción del producto C', 8000,  'Categoria 2', true),
  ('Producto D', 'Descripción del producto D', 45000, 'Categoria 2', false)
ON CONFLICT DO NOTHING;

-- ================================================
-- ✅ VERIFICAR QUE TODO SE CREÓ BIEN
-- ================================================
SELECT table_name FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;
