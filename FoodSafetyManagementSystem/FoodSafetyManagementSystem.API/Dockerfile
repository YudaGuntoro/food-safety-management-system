# syntax=docker/dockerfile:1

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

COPY ["FoodSafetyManagementSystem.API/FoodSafetyManagementSystem.API.csproj", "FoodSafetyManagementSystem.API/"]
COPY ["FoodSafetyManagementSystem.Domain/FoodSafetyManagementSystem.Domain.csproj", "FoodSafetyManagementSystem.Domain/"]
COPY ["FoodSafetyManagementSystem.Infrastructure/FoodSafetyManagementSystem.Infrastructure.csproj", "FoodSafetyManagementSystem.Infrastructure/"]
COPY ["FoodSafetyManagementSystem.Persistence/FoodSafetyManagementSystem.Persistence.csproj", "FoodSafetyManagementSystem.Persistence/"]
COPY ["FoodSafetyManagementSystem.Repository/FoodSafetyManagementSystem.Repository.csproj", "FoodSafetyManagementSystem.Repository/"]

RUN dotnet restore "FoodSafetyManagementSystem.API/FoodSafetyManagementSystem.API.csproj"

COPY . .
RUN dotnet publish "FoodSafetyManagementSystem.API/FoodSafetyManagementSystem.API.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runtime
WORKDIR /app

ENV ASPNETCORE_ENVIRONMENT=Production
ENV ASPNETCORE_URLS=http://+:8080

EXPOSE 8080

COPY --from=build /app/publish .

ENTRYPOINT ["dotnet", "FoodSafetyManagementSystem.API.dll"]
