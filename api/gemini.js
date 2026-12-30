// Perantara ke Gemini. Kunci API hanya ada di server Vercel, tidak ikut ke browser.
const MODEL = process.env.GEMINI_MODEL || 'gemini-3.5-flash-lite';

module.exports = async function handler(req, res) {
  if (req.method !== 'POST') return res.status(405).json({ error: 'Gunakan POST' });

  const kunci = process.env.GEMINI_API_KEY;
  if (!kunci) return res.status(401).json({ error: 'GEMINI_API_KEY belum diisi' });

  const { system_instruction, contents } = req.body || {};
  if (!Array.isArray(contents) || JSON.stringify(req.body).length > 20000) {
    return res.status(400).json({ error: 'Permintaan tidak valid' });
  }

  try {
    const balasan = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent`,
      {
        method: 'POST',
        headers: { 'x-goog-api-key': kunci, 'Content-Type': 'application/json' },
        body: JSON.stringify({ system_instruction, contents }),
      },
    );
    res.status(balasan.status).json(await balasan.json());
  } catch (e) {
    res.status(502).json({ error: 'Gemini tidak bisa dihubungi' });
  }
};
