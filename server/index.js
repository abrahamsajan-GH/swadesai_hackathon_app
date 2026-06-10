const express = require('express');
const cors = require('cors');
const db = require('./db');

const app = express();
app.use(cors());
app.use(express.json());

const PORT = process.env.PORT || 3000;

const authMiddleware = (req, res, next) => {
  const userId = req.headers['x-user-id'];
  if (!userId) {
    return res.status(401).json({ error: 'Unauthorized: X-User-Id header is required' });
  }
  req.userId = userId;
  next();
};

app.get('/venues', async (req, res) => {
  try {
    const result = await db.query('SELECT * FROM venues ORDER BY id ASC');
    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

app.get('/venues/:id/slots', async (req, res) => {
  const { id } = req.params;
  const { date } = req.query;

  if (!date) {
    return res.status(400).json({ error: 'date query parameter (YYYY-MM-DD) is required' });
  }

  try {
    const result = await db.query(
      'SELECT * FROM slots WHERE venue_id = $1 AND slot_date = $2 ORDER BY start_time ASC',
      [id, date]
    );
    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

app.post('/bookings', authMiddleware, async (req, res) => {
  const { slot_id } = req.body;
  if (!slot_id) {
    return res.status(400).json({ error: 'slot_id is required' });
  }

  const client = await db.pool.connect();
  try {
    await client.query('BEGIN');

    const slotRes = await client.query('SELECT * FROM slots WHERE id = $1 FOR UPDATE', [slot_id]);
    
    if (slotRes.rows.length === 0) {
      await client.query('ROLLBACK');
      return res.status(404).json({ error: 'Slot not found' });
    }

    if (slotRes.rows[0].is_booked) {
      await client.query('ROLLBACK');
      return res.status(409).json({ error: 'Slot already taken' });
    }

    await client.query('INSERT INTO bookings (user_id, slot_id) VALUES ($1, $2)', [req.userId, slot_id]);
    
    await client.query('UPDATE slots SET is_booked = TRUE WHERE id = $1', [slot_id]);

    await client.query('COMMIT');
    res.status(201).json({ message: 'Booking successful' });
  } catch (err) {
    await client.query('ROLLBACK');
    if (err.code === '23505') {
      return res.status(409).json({ error: 'Slot already taken' });
    }
    console.error(err);
    res.status(500).json({ error: 'Internal server error' });
  } finally {
    client.release();
  }
});

app.get('/users/:id/bookings', async (req, res) => {
  const { id } = req.params;
  
  try {
    const result = await db.query(`
      SELECT b.id as booking_id, b.booking_time, s.slot_date, s.start_time, s.end_time, v.name as venue_name, v.address, v.image_url
      FROM bookings b
      JOIN slots s ON b.slot_id = s.id
      JOIN venues v ON s.venue_id = v.id
      WHERE b.user_id = $1
      ORDER BY s.slot_date DESC, s.start_time DESC
    `, [id]);
    res.json(result.rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Internal server error' });
  }
});

app.delete('/bookings/:id', authMiddleware, async (req, res) => {
  const { id } = req.params;

  const client = await db.pool.connect();
  try {
    await client.query('BEGIN');

    const bookingRes = await client.query('SELECT * FROM bookings WHERE id = $1 FOR UPDATE', [id]);
    
    if (bookingRes.rows.length === 0) {
      await client.query('ROLLBACK');
      return res.status(404).json({ error: 'Booking not found' });
    }

    if (bookingRes.rows[0].user_id !== req.userId) {
      await client.query('ROLLBACK');
      return res.status(403).json({ error: 'Forbidden: You can only cancel your own bookings' });
    }

    const slotId = bookingRes.rows[0].slot_id;

    await client.query('DELETE FROM bookings WHERE id = $1', [id]);
    
    await client.query('UPDATE slots SET is_booked = FALSE WHERE id = $1', [slotId]);

    await client.query('COMMIT');
    res.json({ message: 'Booking cancelled successfully' });
  } catch (err) {
    await client.query('ROLLBACK');
    console.error(err);
    res.status(500).json({ error: 'Internal server error' });
  } finally {
    client.release();
  }
});

app.listen(PORT, () => {
  console.log(\`Server is running on port \${PORT}\`);
});
