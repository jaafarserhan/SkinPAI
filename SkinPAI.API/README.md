# SkinPAI API

Complete backend API for the SkinPAI skincare application.

## Features

- ✅ User Authentication & Authorization (JWT)
- ✅ User Management (Guest, Member, Pro tiers)
- ✅ Skin Analysis & Scanning
- ✅ Product Catalog & Recommendations
- ✅ Community & Social Features
- ✅ Subscriptions & Payments
- ✅ Wallet & Transactions
- ✅ Notifications
- ✅ Analytics (Pro members)

## Tech Stack

- .NET 8.0
- ASP.NET Core Web API
- Entity Framework Core 8.0
- SQL Server
- JWT Authentication
- Swagger/OpenAPI

## Getting Started

### Prerequisites

- .NET 8.0 SDK
- SQL Server (LocalDB or full instance)
- Visual Studio 2022 or VS Code

### Setup

1. **Update Connection String**

   Edit `appsettings.json`:
   ```json
   {
     "ConnectionStrings": {
       "DefaultConnection": "Server=localhost;Database=SkinPAI;Integrated Security=true;TrustServerCertificate=true;"
     }
   }
   ```

2. **Update JWT Secret**

   Edit `appsettings.json` and change the JWT secret:
   ```json
   {
     "JwtSettings": {
       "Secret": "YourSuperSecretKeyForJWTTokenGenerationMustBeAtLeast32CharactersLong!"
     }
   }
   ```

3. **Run the Application**

   ```bash
   cd SkinPAI.API
   dotnet run
   ```

4. **Access Swagger UI**

   Navigate to: `https://localhost:5001` (or the port shown in console)

   The database will be automatically created and seeded with test data on first run.

## Test Users

The following test users are automatically created:

| Email | Password | Membership Type |
|-------|----------|----------------|
| guest@test.com | Test123! | Guest (1 scan/day) |
| member@test.com | Test123! | Member (5 scans total) |
| pro@test.com | Test123! | Pro (Unlimited scans) |

## API Endpoints

### Authentication

- `POST /api/v1/auth/register` - Register new user (Guest)
- `POST /api/v1/auth/create-account` - Create account with membership
- `POST /api/v1/auth/login` - Login
- `POST /api/v1/auth/refresh` - Refresh token
- `POST /api/v1/auth/logout` - Logout

### Users

- `GET /api/v1/users/me` - Get current user profile
- `PUT /api/v1/users/me` - Update profile
- `POST /api/v1/users/me/profile-image` - Upload profile image

### Scans

- `GET /api/v1/scans/availability` - Check scan availability
- `POST /api/v1/scans` - Upload scan image
- `GET /api/v1/scans/{scanId}` - Get scan result
- `GET /api/v1/scans/history` - Get scan history (Member/Pro only)
- `DELETE /api/v1/scans/{scanId}` - Delete scan

### Products

- `GET /api/v1/products` - Get all products
- `GET /api/v1/products/{productId}` - Get product details
- `GET /api/v1/products/{productId}/reviews` - Get product reviews
- `GET /api/v1/products/recommendations` - Get recommendations

### Community

- `GET /api/v1/community/feed` - Get community feed
- `GET /api/v1/community/posts/{postId}` - Get post details
- `POST /api/v1/community/posts/{postId}/like` - Like/unlike post
- `POST /api/v1/community/posts/{postId}/comments` - Comment on post

### Subscriptions

- `GET /api/v1/subscriptions/plans` - Get all plans
- `GET /api/v1/subscriptions/current` - Get current subscription

### Wallet

- `GET /api/v1/wallet` - Get wallet balance
- `GET /api/v1/wallet/transactions` - Get transaction history

### Notifications

- `GET /api/v1/notifications` - Get notifications
- `PUT /api/v1/notifications/{notificationId}/read` - Mark as read

## Database Schema

The API uses Entity Framework Core with Code First migrations. The database is automatically created on first run.

### Key Tables

- **Users** - User accounts with membership tiers
- **UserSkinProfiles** - Skin questionnaire data
- **ScanResults** - Skin scan analysis results
- **Products** - Product catalog
- **CreatorStations** - Pro member creator stations
- **Posts** - Community posts
- **Subscriptions** - User subscriptions
- **Transactions** - Payment transactions
- **Notifications** - User notifications

## Membership Tiers

| Feature | Guest | Member | Pro |
|---------|-------|--------|-----|
| Scan Limit | 1 scan/day | 5 scans total | Unlimited |
| Scan History | ❌ | ✅ | ✅ |
| Creator Station | ❌ | ❌ | ✅ |
| Analytics | ❌ | ❌ | ✅ |

## Authentication

The API uses JWT Bearer tokens. Include the token in the Authorization header:

```
Authorization: Bearer {your_access_token}
```

## Testing

### Using Swagger

1. Start the application
2. Navigate to `https://localhost:5001`
3. Click "Authorize" button
4. Login using `/api/v1/auth/login` endpoint
5. Copy the access token
6. Click "Authorize" in Swagger UI and enter: `Bearer {token}`
7. Test endpoints

### Using Postman

1. Import the API endpoints
2. Set base URL: `https://localhost:5001/api/v1`
3. Login to get access token
4. Set Authorization header: `Bearer {token}`

## Seed Data

The database is automatically seeded with:

- 5 Brands (CeraVe, Neutrogena, La Roche-Posay, The Ordinary, Paula's Choice)
- 5 Categories (Cleanser, Serum, Moisturizer, Sunscreen, Toner)
- 3 Sample Products
- 3 Test Users (Guest, Member, Pro)

## Project Structure

```
SkinPAI.API/
├── Controllers/          # API Controllers
├── Data/                # DbContext and Seeders
├── DTOs/                # Data Transfer Objects
├── Models/              # Entity Models
├── Services/            # Business Logic Services
├── Program.cs           # Application Entry Point
└── appsettings.json     # Configuration
```

## Configuration

### JWT Settings

```json
{
  "JwtSettings": {
    "Secret": "YourSecretKey",
    "Issuer": "SkinPAIAPI",
    "Audience": "SkinPAIApp",
    "AccessTokenExpirationMinutes": 30,
    "RefreshTokenExpirationDays": 30
  }
}
```

## Development Notes

### Pending Integrations

- [ ] Azure Blob Storage for image uploads
- [ ] Stripe payment processing
- [ ] Email service (SendGrid/Azure)
- [ ] AI/ML service for skin analysis
- [ ] Push notifications (Firebase)
- [ ] Content moderation service

### Current Limitations

- Image uploads are simulated (returns placeholder URLs)
- Payment processing is simplified (no actual Stripe integration)
- Email verification is stubbed
- AI analysis is simulated (returns mock data)

## API Documentation

See [API_DOCUMENTATION.md](./API_DOCUMENTATION.md) for detailed endpoint documentation.

## License

Copyright © 2024 SkinPAI. All rights reserved.

