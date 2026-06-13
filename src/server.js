const express = require("express");
const { handleIncomingMessage } = require("./whatsapp");

const app = express();
app.use(express.json());

const PORT = process.env.PORT || 3000;

// 📩 Webhook para recibir mensajes de Infobip
app.post("/webhook", handleIncomingMessage);

// Health check
app.get("/", (req, res) => {
  res.send("🤖 WhatsApp Bot con Groq + Supabase está corriendo!");
});

app.listen(PORT, () => {
  console.log(`🚀 Servidor corriendo en http://localhost:${PORT}`);
});
