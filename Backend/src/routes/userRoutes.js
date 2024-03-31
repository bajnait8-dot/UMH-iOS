const express = require('express');
const router = express.Router();
const { verifyToken } = require('../middleware/authMiddleware');
const UserController = require('../controllers/userController');

/*
* Routes for the User model GET
*/
router.get('/getData', verifyToken, UserController.getData);
router.get('/newToken', UserController.generateToken);

/*
* Routes for the User model POST
*/
router.post('/insertEmails', verifyToken, UserController.insertEmails);
router.post('/registerUser', verifyToken, UserController.registerUser);
router.post('/refresh-token', UserController.refreshToken);
router.post('/sendRequests', UserController.sendRequests);

module.exports = router;
