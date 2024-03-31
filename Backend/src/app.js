const express = require('express');
const rateLimit = require('express-rate-limit');
const app = express();
const routes = require('./routes/userRoutes');
const errorHandler = require('./middleware/errorHandler');

app.use(express.json());

app.use(errorHandler);

/**
 * Rate limiting middleware
 */
const limiter = rateLimit({
    windowMs: 6 * 60 * 60 * 1000,
    max: 200,
    message: 'Too many requests from this IP, please try again later.'
});
app.use(limiter);

// Routes
app.use('/', routes);

module.exports = app;
