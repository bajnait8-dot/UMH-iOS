const { getFirestore } = require('firebase-admin/firestore');
const db = getFirestore();
const jwt = require('jsonwebtoken');
const UserModel = require('../models/userModel');
const { generateRandomId, generateRandomEmail, generateUID } = require('../helpers/helpers');
const axios = require('axios');

const UserController = {
    async getData(req, res, next) {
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
    },

    async insertEmails(req, res, next) {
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
    },

    async registerUser(req, res, next) {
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
    },

    async refreshToken(req, res, next) {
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
    },

    async generateToken(req, res, next) {
        try {
            const token = jwt.sign({}, process.env.SECRET_KEY, { expiresIn: '15m' });
            res.status(200).json({ BearerToken: token });
        } catch (error) {
            next(error);
        }
    },

    // EXPERIMENTAL FUNCTION
    async sendRequests() {
        const requests = [];
        const numRequests = 201;
        const url = 'http://localhost:3000/api/newToken';
        for (let i = 0; i < numRequests; i++) {
            requests.push(axios.post(url, {}));
        }
    
        try {
            const responses = await Promise.all(requests);
            console.log('Todas las solicitudes se completaron exitosamente.');
        } catch (error) {
            if (error.response) {
                console.error('Error de respuesta del servidor:', error.response.status, error.response.statusText);
            } else if (error.request) {
                console.error('No se recibió respuesta del servidor:', error.request);
            } else {
                console.error('Error:', error.message);
            }
        }
    }
};

module.exports = UserController;
