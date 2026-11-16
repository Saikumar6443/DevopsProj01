using System.Diagnostics;
using System.Runtime.InteropServices;
using ItemsApp.Data;
using ItemsApp.Models;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

// Record startup timestamp for uptime calculation
var startTime = DateTime.UtcNow;

// 1. Configure Services
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// Configure CORS (allows external VM access if needed)
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAll", policy =>
    {
        policy.AllowAnyOrigin()
              .AllowAnyMethod()
              .AllowAnyHeader();
    });
});

// Configure Azure SQL Database via EF Core
var connectionString = builder.Configuration.GetConnectionString("AzureSql");
builder.Services.AddDbContext<AppDbContext>(options =>
{
    if (!string.IsNullOrWhiteSpace(connectionString) && !connectionString.Contains("<YOUR_SERVER_NAME>"))
    {
        options.UseSqlServer(connectionString);
    }
    else
    {
        // Fallback to in-memory temporary database until user configures Azure SQL connection string
        options.UseInMemoryDatabase("FallbackItemsDb");
    }
});

var app = builder.Build();

// 2. Initialize Database (Creates tables automatically on Azure SQL or in-memory)
using (var scope = app.Services.CreateScope())
{
    var services = scope.ServiceProvider;
    var logger = services.GetRequiredService<ILogger<Program>>();
    var db = services.GetRequiredService<AppDbContext>();

    try
    {
        logger.LogInformation("Ensuring database tables exist...");
        db.Database.EnsureCreated();
        logger.LogInformation("Database tables ready.");
    }
    catch (Exception ex)
    {
        logger.LogError(ex, "Failed to connect or initialize Azure SQL database. Please verify connection string in appsettings.json and Azure firewall rules.");
    }
}

// 3. Configure HTTP Pipeline
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI(c =>
    {
        c.SwaggerEndpoint("/swagger/v1/swagger.json", "Items API v1");
        c.RoutePrefix = "swagger";
    });
}

app.UseCors("AllowAll");

// Serve wwwroot/index.html when user navigates to root URL
app.UseDefaultFiles();
app.UseStaticFiles();

// 4. API Endpoints

// GET /api/system-info - Server & Database Telemetry (Perfect for DevOps & VM Demos)
app.MapGet("/api/system-info", async (AppDbContext db, IConfiguration config) =>
{
    var connStr = config.GetConnectionString("AzureSql") ?? string.Empty;
    var isSqlConfigured = !string.IsNullOrWhiteSpace(connStr) && !connStr.Contains("<YOUR_SERVER_NAME>");

    bool dbConnected = false;
    double dbLatencyMs = 0;
    string dbProvider = isSqlConfigured ? "Azure SQL Server" : "In-Memory Fallback";
    string dbMessage = string.Empty;
    int itemCount = 0;

    try
    {
        var sw = Stopwatch.StartNew();
        dbConnected = await db.Database.CanConnectAsync();
        if (dbConnected)
        {
            itemCount = await db.Items.CountAsync();
        }
        sw.Stop();
        dbLatencyMs = Math.Round(sw.Elapsed.TotalMilliseconds, 1);

        dbMessage = dbConnected
            ? (isSqlConfigured ? "Connected to Azure SQL Database" : "Using in-memory test database")
            : "Database unreachable";
    }
    catch (Exception ex)
    {
        dbConnected = false;
        dbMessage = ex.Message;
    }

    var uptime = DateTime.UtcNow - startTime;
    var process = Process.GetCurrentProcess();
    var memoryMb = Math.Round((double)process.WorkingSet64 / (1024 * 1024), 1);

    return Results.Ok(new
    {
        machineName = Environment.MachineName,
        os = RuntimeInformation.OSDescription,
        architecture = RuntimeInformation.OSArchitecture.ToString(),
        framework = RuntimeInformation.FrameworkDescription,
        serverTimeUtc = DateTime.UtcNow.ToString("yyyy-MM-dd HH:mm:ss 'UTC'"),
        uptime = $"{uptime.Days}d {uptime.Hours}h {uptime.Minutes}m {uptime.Seconds}s",
        memoryUsageMb = memoryMb,
        dbConfigured = isSqlConfigured,
        dbProvider = dbProvider,
        dbConnected = dbConnected,
        dbLatencyMs = dbLatencyMs,
        dbMessage = dbMessage,
        totalItems = itemCount
    });
});

// GET /api/health - Test connectivity
app.MapGet("/api/health", async (AppDbContext db, IConfiguration config) =>
{
    var connStr = config.GetConnectionString("AzureSql") ?? string.Empty;
    var isConfigured = !string.IsNullOrWhiteSpace(connStr) && !connStr.Contains("<YOUR_SERVER_NAME>");

    try
    {
        var canConnect = await db.Database.CanConnectAsync();
        return Results.Ok(new
        {
            configured = isConfigured,
            provider = isConfigured ? "Azure SQL Server" : "In-Memory Fallback",
            connected = canConnect,
            message = canConnect
                ? (isConfigured ? "Connected to Azure SQL Database!" : "Running on In-Memory Fallback.")
                : "Unable to reach database."
        });
    }
    catch (Exception ex)
    {
        return Results.Ok(new
        {
            configured = isConfigured,
            provider = isConfigured ? "Azure SQL Server" : "In-Memory Fallback",
            connected = false,
            message = $"Database error: {ex.Message}"
        });
    }
});

