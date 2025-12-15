using Microsoft.EntityFrameworkCore;
using SkinPAI.API.Models;

namespace SkinPAI.API.Data;

public static class DbSeeder
{
    public static async Task SeedAsync(ApplicationDbContext context)
    {
        // Ensure database is created
        await context.Database.EnsureCreatedAsync();

        // Seed Brands
        if (!await context.Brands.AnyAsync())
        {
            var brands = new[]
            {
                new Brand { Id = Guid.NewGuid(), Name = "CeraVe", IsVerified = true, CreatedAt = DateTime.UtcNow },
                new Brand { Id = Guid.NewGuid(), Name = "Neutrogena", IsVerified = true, CreatedAt = DateTime.UtcNow },
                new Brand { Id = Guid.NewGuid(), Name = "La Roche-Posay", IsVerified = true, CreatedAt = DateTime.UtcNow },
                new Brand { Id = Guid.NewGuid(), Name = "The Ordinary", IsVerified = true, CreatedAt = DateTime.UtcNow },
                new Brand { Id = Guid.NewGuid(), Name = "Paula's Choice", IsVerified = true, CreatedAt = DateTime.UtcNow }
            };

            context.Brands.AddRange(brands);
            await context.SaveChangesAsync();
        }

        // Seed Categories
        if (!await context.Categories.AnyAsync())
        {
            var categories = new[]
            {
                new Category { Id = Guid.NewGuid(), Name = "Cleanser", DisplayOrder = 1 },
                new Category { Id = Guid.NewGuid(), Name = "Serum", DisplayOrder = 2 },
                new Category { Id = Guid.NewGuid(), Name = "Moisturizer", DisplayOrder = 3 },
                new Category { Id = Guid.NewGuid(), Name = "Sunscreen", DisplayOrder = 4 },
                new Category { Id = Guid.NewGuid(), Name = "Toner", DisplayOrder = 5 }
            };

            context.Categories.AddRange(categories);
            await context.SaveChangesAsync();
        }

        // Seed Products
        if (!await context.Products.AnyAsync())
        {
            var brands = await context.Brands.ToListAsync();
            var categories = await context.Categories.ToListAsync();

            var products = new[]
            {
                new Product
                {
                    Id = Guid.NewGuid(),
                    BrandId = brands.First(b => b.Name == "CeraVe").Id,
                    CategoryId = categories.First(c => c.Name == "Cleanser").Id,
                    Name = "CeraVe Foaming Facial Cleanser",
                    Description = "Gentle foaming cleanser for normal to oily skin",
                    Price = 14.99m,
                    OriginalPrice = 18.99m,
                    DiscountPercentage = 21,
                    Rating = 4.5m,
                    ReviewCount = 1234,
                    ImageUrl = "https://example.com/cerave-cleanser.jpg",
                    ShopUrl = "https://example.com/shop/cerave-cleanser",
                    InStock = true,
                    IsActive = true,
                    CreatedAt = DateTime.UtcNow
                },
                new Product
                {
                    Id = Guid.NewGuid(),
                    BrandId = brands.First(b => b.Name == "The Ordinary").Id,
                    CategoryId = categories.First(c => c.Name == "Serum").Id,
                    Name = "The Ordinary Niacinamide 10% + Zinc 1%",
                    Description = "High-strength vitamin and mineral blemish formula",
                    Price = 5.90m,
                    Rating = 4.7m,
                    ReviewCount = 5678,
                    ImageUrl = "https://example.com/ordinary-niacinamide.jpg",
                    ShopUrl = "https://example.com/shop/ordinary-niacinamide",
                    InStock = true,
                    IsActive = true,
                    CreatedAt = DateTime.UtcNow
                },
                new Product
                {
                    Id = Guid.NewGuid(),
                    BrandId = brands.First(b => b.Name == "La Roche-Posay").Id,
                    CategoryId = categories.First(c => c.Name == "Sunscreen").Id,
                    Name = "La Roche-Posay Anthelios Ultra Light SPF 60",
                    Description = "Ultra-lightweight sunscreen with broad spectrum protection",
                    Price = 19.99m,
                    Rating = 4.6m,
                    ReviewCount = 2345,
                    ImageUrl = "https://example.com/lrp-sunscreen.jpg",
                    ShopUrl = "https://example.com/shop/lrp-sunscreen",
                    InStock = true,
                    IsActive = true,
                    CreatedAt = DateTime.UtcNow
                }
            };

            context.Products.AddRange(products);
            await context.SaveChangesAsync();
        }

        // Seed Test Users
        if (!await context.Users.AnyAsync())
        {
            var testUsers = new[]
            {
                new User
                {
                    Id = Guid.NewGuid(),
                    Email = "guest@test.com",
                    PasswordHash = BCrypt.Net.BCrypt.HashPassword("Test123!", BCrypt.Net.BCrypt.GenerateSalt()),
                    Name = "Test Guest",
                    MembershipType = "Guest",
                    MaxScans = 1,
                    IsEmailVerified = true,
                    CreatedAt = DateTime.UtcNow
                },
                new User
                {
                    Id = Guid.NewGuid(),
                    Email = "member@test.com",
                    PasswordHash = BCrypt.Net.BCrypt.HashPassword("Test123!", BCrypt.Net.BCrypt.GenerateSalt()),
                    Name = "Test Member",
                    MembershipType = "Member",
                    MaxScans = 5,
                    IsEmailVerified = true,
                    CreatedAt = DateTime.UtcNow
                },
                new User
                {
                    Id = Guid.NewGuid(),
                    Email = "pro@test.com",
                    PasswordHash = BCrypt.Net.BCrypt.HashPassword("Test123!", BCrypt.Net.BCrypt.GenerateSalt()),
                    Name = "Test Pro",
                    MembershipType = "Pro",
                    MaxScans = 9999,
                    IsEmailVerified = true,
                    CreatedAt = DateTime.UtcNow
                }
            };

            context.Users.AddRange(testUsers);
            await context.SaveChangesAsync();
        }
    }
}

