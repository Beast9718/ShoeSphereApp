# ShoeSphere Flutter App – TODO

A Flutter mobile client for the ShoeSphere FastAPI backend.

---

## Project Setup

* [x] Create Flutter project
* [x] Setup project folder structure
* [x] Add required dependencies
* [x] Configure base API URL
* [x] Create reusable API client
* [x] Setup token storage (flutter_secure_storage)

---

## Dependencies

* [x] http
* [x] flutter_secure_storage
* [x] provider / riverpod
* [x] cached_network_image
* [x] flutter_rating_bar
* [x] go_router

---

# Authentication Module

## UI Screens

* [x] Splash Screen
* [x] Login Screen
* [x] Signup Screen
* [x] Email Verification Screen
* [x] Forgot Password Screen
* [x] Reset Password Screen

## API Integration

### Signup

Endpoint: POST /api/v1/auth/signup

* [x] Create signup form
* [x] Connect signup API
* [x] Handle validation errors
* [x] Show verification message

### Email Verification

Endpoint: GET /api/v1/auth/verify/{token}

* [x] Show "check email" message
* [x] Handle verification success

### Login

Endpoint: POST /api/v1/auth/login

* [x] Create login form
* [x] Store access token securely
* [x] Navigate to home screen

### Token Refresh

Endpoint: GET /api/v1/auth/refresh_token

* [x] Implement token refresh logic

### Logout

Endpoint: GET /api/v1/auth/logout

* [x] Revoke token
* [x] Delete stored token
* [x] Redirect to login

### Password Reset

Request Reset
Endpoint: POST /api/v1/auth/password-reset-request

* [x] Create forgot password screen
* [x] Send reset email

Confirm Reset
Endpoint: POST /api/v1/auth/password-reset-confirm/{token}

* [x] Create reset password screen
* [x] Submit new password

---

# Shoes Module (CRUD)

## UI Screens

* [x] Home screen (shoe list)
* [x] Shoe detail screen
* [x] Add shoe screen
* [x] Edit shoe screen

## API Integration

### Get All Shoes

GET /api/v1/shoes/

* [x] Fetch shoes
* [x] Display shoe cards

### Get Shoe Detail

GET /api/v1/shoes/{shoe_uid}

* [x] Display shoe details
* [x] Display reviews

### Create Shoe

POST /api/v1/shoes/

* [x] Create shoe form
* [x] Submit to API

### Update Shoe

PATCH /api/v1/shoes/{shoe_uid}

* [x] Edit shoe screen
* [x] Update data

### Delete Shoe

DELETE /api/v1/shoes/{shoe_uid}

* [x] Delete button
* [x] Confirmation dialog

---

# Reviews Module

## Features

* [ ] Show reviews on shoe detail page
* [ ] Add review form
* [ ] Delete review option

## API Integration

Add Review
POST /api/v1/reviews/shoe/{shoe_uid}

* [ ] Submit rating and review text

Get Reviews
GET /api/v1/reviews/

* [ ] Display review list

Delete Review
DELETE /api/v1/reviews/{review_uid}

* [ ] Allow user to delete review

---

# Account / Profile Module

## UI Screens

* [ ] Profile screen
* [ ] User shoes list
* [ ] User reviews list

## API Integration

Get Current User
GET /api/v1/auth/me

* [ ] Display user information
* [ ] Display user's shoes
* [ ] Display user's reviews

---

# App Features

* [ ] Loading indicators
* [ ] Error handling
* [ ] Form validation
* [ ] Token expiration handling
* [ ] Auto login using stored token
* [ ] Logout on token expiry

---

# UI Enhancements

* [ ] Shoe cards
* [ ] Review cards
* [ ] Rating stars
* [ ] Clean product list layout
* [ ] Responsive UI

---

# Testing

* [ ] Test signup flow
* [ ] Test login flow
* [ ] Test email verification
* [ ] Test shoe CRUD
* [ ] Test reviews
* [ ] Test logout

---

# Final Steps

* [ ] Clean project structure
* [ ] Add screenshots
* [ ] Write README.md
* [ ] Publish GitHub repository
* [ ] Build APK for testing

---

# Possible Future Features

* [ ] Search shoes
* [ ] Filter by category
* [ ] Pagination
* [ ] Wishlist
* [ ] Cart system
* [ ] Dark mode
