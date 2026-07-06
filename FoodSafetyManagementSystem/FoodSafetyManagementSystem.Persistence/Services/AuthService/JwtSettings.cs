namespace FoodSafetyManagementSystem.Persistence.Services.AuthService;

public class JwtSettings
{
    public string Issuer { get; set; } = "FoodSafetyManagementSystem";
    public string Audience { get; set; } = "FoodSafetyManagementSystem.Frontend";
    public string SigningKey { get; set; } = "FoodSafetyManagementSystem-Development-Jwt-Signing-Key-2026-Change-Me";
    public int ExpiresHours { get; set; } = 8;
}
