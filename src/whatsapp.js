const { askGroq } = require("./groq");
const { sendWhatsAppMessage } = require("./infobip");
const { saveMessage, getHistory } = require("./supabase");

// 📨 Manejar mensajes entrantes de Infobip
async function handleIncomingMessage(req, res) {
  try {
    const results = req.body?.results;

    if (!results || results.length === 0) {
      return res.sendStatus(200);
    }

    for (const message of results) {
      const from = message.from;
      const messageType = message.message?.type;
      const userText = message.message?.text;

      if (messageType !== "TEXT" || !userText) {
        await sendWhatsAppMessage(from, "⚠️ Solo puedo procesar mensajes de texto por ahora.");
        continue;
      }

      console.log(`📩 Mensaje de ${from}: ${userText}`);

      // Guardar mensaje del usuario en Supabase
      await saveMessage(from, "user", userText);

      // Obtener historial de Supabase
      const history = await getHistory(from);

      // Obtener respuesta de Groq
      const reply = await askGroq(userText, history);

      // Guardar respuesta del bot en Supabase
      await saveMessage(from, "assistant", reply);

      // Enviar respuesta al usuario
      await sendWhatsAppMessage(from, reply);
      console.log(`✅ Respuesta enviada a ${from}`);
    }

    res.sendStatus(200);
  } catch (error) {
    console.error("❌ Error al procesar mensaje:", error.message);
    res.sendStatus(500);
  }
}

module.exports = { handleIncomingMessage };
