# DFO Server Docker 部署指南

## 前提条件

- Docker 20.10+ 和 Docker Compose v2.0+
- 客户端的 `Script.pvf` 文件

## 快速开始

### 1. 准备 PVF 文件

将客户端的 `Script.pvf` 文件放到项目根目录的 `Data/Pvf/` 文件夹：

```bash
mkdir -p Data/Pvf
cp /path/to/client/Script.pvf Data/Pvf/
```

### 2. 构建 Docker 镜像

```bash
docker build -t dfo-server:latest .
```

### 3. 运行容器

#### 方式一：使用 docker-compose（推荐）

```bash
# 本地测试（默认 127.0.0.1）
docker compose up -d

# 局域网/虚拟机访问（替换为你的服务器 IP）
SERVER_IP=192.168.1.100 docker compose up -d

# 自动检测局域网 IP
SERVER_IP=auto docker compose up -d
```

#### 方式二：直接使用 docker run

```bash
# 本地测试
docker run -d \
  --name dfo-server \
  -p 7001:7001 \
  -p 10011:10011 \
  -v $(pwd)/Data/Pvf/Script.pvf:/app/Data/Pvf/Script.pvf:ro \
  -e SERVER_IP=127.0.0.1 \
  dfo-server:latest

# 局域网访问
docker run -d \
  --name dfo-server \
  -p 7001:7001 \
  -p 10011:10011 \
  -v $(pwd)/Data/Pvf/Script.pvf:/app/Data/Pvf/Script.pvf:ro \
  -e SERVER_IP=192.168.1.100 \
  dfo-server:latest
```

## 环境变量

| 变量名 | 说明 | 默认值 |
|--------|------|--------|
| `SERVER_IP` | 发送给游戏客户端的服务器 IP 地址 | `127.0.0.1` |
| `PVF_ARCHIVE_PATH` | PVF 文件路径 | `/app/Data/Pvf/Script.pvf` |
| `INVENTORY_DATABASE_PATH` | 数据库文件路径 | `/app/Data/inventory.db` |

## 端口说明

- **7001**: Channel 服务器（频道选择）
- **10011**: Game 服务器（游戏逻辑）

## 数据持久化

数据库文件通过 Docker volume 持久化：

```bash
# 查看数据卷
docker volume ls | grep dfo-data

# 备份数据库
docker run --rm -v dfo-data:/data -v $(pwd):/backup alpine tar czf /backup/dfo-backup.tar.gz -C /data .

# 恢复数据库
docker run --rm -v dfo-data:/data -v $(pwd):/backup alpine tar xzf /backup/dfo-backup.tar.gz -C /data
```

## 常用命令

```bash
# 查看日志
docker compose logs -f

# 停止服务
docker compose down

# 重启服务
docker compose restart

# 进入容器
docker compose exec dfoserver sh

# 重建镜像
docker compose build --no-cache
```

## 故障排查

### 容器无法启动

检查 PVF 文件是否存在：

```bash
ls -la Data/Pvf/Script.pvf
```

### 客户端连接失败

1. 确认 `SERVER_IP` 设置正确
2. 检查防火墙是否开放 7001 和 10011 端口
3. 查看容器日志：`docker compose logs dfoserver`

### 数据库问题

重置数据库：

```bash
docker volume rm dfo-data
docker compose up -d
```

## 开发模式

如需在容器中运行调试版本：

```bash
docker build --target build -t dfo-server:dev .
docker run -it --rm \
  -v $(pwd):/src \
  -w /src/Server/DfoServer \
  mcr.microsoft.com/dotnet/sdk:10.0 \
  dotnet run --server-ip 127.0.0.1
```
