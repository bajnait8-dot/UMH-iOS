require('dotenv').config();

const express = require('express');
const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const jwt = require('jsonwebtoken');
const app = express();

const serviceAccount = require('../creds.json');

async function initializeFirebase() {
    initializeApp({
        credential: cert(serviceAccount)
    });
}

async function startServer() {
    await initializeFirebase();
    const db = getFirestore();
    function generateToken(req, res, next) {
        const user = { id: process.env.USER_ID, username: process.env.USERNAME };
        const token = jwt.sign(user, process.env.SECRET_KEY);

        req.token = token;
        next();
    }

    app.use(generateToken);
    const appRoutes = require('./app');
    app.use('/api', appRoutes);
    app.use((err, req, res, next) => {
        console.error(err.stack);
        res.status(500).send('Something went wrong!');
    });

    const port = process.env.PORT || 3000;
    app.listen(port, () => {
        console.log(`API Success on port: ${port}`);
    });
}

startServer();
