# SocialShield

SocialShield is an AI-powered Facebook Page comment moderation system.

## Project Structure

- socialshield_app: Flutter mobile app
- socialshield_backend: Flask backend API

## Main Features

- Firebase Authentication
- Google Sign-In
- Facebook comments fetching
- AI sentiment/risk analysis
- Hide negative comments
- Moderation history with Firestore
- Backend health check
- Change password and delete account
- Professional Flutter dashboard UI

## Security

Sensitive credentials are not committed to GitHub.

Environment variables used by backend:

- PAGE_ACCESS_TOKEN
- PAGE_ID
- FIREBASE_SERVICE_ACCOUNT

## Backend Deployment

Build command:

pip install -r requirements.txt

Start command:

gunicorn app:app
