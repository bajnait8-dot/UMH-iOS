const express = require('express');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const app = express();
const jwt = require('jsonwebtoken');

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


// Middleware para manejar errores
app.use((err, req, res, next) => {
    console.error(err.stack);
    res.status(500).json({ message: 'Something went wrong!', error: err.message });
});


// Routes
app.get('/test', (req, res) => {
    res.status(200).send('API Success!');
});

app.get('/token', (req, res) => {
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


module.exports = app;
