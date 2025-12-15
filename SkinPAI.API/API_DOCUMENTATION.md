# SkinPAI API Documentation

## Base URL

```
Development: https://localhost:5001/api/v1
```

## Authentication

Most endpoints require JWT Bearer token authentication. Include the token in the Authorization header:

```
Authorization: Bearer {your_access_token}
```

## Getting Started

### 1. Register a New User (Guest)

**Endpoint:** `POST /api/v1/auth/register`

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "SecurePassword123!",
  "name": "John Doe",
  "phoneNumber": "+1234567890",
  "dateOfBirth": "1995-05-15"
}
```

**Response (201 Created):**
```json
{
  "success": true,
  "message": "Registration successful. Please verify your email.",
  "data": {
    "userId": "guid",
    "email": "user@example.com",
    "name": "John Doe",
    "membershipType": "Guest",
    "requiresEmailVerification": true
  }
}
```

### 2. Create Account with Membership

**Endpoint:** `POST /api/v1/auth/create-account`

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "SecurePassword123!",
  "confirmPassword": "SecurePassword123!",
  "firstName": "John",
  "lastName": "Doe",
  "phoneNumber": "+1234567890",
  "dateOfBirth": "1995-05-15",
  "agreedToTerms": true,
  "membershipTier": "Member",
  "billingPeriod": "yearly"
}
```

**Response (201 Created):**
```json
{
  "success": true,
  "message": "Account created successfully",
  "data": {
    "userId": "guid",
    "email": "user@example.com",
    "name": "John Doe",
    "membershipType": "Member",
    "scansAvailable": 5,
    "maxScans": 5,
    "accessToken": "eyJhbGciOiJIUzI1NiIs...",
    "refreshToken": "refresh_token_here",
    "expiresAt": "2024-12-15T12:30:00Z",
    "subscription": {
      "subscriptionId": "guid",
      "planType": "Member",
      "billingCycle": "Yearly",
      "amount": 79.99,
      "status": "Active",
      "startDate": "2024-12-15T00:00:00Z",
      "endDate": "2025-12-15T00:00:00Z"
    },
    "requiresQuestionnaireCompletion": true
  }
}
```

### 3. Login

