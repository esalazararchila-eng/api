const { createClient } = require("@supabase/supabase-js");

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_KEY
);

// 💾 Guardar un mensaje en Supabase
async function saveMessage(phone, role, content) {
  const { error } = await supabase
    .from("conversations")
    .insert([{ phone, role, content }]);

  if (error) {
    console.error("❌ Error guardando mensaje en Supabase:", error.message);
  }
}

// 📖 Obtener historial de conversación (últimos 10 mensajes)
async function getHistory(phone) {
  const { data, error } = await supabase
    .from("conversations")
    .select("role, content")
    .eq("phone", phone)
    .order("created_at", { ascending: true })
    .limit(10);

  if (error) {
    console.error("❌ Error obteniendo historial:", error.message);
    return [];
  }

  return data || [];
}

module.exports = { saveMessage, getHistory };
