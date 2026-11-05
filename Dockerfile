# VendTrack - Alap Fejlesztői és Futtató Konténer
# A rendszertervben meghatározott ASP.NET Core 8 Web API és C# stack számára

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS base

# Munkakönyvtár beállítása a konténeren belül
WORKDIR /app

# Alapvető hálózati és segédeszközök (curl, git) szükség esetén
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    git \
    procps \
    && rm -rf /var/lib/apt/lists/*

# Alapértelmezett portok a backend és webes felületek számára (HTTP / HTTPS / Dev)
EXPOSE 8080
EXPOSE 5000
EXPOSE 5001

# Környezeti változók (fejlesztői profil és URL-ek)
ENV ASPNETCORE_ENVIRONMENT=Development
ENV DOTNET_USE_POLLING_FILE_WATCHER=true

# Másoljuk be a projekt gyökér tartalmát (opcionális önálló build esetén)
COPY . .

# Készenléti parancs: életben tartja a konténert háttérben futtatáshoz / interaktív munkához
# Később egyszerűen lecserélhető az API indító parancsára (pl. dotnet run / dotnet VendTrack.API.dll)
CMD ["bash", "-c", "echo 'VendTrack konténer készenlétben áll...' && tail -f /dev/null"]
