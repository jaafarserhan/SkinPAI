# SkinPAI CMS - Content Management System

A comprehensive admin panel for managing the SkinPAI mobile application data, built with ASP.NET Core MVC and AdminLTE.

## Features

### ✅ Authentication & Security
- Cookie-based authentication
- Admin-only access control
- Secure login/logout
- Session management

### ✅ User Management
- View all users with search, filter, and sort
- Create, edit, and delete users
- User details view with profile information
- Toggle user active status
- Filter by role (guest, member, pro, admin)
- Filter by status (active/inactive)

### ✅ Product Management
- View all products with search, filter, and sort
- Create, edit, and delete products
- Product details view with images and attributes
- Filter by category, brand, and status
- Toggle product active/featured status
- Manage product ratings and reviews

### ✅ Scan Management
- View all skin scans
- Scan details with parameters and analysis
- Filter by user, status, and date
- View scan quality and AI model version
- Track scan parameters and trends

### ✅ Content Moderation
- Moderation queue for auto-flagged content
- Reported content management
- Approve/reject content
- Filter by status and content type
- Confidence score indicators

### ✅ Dashboard
- Application statistics overview
- Quick access to key metrics
- Recent activity monitoring

## Getting Started

### Prerequisites
- .NET 9.0 SDK
- SQL Server (LocalDB or full instance)
- Visual Studio 2022 or VS Code

### Installation

1. **Clone the repository:**
   ```bash
   cd SkinPAI.CMS
   ```

2. **Update connection string:**
   Edit `appsettings.json`:
   ```json
   {
     "ConnectionStrings": {
       "DefaultConnection": "Server=localhost;Database=SkinPAI;Integrated Security=true;TrustServerCertificate=true;"
     }
   }
   ```

3. **Restore packages:**
   ```bash
   dotnet restore
   ```

4. **Build the project:**
   ```bash
   dotnet build
   ```

5. **Run the application:**
   ```bash
   dotnet run
   ```

6. **Access the CMS:**
   - Navigate to: `http://localhost:5000` or `https://localhost:5001`
   - Login with:
     - Email: `admin@skinpai.com`
     - Password: `admin123`

## Default Admin Account

- **Email:** `admin@skinpai.com`
- **Password:** `admin123`
- **Role:** `admin`

The admin user is automatically created in the database on first run.

## Project Structure

```
SkinPAI.CMS/
├── Controllers/          # MVC Controllers
│   ├── AuthController.cs
│   ├── DashboardController.cs
│   ├── UsersController.cs
│   ├── ProductsController.cs
│   ├── ScansController.cs
│   └── ModerationController.cs
├── Views/               # Razor Views
│   ├── Auth/
│   ├── Dashboard/
│   ├── Users/
│   ├── Products/
│   ├── Scans/
│   └── Moderation/
├── Models/             # Entity Models
├── Data/               # DbContext
│   └── ApplicationDbContext.cs
├── Attributes/         # Custom Attributes
│   └── AuthorizeAdminAttribute.cs
└── Program.cs          # Application Entry Point
```

## Technologies Used

- **ASP.NET Core MVC 9.0** - Web framework
- **Entity Framework Core 9.0** - ORM
- **SQL Server** - Database
- **AdminLTE 3.2** - Admin dashboard template
- **jQuery DataTables** - Table enhancements
- **Font Awesome** - Icons

## Features in Detail

### Search & Filter
All list pages support:
- **Search:** Text search across relevant fields
- **Filter:** Dropdown filters for categories, status, etc.
- **Sort:** Click column headers to sort
- **Pagination:** DataTables pagination

### CRUD Operations
- **Create:** Add new records with validation
- **Read:** View details with related data
- **Update:** Edit existing records
- **Delete:** Soft delete (set IsActive = false)

### Responsive Design
- Mobile-friendly layout
- Responsive tables
- Touch-friendly buttons
- Adaptive navigation

## Security

- All admin routes require authentication
- Admin role verification
- CSRF protection on forms
- Secure password storage (SHA256 - upgrade for production)
- Session timeout (8 hours, sliding expiration)

## Troubleshooting

### Database Connection Issues
- Verify SQL Server is running
- Check connection string in `appsettings.json`
- Ensure database `SkinPAI` exists

### Login Issues
- Verify admin user exists in database
- Check password hash matches (SHA256 of "admin123")
- Clear browser cookies if session issues occur

### Build Errors
- Ensure .NET 9.0 SDK is installed
- Run `dotnet restore` to restore packages
- Check for file locks (stop running application)

## License

This project is part of the SkinPAI application suite.