// GET /api/items - Retrieve all items with optional search and category filters
app.MapGet("/api/items", async (string? q, string? category, string? status, AppDbContext db) =>
{
    var query = db.Items.AsQueryable();

    if (!string.IsNullOrWhiteSpace(q))
    {
        var search = q.Trim().ToLower();
        query = query.Where(i => i.Name.ToLower().Contains(search) || (i.Description != null && i.Description.ToLower().Contains(search)));
    }

    if (!string.IsNullOrWhiteSpace(category) && category != "All")
    {
        query = query.Where(i => i.Category == category);
    }

    if (!string.IsNullOrWhiteSpace(status) && status != "All")
    {
        query = query.Where(i => i.Status == status);
    }

    var items = await query
        .OrderByDescending(i => i.Id)
        .ToListAsync();

    return Results.Ok(items);
});

// GET /api/items/{id} - Get single item
app.MapGet("/api/items/{id:int}", async (int id, AppDbContext db) =>
{
    var item = await db.Items.FindAsync(id);
    return item is not null ? Results.Ok(item) : Results.NotFound(new { error = $"Item with ID #{id} not found." });
});

// POST /api/items - Add a new item
app.MapPost("/api/items", async (CreateItemDto dto, AppDbContext db) =>
{
    if (string.IsNullOrWhiteSpace(dto.Name))
    {
        return Results.BadRequest(new { error = "Validation error: 'name' is required." });
    }

    var newItem = new Item
    {
        Name = dto.Name.Trim(),
        Description = dto.Description?.Trim(),
        Category = string.IsNullOrWhiteSpace(dto.Category) ? "General" : dto.Category.Trim(),
        Status = string.IsNullOrWhiteSpace(dto.Status) ? "Active" : dto.Status.Trim(),
        CreatedAt = DateTime.UtcNow
    };

    db.Items.Add(newItem);
    await db.SaveChangesAsync();

    return Results.Created($"/api/items/{newItem.Id}", newItem);
});

// PUT /api/items/{id} - Update existing item
app.MapPut("/api/items/{id:int}", async (int id, UpdateItemDto dto, AppDbContext db) =>
{
    var existing = await db.Items.FindAsync(id);
    if (existing is null)
    {
        return Results.NotFound(new { error = $"Item with ID #{id} not found." });
    }

    if (string.IsNullOrWhiteSpace(dto.Name))
    {
        return Results.BadRequest(new { error = "Validation error: 'name' is required." });
    }

    existing.Name = dto.Name.Trim();
    existing.Description = dto.Description?.Trim();
    if (!string.IsNullOrWhiteSpace(dto.Category))
    {
        existing.Category = dto.Category.Trim();
    }
    if (!string.IsNullOrWhiteSpace(dto.Status))
    {
        existing.Status = dto.Status.Trim();
    }

    await db.SaveChangesAsync();
    return Results.Ok(existing);
});

// DELETE /api/items/{id} - Delete an item
app.MapDelete("/api/items/{id:int}", async (int id, AppDbContext db) =>
{
    var existing = await db.Items.FindAsync(id);
    if (existing is null)
    {
        return Results.NotFound(new { error = $"Item with ID #{id} not found." });
    }

    db.Items.Remove(existing);
    await db.SaveChangesAsync();

    return Results.Ok(new { message = $"Item #{id} deleted successfully.", id });
});

// POST /api/items/seed - Seed realistic DevOps/Cloud demo items
app.MapPost("/api/items/seed", async (AppDbContext db) =>
{
    var sampleItems = new List<Item>
    {
        new() { Name = "Azure SQL Managed DB", Description = "Primary production database instance hosted in East US", Category = "Database", Status = "Active" },
        new() { Name = "Ubuntu 22.04 DevOps Runner", Description = "CI/CD automated build runner VM with Docker installed", Category = "Compute", Status = "Active" },
        new() { Name = "Nginx Ingress Controller", Description = "Reverse proxy routing external HTTPS traffic to backend APIs", Category = "Networking", Status = "Active" },
        new() { Name = "Redis Cache Cluster", Description = "In-memory caching layer for fast session & data retrieval", Category = "Storage", Status = "Maintenance" },
        new() { Name = "Prometheus & Grafana Agent", Description = "System monitoring, metric collection, and alerting stack", Category = "Monitoring", Status = "Active" },
        new() { Name = "Key Vault Secrets Store", Description = "Hardware security module storing connection strings & SSL certs", Category = "Security", Status = "Active" }
    };

    db.Items.AddRange(sampleItems);
    await db.SaveChangesAsync();

    var currentItems = await db.Items.OrderByDescending(i => i.Id).ToListAsync();
    return Results.Ok(new { message = $"Successfully loaded {sampleItems.Count} sample items.", items = currentItems });
});

// DELETE /api/items/all - Clear all items
app.MapDelete("/api/items/all", async (AppDbContext db) =>
{
    var all = await db.Items.ToListAsync();
    var count = all.Count;
    db.Items.RemoveRange(all);
    await db.SaveChangesAsync();

    return Results.Ok(new { message = $"Cleared all {count} items from database." });
});

app.Run();