**Endpoint:** `POST /api/v1/auth/login`

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "SecurePassword123!",
  "deviceInfo": "iPhone 15 Pro, iOS 17.2"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "accessToken": "eyJhbGciOiJIUzI1NiIs...",
    "refreshToken": "refresh_token_here",
    "expiresAt": "2024-12-15T12:30:00Z",
    "tokenType": "Bearer"
  }
}
```

## Test Users

The following test users are seeded in the database:

| Email | Password | Membership Type |
|-------|----------|----------------|
| guest@test.com | Test123! | Guest |
| member@test.com | Test123! | Member |
| pro@test.com | Test123! | Pro |

## Core Endpoints

### User Management

#### Get Current User Profile
- **Endpoint:** `GET /api/v1/users/me`
- **Auth:** Required
- **Response:** User profile with membership details

#### Update Profile
- **Endpoint:** `PUT /api/v1/users/me`
- **Auth:** Required
- **Request Body:**
```json
{
  "name": "Updated Name",
  "phoneNumber": "+1234567890",
  "dateOfBirth": "1995-05-15"
}
```

#### Upload Profile Image
- **Endpoint:** `POST /api/v1/users/me/profile-image`
- **Auth:** Required
- **Content-Type:** `multipart/form-data`
- **Body:** `image` (file)

### Skin Scanning

#### Check Scan Availability
- **Endpoint:** `GET /api/v1/scans/availability`
- **Auth:** Required
- **Response:**
```json
{
  "success": true,
  "data": {
    "canScan": true,
    "scansUsedToday": 0,
    "scansRemaining": 1,
    "maxScans": 1,
    "membershipType": "Guest",
    "resetTime": "2024-12-16T00:00:00Z",
    "isUnlimited": false
  }
}
```

#### Upload Scan
- **Endpoint:** `POST /api/v1/scans`
- **Auth:** Required
- **Content-Type:** `multipart/form-data`
- **Body:**
  - `image` (file, required)
  - `actualAge` (int, optional)

**Response (202 Accepted):**
```json
{
  "success": true,
  "message": "Scan uploaded. Processing started.",
  "data": {
    "scanId": "guid",
    "status": "Processing",
    "estimatedCompletionTime": "2024-12-15T12:35:00Z"
  }
}
```

#### Get Scan Result
- **Endpoint:** `GET /api/v1/scans/{scanId}`
- **Auth:** Required
- **Response:** Full scan analysis with metrics and recommendations

#### Get Scan History
- **Endpoint:** `GET /api/v1/scans/history?page=1&pageSize=20`
- **Auth:** Required
- **Note:** Only available for Member and Pro users

### Products

#### Get All Products
- **Endpoint:** `GET /api/v1/products?page=1&pageSize=24&category=Serum`
- **Auth:** Optional
- **Query Parameters:**
  - `page` (int, default: 1)
  - `pageSize` (int, default: 24)
  - `category` (string, optional)

#### Get Product Details
- **Endpoint:** `GET /api/v1/products/{productId}`
- **Auth:** Optional

#### Get Product Reviews
- **Endpoint:** `GET /api/v1/products/{productId}/reviews?page=1&pageSize=10`
- **Auth:** Optional

#### Get Recommendations
- **Endpoint:** `GET /api/v1/products/recommendations?scanId={guid}`
- **Auth:** Required

### Community

#### Get Feed
- **Endpoint:** `GET /api/v1/community/feed?filter=all&page=1&pageSize=20`
- **Auth:** Required
- **Query Parameters:**
  - `filter`: `all`, `following`, `trending`
  - `page`, `pageSize`

#### Get Post
- **Endpoint:** `GET /api/v1/community/posts/{postId}`
- **Auth:** Required

#### Like Post
- **Endpoint:** `POST /api/v1/community/posts/{postId}/like`
- **Auth:** Required

#### Comment on Post
- **Endpoint:** `POST /api/v1/community/posts/{postId}/comments`
- **Auth:** Required
- **Request Body:**
```json
{
  "commentText": "Great skincare tips!"
}
```

### Subscriptions

#### Get Plans
- **Endpoint:** `GET /api/v1/subscriptions/plans`
- **Auth:** Not required
- **Response:** List of all available subscription plans

#### Get Current Subscription
- **Endpoint:** `GET /api/v1/subscriptions/current`
- **Auth:** Required

### Wallet

#### Get Wallet Balance
- **Endpoint:** `GET /api/v1/wallet`
- **Auth:** Required

#### Get Transaction History
- **Endpoint:** `GET /api/v1/wallet/transactions?page=1&pageSize=20`
- **Auth:** Required

### Notifications

#### Get Notifications
- **Endpoint:** `GET /api/v1/notifications?unreadOnly=false&page=1&pageSize=20`
- **Auth:** Required

#### Mark as Read
- **Endpoint:** `PUT /api/v1/notifications/{notificationId}/read`
- **Auth:** Required

## Error Responses

All endpoints return errors in the following format:

```json
{
  "success": false,
  "message": "Error message",
  "errors": [
    {
      "field": "email",
      "message": "Email is required",
      "code": "REQUIRED"
    }
  ],
  "traceId": "trace-id",
  "timestamp": "2024-12-15T12:00:00Z"
}
```

## HTTP Status Codes

- `200 OK` - Success
- `201 Created` - Resource created
- `202 Accepted` - Request accepted for processing
- `400 Bad Request` - Invalid request
- `401 Unauthorized` - Authentication required
- `403 Forbidden` - Access denied
- `404 Not Found` - Resource not found
- `500 Internal Server Error` - Server error

## Rate Limiting

- General API: 60 requests per minute
- Authentication endpoints: 10 requests per hour
- Scan upload: 5 requests per minute

## Testing with Swagger

1. Start the API project
2. Navigate to `https://localhost:5001` (Swagger UI is at root)
3. Click "Authorize" button
4. Enter: `Bearer {your_access_token}`
5. Test endpoints directly from Swagger UI

## Testing with Postman

1. Import the collection (create from endpoints above)
2. Set base URL: `https://localhost:5001/api/v1`
3. For authenticated endpoints:
   - Login first to get access token
   - Set Authorization header: `Bearer {token}`

## Notes

- All dates are in UTC
- All monetary values are in USD
- Image uploads are currently simulated (blob storage integration pending)
- Payment processing is simplified (Stripe integration pending)
- Email verification is stubbed (email service integration pending)

