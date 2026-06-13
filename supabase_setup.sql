-- ================================================
-- 📦 TABLA DE CONVERSACIONES PARA EL BOT
-- Ejecuta esto en Supabase → SQL Editor
-- ================================================

CREATE TABLE conversations (
  id BIGSERIAL PRIMARY KEY,
  phone TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('user', 'assistant')),
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Índice para buscar por número de teléfono rápidamente
CREATE INDEX idx_conversations_phone ON conversations(phone);

-- Índice para ordenar por fecha
CREATE INDEX idx_conversations_created_at ON conversations(created_at);
