const express = require('express');
const cors = require('cors');
const morgan = require('morgan');
const os = require('os');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;
const HOSTNAME = process.env.HOSTNAME || os.hostname();

// Simulated Database Inventory State
let ticketInventory = {
  total: 5000,
  sold: 3518,
  reservedSeats: [2, 5, 12, 17, 24, 28, 33]
};

// Middleware
app.use(cors());
app.use(express.json());
app.use(morgan('combined')); // Production-grade apache logging

// Add custom response header identifying which backend handled the request
app.use((req, res, next) => {
  res.setHeader('X-Backend-Host', HOSTNAME);
  next();
});

// Utility sleep to simulate DB transaction lock times under load
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

// ==========================================
// API ROUTES
// ==========================================

// Health Check Endpoint (High availability audit tool)
app.get('/api/health', (req, res) => {
  const freeMem = os.freemem();
  const totalMem = os.totalmem();
  const memoryUsagePercent = ((totalMem - freeMem) / totalMem * 100).toFixed(2);

  res.status(200).json({
    status: 'UP',
    timestamp: new Date().toISOString(),
    hostname: HOSTNAME,
    uptimeSeconds: Math.floor(process.uptime()),
    systemMetrics: {
      cpuCores: os.cpus().length,
      loadAverage: os.loadavg(),
      memoryUsage: `${memoryUsagePercent}%`
    }
  });
});

// Tickets Inventory Endpoint
app.get('/api/tickets', (req, res) => {
  res.status(200).json({
    available: ticketInventory.total - ticketInventory.sold,
    total: ticketInventory.total,
    sold: ticketInventory.sold,
    reservedSeats: ticketInventory.reservedSeats
  });
});

// Ticket Booking Endpoint (Simulates high-traffic writing database locks)
app.post('/api/book', async (req, res) => {
  const { seats } = req.body;

  if (!seats || !Array.isArray(seats) || seats.length === 0) {
    return res.status(400).json({
      error: 'Invalid Request',
      message: 'You must specify an array of seats to book.'
    });
  }

  if (seats.length > 4) {
    return res.status(400).json({
      error: 'Policy Violation',
      message: 'Maximum booking capacity is 4 tickets per request during High Traffic phases.'
    });
  }

  // Simulate transactional processing time (sleep 80ms - 150ms)
  // This simulates locking tables and performing credit card transactions
  const latency = Math.floor(Math.random() * 70) + 80;
  await sleep(latency);

  // Check seat availability
  const conflict = seats.some(seat => ticketInventory.reservedSeats.includes(seat));
  if (conflict) {
    return res.status(409).json({
      error: 'Concurrency conflict',
      message: 'One or more of the selected seats have already been booked by another transaction.'
    });
  }

  // Update State (Simulated db commit)
  ticketInventory.sold += seats.length;
  ticketInventory.reservedSeats.push(...seats);

  console.log(`[COMMIT] Booking success: Seats [${seats.join(', ')}] processed by node ${HOSTNAME} (Latency: ${latency}ms)`);

  res.status(201).json({
    message: 'Booking Successful',
    transactionId: `TX-${Math.random().toString(36).substr(2, 9).toUpperCase()}`,
    bookedSeats: seats,
    processedBy: HOSTNAME,
    latencyMs: latency,
    remainingTickets: ticketInventory.total - ticketInventory.sold
  });
});

// Error handling middleware
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({
    error: 'Internal Server Error',
    message: 'An unexpected processing error occurred on backend worker.',
    node: HOSTNAME
  });
});

// Start Server
app.listen(PORT, '0.0.0.0', () => {
  console.log(`==========================================`);
  console.log(` Concert Ticketing Backend API Running   `);
  console.log(` Node Name: ${HOSTNAME}                  `);
  console.log(` Port: ${PORT}                           `);
  console.log(` Mode: Production                        `);
  console.log(`==========================================`);
});
