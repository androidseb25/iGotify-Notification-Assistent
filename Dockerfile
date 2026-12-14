# See https://devblogs.microsoft.com/dotnet/improving-multiplatform-container-support/
# Ubuntu 26.04 ships OpenSSL 3.5 (hybrid post-quantum TLS, X25519MLKEM768); 24.04 has 3.0
FROM mcr.microsoft.com/dotnet/aspnet:10.0-resolute AS base
WORKDIR /app
EXPOSE 5047
EXPOSE 7221

# Install curl in the final runtime image
RUN apt-get update && apt-get install -y curl && rm -rf /var/lib/apt/lists/*

FROM --platform=$BUILDPLATFORM mcr.microsoft.com/dotnet/sdk:10.0 AS build
ARG TARGETARCH
WORKDIR /src

# copy csproj and restore as distinct layers
COPY ["iGotify Notification Assist.csproj", "."]
RUN dotnet restore "./iGotify Notification Assist.csproj" -a $TARGETARCH

# copy everything else and build app
COPY . .
WORKDIR "/src/."
RUN dotnet build "./iGotify Notification Assist.csproj" -c Release -a $TARGETARCH -o /app/build

FROM build AS publish
RUN dotnet publish "./iGotify Notification Assist.csproj" -c Release -a $TARGETARCH -o /app/publish

# final stage/image
FROM base AS final
WORKDIR /app

# Copy build output
COPY --from=publish /app/publish .

# USER $APP_UID
ENTRYPOINT ["dotnet", "iGotify Notification Assist.dll"]
