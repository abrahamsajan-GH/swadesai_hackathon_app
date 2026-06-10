const { Pool } = require('pg');
require('dotenv').config();

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
});

const init = async () => {
  try {
    console.log('Connecting to database...');
    await pool.query('BEGIN');

    console.log('Dropping existing tables...');
    await pool.query(`
      DROP TABLE IF EXISTS bookings;
      DROP TABLE IF EXISTS slots;
      DROP TABLE IF EXISTS venues;
      DROP TABLE IF EXISTS users;
    `);

    console.log('Creating tables...');
    await pool.query(`
      CREATE TABLE users (
        id VARCHAR(50) PRIMARY KEY,
        name VARCHAR(100) NOT NULL
      );

      CREATE TABLE venues (
        id SERIAL PRIMARY KEY,
        name VARCHAR(100) NOT NULL,
        address TEXT NOT NULL,
        image_url TEXT
      );

      CREATE TABLE slots (
        id SERIAL PRIMARY KEY,
        venue_id INTEGER REFERENCES venues(id) ON DELETE CASCADE,
        slot_date DATE NOT NULL,
        start_time TIME NOT NULL,
        end_time TIME NOT NULL,
        is_booked BOOLEAN DEFAULT FALSE,
        UNIQUE(venue_id, slot_date, start_time)
      );

      CREATE TABLE bookings (
        id SERIAL PRIMARY KEY,
        user_id VARCHAR(50) REFERENCES users(id) ON DELETE CASCADE,
        slot_id INTEGER REFERENCES slots(id) ON DELETE CASCADE UNIQUE,
        booking_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
    `);

    console.log('Seeding users...');
    await pool.query(`
      INSERT INTO users (id, name) VALUES 
      ('user_1', 'John Doe'),
      ('user_2', 'Jane Smith');
    `);

    console.log('Seeding venues...');
    const venuesResult = await pool.query(`
      INSERT INTO venues (name, address, image_url) VALUES 
      ('Smash Point Badminton', '123 Racket St, Sports City', 'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?w=500&auto=format&fit=crop&q=60'),
      ('Greenfield Turf', '456 Kickoff Ave, Sports City', 'https://images.unsplash.com/photo-1518605368461-1ee18244971c?w=500&auto=format&fit=crop&q=60'),
      ('Elite Courts', '789 Shuttle Way, Sports City', 'https://images.unsplash.com/photo-1622279457486-62dcc4a431d6?w=500&auto=format&fit=crop&q=60')
      RETURNING id;
    `);

    const venueIds = venuesResult.rows.map(row => row.id);

    console.log('Seeding slots...');
    const today = new Date();
    for (let dayOffset = 0; dayOffset < 7; dayOffset++) {
      const date = new Date(today);
      date.setDate(date.getDate() + dayOffset);
      const dateString = date.toISOString().split('T')[0];

      for (const venueId of venueIds) {
        for (let hour = 6; hour < 22; hour++) {
          const startTime = `${hour.toString().padStart(2, '0')}:00:00`;
          const endTime = `${(hour + 1).toString().padStart(2, '0')}:00:00`;
          
          await pool.query(`
            INSERT INTO slots (venue_id, slot_date, start_time, end_time) 
            VALUES ($1, $2, $3, $4)
          `, [venueId, dateString, startTime, endTime]);
        }
      }
    }

    await pool.query('COMMIT');
    console.log('Database initialization and seeding completed successfully.');
  } catch (err) {
    await pool.query('ROLLBACK');
    console.error('Error initializing database:', err);
  } finally {
    await pool.end();
  }
};

init();
