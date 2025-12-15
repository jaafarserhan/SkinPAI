# Dockerfile for Railway/Render/Fly.io deployment
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
WORKDIR /app
EXPOSE 8080
EXPOSE 8081

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY ["SkinPAI.API.csproj", "./"]
RUN dotnet restore "SkinPAI.API.csproj"
COPY . .
WORKDIR "/src"
RUN dotnet build "SkinPAI.API.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "SkinPAI.API.csproj" -c Release -o /app/publish

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "SkinPAI.API.dll"]

