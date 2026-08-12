// netlify/functions/products.js
//
// Devuelve los productos activos (opcionalmente filtrados por
// categoría) desde la base Postgres. Pensada para reemplazar,
// más adelante, la grilla de productos "hardcodeada" del HTML
// por datos reales.
//
// Uso: GET /.netlify/functions/products
//      GET /.netlify/functions/products?category=hogar-deco
//      GET /.netlify/functions/products?featured=true

const { Client } = require('pg');

exports.handler = async (event) => {
  if (event.httpMethod !== 'GET') {
    return { statusCode: 405, body: JSON.stringify({ error: 'Método no permitido' }) };
  }

  const { category, featured } = event.queryStringParameters || {};

  const client = new Client({
    connectionString: process.env.DATABASE_URL,
    ssl: { rejectUnauthorized: false },
  });

  try {
    await client.connect();

    let query = `
      SELECT p.id, p.name, p.description, p.price_cents, p.compare_at_cents,
             p.image_url, p.is_featured, c.name AS category_name, c.slug AS category_slug
      FROM products p
      LEFT JOIN categories c ON c.id = p.category_id
      WHERE p.is_active = true
    `;
    const params = [];

    if (category) {
      params.push(category);
      query += ` AND c.slug = $${params.length}`;
    }
    if (featured === 'true') {
      query += ` AND p.is_featured = true`;
    }

    query += ' ORDER BY p.created_at DESC LIMIT 60';

    const result = await client.query(query, params);

    return {
      statusCode: 200,
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ products: result.rows }),
    };
  } catch (err) {
    console.error('Error obteniendo productos:', err);
    return { statusCode: 500, body: JSON.stringify({ error: 'Error al obtener productos' }) };
  } finally {
    await client.end();
  }
};
