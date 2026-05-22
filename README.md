# Paper Collector Deploy

`paper-collector-deploy` 是科研论文收集系统的 Docker Compose 部署包，用于一键启动前端、论文服务、AI 服务、MySQL 和 Redis。

## 服务组成

| 服务 | 说明 | 对外端口 |
| --- | --- | --- |
| `front` | 前端页面，基于 Nginx 提供静态资源并代理后端 API | `80` |
| `paper-service` | 论文检索、任务管理、论文信息处理 | 仅容器网络内访问 |
| `ai-service` | AI 查询理解、摘要、关键词、推荐等能力 | 仅容器网络内访问 |
| `mysql` | 业务数据库 | 默认不暴露到宿主机 |
| `redis` | 缓存与运行时配置缓存 | `6379` |

## 目录结构

```text
paper-collector-deploy/
├── docker-compose.yml
├── .env.example
└── mysql-init/
    └── 01-schema.sql
```

## 环境要求

部署前请确保已安装：

- Docker
- Docker Compose
- 可访问 Docker 镜像仓库及外部论文检索服务的网络环境

## 快速开始

### 1. 准备环境变量

复制环境变量模板：

```bash
cp .env.example .env
```

Windows PowerShell 可使用：

```powershell
Copy-Item .env.example .env
```

然后按需修改 `.env`。

至少需要确认以下配置：

```env
MYSQL_ROOT_PASSWORD=change-me
MYSQL_DATABASE=research_paper_db

SPRING_DATASOURCE_USERNAME=root
SPRING_DATASOURCE_PASSWORD=change-me

SERP_API_KEY=your-serpapi-key
EASYSCHOLAR_SECRET_KEY=your-easyscholar-secret-key
```

> 当前部署配置中的数据库连接地址和初始化脚本默认使用 `research_paper_db`。  
> 如需修改数据库名，请同步调整 `.env`、`docker-compose.yml` 和初始化 SQL。

### 2. 启动服务

```bash
docker compose up -d
```

### 3. 查看运行状态

```bash
docker compose ps
```

### 4. 访问系统

浏览器打开：

[http://localhost](http://localhost)

## 首次使用

系统启动后，需要先完成 AI 配置。

在前端首页进入 AI 设置，填写：

- 服务商：`DASHSCOPE` 或 `OPENAI_COMPATIBLE`
- 模型名称
- API Key
- 可选的 Base URL、温度、最大 Token 数、超时时间

未完成 AI 配置时，依赖 AI 的检索和分析能力将无法正常使用。

## 环境变量说明

### MySQL

| 变量 | 说明 |
| --- | --- |
| `MYSQL_ROOT_PASSWORD` | MySQL root 密码 |
| `MYSQL_DATABASE` | 初始化数据库名 |
| `SPRING_DATASOURCE_USERNAME` | `paper-service` 连接 MySQL 的用户名 |
| `SPRING_DATASOURCE_PASSWORD` | `paper-service` 连接 MySQL 的密码 |

默认配置使用 MySQL root 账号。若希望使用独立业务账号，需要自行在数据库初始化阶段创建用户并授权。

### Redis

| 变量 | 说明 |
| --- | --- |
| `SPRING_REDIS_HOST` | Redis 地址，Compose 内默认使用 `redis` |
| `SPRING_REDIS_PORT` | Redis 端口，默认 `6379` |

### 服务地址

| 变量 | 说明 |
| --- | --- |
| `AI_API` | `paper-service` 调用 `ai-service` 的地址，Compose 内默认 `http://ai-service:8081` |

### 论文检索相关

| 变量 | 说明 |
| --- | --- |
| `SERP_API_KEY` | Google Scholar 检索相关 API Key |
| `EASYSCHOLAR_SECRET_KEY` | EasyScholar 接口密钥 |

### 阿里云 OSS

OSS 默认关闭：

```env
ALIYUN_OSS_ENABLED=false
```

如需启用 PDF 存储、预览或 STS 凭证能力，请补充以下配置：

```env
ALIYUN_OSS_ENABLED=true
ALIYUN_OSS_ENDPOINT=
ALIYUN_OSS_ACCESS_KEY_ID=
ALIYUN_OSS_ACCESS_KEY_SECRET=
ALIYUN_OSS_BUCKET_NAME=

ALIYUN_OSS_STS_ENDPOINT=
ALIYUN_OSS_STS_ACCESS_KEY_ID=
ALIYUN_OSS_STS_ACCESS_KEY_SECRET=
ALIYUN_OSS_STS_ROLE_ARN=
ALIYUN_OSS_STS_ROLE_SESSION_NAME=
ALIYUN_OSS_STS_DURATION_SECONDS=3600
```

## 数据库初始化说明

MySQL 首次创建数据卷时，会自动执行：

```text
mysql-init/01-schema.sql
```

该脚本会创建业务数据库及相关表结构。

注意：

- 初始化脚本只会在 MySQL 数据目录首次创建时执行
- 已存在 `mysql-data` 数据卷时，修改 SQL 文件不会自动重新执行
- 删除数据卷会清空数据库数据

如需彻底重建数据库：

```bash
docker compose down -v
docker compose up -d
```

## 常用命令

启动服务：

```bash
docker compose up -d
```

停止服务：

```bash
docker compose down
```

查看全部日志：

```bash
docker compose logs -f
```

查看论文服务日志：

```bash
docker compose logs -f paper-service
```

查看 AI 服务日志：

```bash
docker compose logs -f ai-service
```

拉取最新镜像：

```bash
docker compose pull
```

重启服务：

```bash
docker compose restart
```

## 端口说明

当前 Compose 配置默认暴露：

- 前端：`80`
- Redis：`6379`

MySQL、`paper-service`、`ai-service` 默认仅在 Compose 内部网络中访问。

如果宿主机的 `80` 端口已被占用，可修改 `docker-compose.yml` 中前端端口映射，例如：

```yaml
ports:
  - "8080:80"
```

然后通过：

[http://localhost:8080](http://localhost:8080)

访问系统。

## 部署注意事项

- 不要将真实 `.env` 提交到代码仓库
- 生产环境中务必修改 MySQL 默认密码
- Redis 当前默认暴露到宿主机，公网部署时应通过防火墙或 Compose 配置限制访问
- 外部论文检索、AI 模型和 OSS 能力依赖对应网络与凭证配置
- 数据库数据保存在 Docker 卷 `mysql-data` 中，升级容器不会自动删除数据