# Build stage
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Copy solution and project files
COPY ["Server/DfoServer/DfoServer.csproj", "Server/DfoServer/"]
COPY ["Tool/PvfLib/PvfLib.csproj", "Tool/PvfLib/"]
COPY ["Server/DfoServer.sln", "Server/"]

# Restore dependencies
RUN dotnet restore "Server/DfoServer/DfoServer.csproj"

# Copy source code
COPY . .

# Build and publish
WORKDIR "/src/Server/DfoServer"
RUN dotnet publish "DfoServer.csproj" \
    -c Release \
    -o /app/publish \
    --self-contained false \
    -p:PublishSingleFile=false

# Runtime stage
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
WORKDIR /app

# Create necessary directories
RUN mkdir -p /app/Data/Pvf

# Copy published application
COPY --from=build /app/publish .

# Copy data files from build context
COPY --from=build /src/Server/DfoServer/Data/inventory.db /app/Data/
COPY --from=build /src/Server/DfoServer/Sqlite/item_schema.sql /app/Sqlite/
COPY --from=build /src/Server/DfoServer/channel_info.etc /app/

# Set environment variables
ENV SERVER_IP=127.0.0.1
ENV PVF_ARCHIVE_PATH=/app/Data/Pvf/Script.pvf

# Expose ports
EXPOSE 7001 10011

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD dotnet exec /app/DfoServer.dll --help || exit 1

# Entry point
ENTRYPOINT ["dotnet", "DfoServer.dll"]
CMD ["--server-ip", "127.0.0.1"]
