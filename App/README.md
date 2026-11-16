# CloudOps Manager (ASP.NET Core 8 & Azure SQL)

A modern, cloud-native DevOps resource management portal built with **ASP.NET Core 8**, **Entity Framework Core**, **Azure SQL Database**, and an embedded **interactive Dashboard UI**.

---

## 🌟 What's New & Upgraded

1. **Host VM & System Telemetry**:
   * Displays the **Host VM Machine Name** (`Environment.MachineName`), Operating System, .NET runtime, Uptime, and Memory footprint right in the top navigation bar.
   * Perfect for multi-VM and Load Balancer testing (instantly shows which VM responded).
2. **Azure SQL Live Latency Diagnostics**:
   * Continuous live ping measuring database query round-trip latency in milliseconds (`-- ms`).
   * Visual pulse dot showing database online/offline health.
3. **Interactive KPI Overview Cards**:
   * Total Resources Counter
   * Active Resources Counter
   * Live Database Latency
   * VM Server Uptime
4. **Full CRUD Operations**:
   * **Create**: With Name, Category, Status, and Description.
   * **Read**: Formatted table with status badges and timestamps.
   * **Update**: In-place edit modal with instant database commit.
   * **Delete**: Confirmation prompt with immediate row removal.
5. **Categorization & Status Pills**:
   * Categories: *Compute, Database, Networking, Storage, Monitoring, Security, General*.
   * Statuses: *Active (Green), Provisioning (Yellow), Maintenance (Orange), Stopped (Gray)*.
6. **Search, Filter & Sorting**:
   * Instant live search filtering across names and descriptions.
   * Category and Status dropdown filters.
7. **Fast DevOps Demo Actions**:
   * 🚀 **Load Sample Cloud Data**: One-click population of realistic cloud resources (Azure SQL DB, Ubuntu Runner, Nginx Proxy, Redis, Prometheus).
   * 📥 **Export to CSV**: Download the current database items as a CSV file.
   * 🗑️ **Clear All**: Reset database records.
8. **Dark / Light Theme Toggle**:
   * Sleek modern Azure-inspired theme with smooth dark/light mode toggle and `localStorage` persistence.
9. **Floating Toast Notifications**:
   * Modern toast stack replacing clunky alert boxes.

---

## 📁 Project Structure

```text
ItemsApp.AspNetCore/
├── ItemsApp.csproj               # .NET 8 Web SDK + EF Core SQL Server & Swagger
├── Program.cs                    # Minimal APIs, Telemetry, Seed endpoints, Static Files
├── appsettings.json              # Azure SQL Connection String configuration
├── Models/
│   └── Item.cs                   # Item Entity & DTO models (Category, Status, etc.)
├── Data/
│   └── AppDbContext.cs           # EF Core Database Context for SQL Server
├── Properties/
│   └── launchSettings.json       # Auto-launches browser on localhost:5000
└── wwwroot/                      # Embedded Frontend Dashboard
    ├── index.html                # Modern UI with KPI cards, forms, and table
    ├── styles.css                # Polished theme (Dark/Light mode, animations)
    └── app.js                    # Telemetry, CRUD, live search, and CSV export
```

---

## 🚀 How to Run

### Step 1: Navigate to the Project Folder
```powershell
cd C:\Users\saiku\.gemini\antigravity\scratch\ItemsApp.AspNetCore
```

### Step 2: Run the Application
```powershell
dotnet run
```

* **The dashboard opens automatically** at: **`http://localhost:5000`**
* **Interactive Swagger documentation** at: **`http://localhost:5000/swagger`**

> [!NOTE]
> If Azure SQL connection string is not yet set, the app runs on a fallback in-memory database so you can test all features immediately without any setup.

---

## ☁️ Connecting to Azure SQL Database

1. In the [Azure Portal](https://portal.azure.com), navigate to your **SQL Database**.
2. Under **Settings** &rarr; **Connection strings**, copy the **ADO.NET (SQL authentication)** connection string.
3. Open [`appsettings.json`](file:///C:/Users/saiku/.gemini/antigravity/scratch/ItemsApp.AspNetCore/appsettings.json) and paste your credentials:
   ```json
   {
     "ConnectionStrings": {
       "AzureSql": "Server=tcp:<YOUR_SERVER>.database.windows.net,1433;Initial Catalog=<YOUR_DB>;User ID=<USER>;Password=<PASSWORD>;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;"
     }
   }
   ```
4. In Azure Portal SQL Server **Networking**, allow access for your IP (or check *"Allow Azure services and resources to access this server"*).
5. Restart `dotnet run` — EF Core will automatically create the database table on Azure SQL!

---

## 🖥️ Running on an Azure / AWS / GCP VM

When deploying to a separate VM:
1. Start the app bound to all network interfaces:
   ```bash
   dotnet run --urls "http://0.0.0.0:5000"
   ```
2. Open **Port 5000** in your VM's Network Security Group / Firewall.
3. Visit `http://<YOUR_VM_PUBLIC_IP>:5000` in your browser.
4. The dashboard will show the **VM's hostname** at the top right, and data will be stored directly into your Azure SQL database!
