const https = require("https");

async function sendWhatsAppMessage(to, message) {
  const API_KEY = process.env.INFOBIP_API_KEY;
  const BASE_URL = process.env.INFOBIP_BASE_URL;
  const SENDER = process.env.INFOBIP_SENDER;

  const payload = JSON.stringify({
    messages: [
      {
        from: SENDER,
        to: to,
        content: { text: message },
      },
    ],
  });

  return new Promise((resolve, reject) => {
    const options = {
      hostname: BASE_URL,
      path: "/whatsapp/1/message/text",
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `App ${API_KEY}`,
        "Content-Length": Buffer.byteLength(payload),
      },
    };

    const req = https.request(options, (res) => {
      let data = "";
      res.on("data", (chunk) => (data += chunk));
      res.on("end", () => {
        if (res.statusCode === 200 || res.statusCode === 201) {
          resolve(JSON.parse(data));
        } else {
          console.error("❌ Error Infobip:", data);
          reject(new Error(`Infobip error: ${res.statusCode}`));
        }
      });
    });

    req.on("error", reject);
    req.write(payload);
    req.end();
  });
}

module.exports = { sendWhatsAppMessage };
