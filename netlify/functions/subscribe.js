// netlify/functions/subscribe.js
//
// Recibe un email desde el formulario de newsletter del sitio
// y lo guarda en la tabla `subscribers` de la base Postgres.
//
// Requiere la variable de entorno DATABASE_URL configurada en
// Netlify (Site configuration -> Environment variables).

const { Client } = require('pg');

exports.handler = async (event) => {
  if (event.httpMethod !== 'POST') {
    return { statusCode: 405, body: JSON.stringify({ error: 'Método no permitido' }) };
  }

  let email;
  try {
    const body = JSON.parse(event.body || '{}');
    email = (body.email || '').trim().toLowerCase();
  } catch (err) {
    return { statusCode: 400, body: JSON.stringify({ error: 'JSON inválido' }) };
  }

  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  if (!email || !emailRegex.test(email)) {
    return { statusCode: 400, body: JSON.stringify({ error: 'Email inválido' }) };
  }

  const client = new Client({
    connectionString: process.env.DATABASE_URL,
    ssl: { rejectUnauthorized: false }, // necesario para Neon / Supabase
  });

  try {
    await client.connect();
    await client.query(
      `INSERT INTO subscribers (email) VALUES ($1)
       ON CONFLICT (email) DO NOTHING`,
      [email]
    );
    return {
      statusCode: 200,
      body: JSON.stringify({ ok: true, message: '¡Listo! Ya estás en la lista.' }),
    };
  } catch (err) {
    console.error('Error guardando suscriptor:', err);
    return {
      statusCode: 500,
      body: JSON.stringify({ error: 'No pudimos guardar tu email. Probá de nuevo en un rato.' }),
    };
  } finally {
    await client.end();
  }
};
