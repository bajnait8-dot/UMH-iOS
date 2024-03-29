# UMH iOs
This is the repository for the UMH iOs app.

## Getting started
We have 2 directories on our project, one for the app and the other for the backend, the backend is a node.js server that will be used to store the data of the app and the app is the iOs app that will be used to interact with the server.
The app are built using Swift and the backend is built using Node.js.

## Prerequisites
- Xcode 12.5
- Node.js 14.17.0
- npm 6.14.13
- Cocoapods 1.10.1

## Installing
To install the app you need to clone the repository and then run the following commands:
```bash
cd UMH-iOs
pod install
```
Then you can open the project in Xcode and run it.

To install the backend you need to clone the repository and then run the following commands:
```bash
cd Backend
npm install
```
Then you can run the server with the following command:
```bash
npm run dev
```
You need to have a .env file with the following variables:
```bash
// JWT Authentication
USERNAME
SECRET_KEY
USER_ID

// Firebase cofiguration
FIREBASE_TYPE
FIREBASE_PROJECT_ID
FIREBASE_PRIVATE_KEY_ID
FIREBASE_PRIVATE_KEY
FIREBASE_CLIENT_EMAIL
FIREBASE_CLIENT_ID
FIREBASE_AUTH_URI
FIREBASE_TOKEN_URI
FIREBASE_AUTH_PROVIDER_X509_CERT_URL
FIREBASE_CLIENT_X509_CERT_URL
FIREBASE_UNIVERSE_DOMAIN
```

PLEASE, REMOVE THE // FROM THE .ENV FILE, THIS IS JUST FOR THE README
In order to get all the firebase configuration you need to create a new project in firebase and then go to the settings of the project and then to the service accounts tab, there you can generate a new private key and you will get a json file with all the configuration.