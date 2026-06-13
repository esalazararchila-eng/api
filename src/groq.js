const Groq = require("groq-sdk");

const client = new Groq({ apiKey: process.env.GROQ_API_KEY });

async function askGroq(userMessage, history = []) {
  // Construir mensajes con historial
  const messages = [
    {
      role: "system",
      content: `Eres un asistente personal amigable e inteligente en WhatsApp.
Responde de forma clara, concisa y natural en el idioma del usuario.
Si el usuario escribe en español, responde en español.
Usa emojis ocasionalmente para hacer la conversación más amena.
Mantén las respuestas cortas y útiles para WhatsApp.`,
    },
    ...history,
    {
      role: "user",
      content: userMessage,
    },
  ];

  const response = await client.chat.completions.create({
    model: "llama3-8b-8192",
    messages: messages,
    max_tokens: 1024,
    temperature: 0.7,
  });

  return response.choices[0].message.content;
}

module.exports = { askGroq };
