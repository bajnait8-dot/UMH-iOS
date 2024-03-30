const express = require('express');
const rateLimit = require('express-rate-limit');
const { getFirestore } = require('firebase-admin/firestore');
const app = express();
const jwt = require('jsonwebtoken');
const UserModel = require('./models/userModel');
const db = getFirestore();

app.use(express.json());

/*
    Middleware to generate a token and methods
*/
// Auth middleware
function verifyToken(req, res, next) {
    const token = req.headers['authorization'];
    if (!token) {
        return res.status(401).json({ message: 'Token not provided' });
    }

    jwt.verify(token, process.env.SECRET_KEY, (err, decoded) => {
        if (err) {
            return res.status(401).json({ message: 'Invalid token' });
        }
        req.decoded = decoded;
        next();
    });
}

function generateRandomId() {
    return Math.random().toString(36).substring(7);
}

function generateRandomEmail() {
    return `user${Math.floor(Math.random() * 10000)}@example.com`;
}

function generateUID(length) {
    const characters = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    let uid = '';
    for (let i = 0; i < length; i++) {
        uid += characters.charAt(Math.floor(Math.random() * characters.length));
    }
    return uid;
}

// Error management middleware
app.use((err, req, res, next) => {
    console.error(err.stack);
    res.status(500).json({ message: 'Something went wrong with error: ', error: err.message });
});

/**
 * Rate limiting middleware
 */
const limiter = rateLimit({
    // Block IP 6 hours after 200 requests
    windowMs: 6 * 60 * 60 * 1000,
    max: 200,
    message: 'Too many requests from this IP, please try again later.'
});
app.use(limiter);

/**
 * Routes for the API
 */
app.get('/test', (req, res) => {
    res.status(200).send('API Success!');
});

app.get('/newToken', (req, res) => {
    const tokenResponse = { BearerToken: req.token };
    res.status(200).json(tokenResponse);
});

app.get('/getData', verifyToken, async (req, res, next) => {
    try {
        const collections = await db.listCollections();
        const allData = {};
        for await (const collection of collections) {
            const collectionData = await collection.get();
            const docs = [];
            collectionData.forEach(doc => {
                const docId = doc.id;
                const docData = doc.data();
                const dataWithId = { ...docData, id: docId };
                docs.push(dataWithId);
            });
            allData[collection.id] = docs;
        }
        res.status(200).json(allData);
    } catch (error) {
        next(error);
    }
});


app.post('/insertEmails', verifyToken, async (req, res, next) => {
    try {
        const batch = db.batch();
        const emailCollectionRef = db.collection('emails');
        for (let i = 0; i < 100; i++) {
            const randomId = generateRandomId();
            const randomEmail = generateRandomEmail();
            const docRef = emailCollectionRef.doc(randomId);
            batch.set(docRef, {
                verified: true,
                email: randomEmail
            });
        }
        await batch.commit();
        res.status(200).json({ message: 'Successfully inserted data' });
    } catch (error) {
        next(error);
    }
});

app.post('/registerUser', verifyToken, async (req, res, next) => {
    try {
        const { 
            name, phone, email, password, pin, pushTokenAPN, platform } = req.body;
        const uid = generateUID(20);
        const mobileUserCollectionRef = db.collection('mobile_user');
        await mobileUserCollectionRef.doc(uid).set({
            name,
            phone,
            email,
            password,
            pin,
            pushTokenAPN,
            platform
        });
        res.status(201).json({ uid });
    } catch (error) {
        next(error);
    }
});

app.post('/refresh-token', async (req, res, next) => {
    try {
        const refreshToken = req.body.refreshToken;
        if (!refreshToken) {
            return res.status(400).json({ message: 'Refresh token is required' });
        }
        jwt.verify(refreshToken, process.env.REFRESH_TOKEN_SECRET, (err, decoded) => {
            if (err) {
                return res.status(401).json({ message: 'Invalid refresh token' });
            }
            UserModel.findOne({ email: decoded.email }, (err, user) => {
                if (err) {
                    return res.status(500).json({ message: 'Error finding user' });
                }

                if (!user) {
                    return res.status(404).json({ message: 'User not found' });
                }
                const accessToken = jwt.sign({ email: user.email }, process.env.ACCESS_TOKEN_SECRET, { expiresIn: '15m' });

                res.status(200).json({ accessToken });
            });
        });
    } catch (error) {
        next(error);
    }
});

module.exports = app;
