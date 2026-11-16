namespace ItemsApp.Models;

public class Item
{
    public int Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string Category { get; set; } = "General";
    public string Status { get; set; } = "Active";
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}

public record CreateItemDto(
    string? Name,
    string? Description,
    string? Category,
    string? Status
);

public record UpdateItemDto(
    string? Name,
    string? Description,
    string? Category,
    string? Status
);
