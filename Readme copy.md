# Suit Tracker Insights - SRE Implementation

Welcome to the Suit Tracker Insights deployment package! This repository contains everything needed to deploy and scale the fashion insights application.

## 🚀 Quick Start

### Prerequisites
- Docker and Docker Compose
- Deno 2.1+ (for development)

### Build and Deploy
```bash
# Build from source using multi-stage Docker builds
docker-compose up -d

# Or build individual images from source
docker build -f Dockerfile.server -t suittracker-server .
docker build -f Dockerfile.client -t suittracker-client .

# Access the applications
# Frontend: http://localhost
# Backend API: http://localhost:8080
# Health Check: http://localhost:8080/_health
```

## 📁 Project Structure

```
├── server/                 # Backend Deno application
│   ├── build/server       # Compiled binary
│   └── main.ts            # Entry point
├── client/                 # Frontend React application
│   └── build/             # Static assets
├── Dockerfile.server       # Server containerization
├── Dockerfile.client       # Client containerization
├── docker-compose.yml      # Local development setup
├── nginx.conf             # Frontend web server config
└── .github/workflows/     # CI/CD pipeline
```

## 🏗️ Architecture

### Backend (Deno Server)
- **Framework**: Oak (Deno HTTP framework)
- **Database**: SQLite
- **Port**: 8080
- **Health**: `GET /_health`

### Frontend (React SPA)
- **Framework**: React + Vite
- **Deployment**: Static files served by Nginx
- **Port**: 80
- **API Proxy**: `/api/*` → Backend

## 🔧 Development

### Local Development
```bash
# Start both services in development mode
deno task dev

# Or start individually
deno task dev:server  # Backend on :8080
deno task dev:client  # Frontend on :3000
```

### Testing
```bash
# Run all tests
deno task test:client

# Server tests
cd server && deno test --allow-net --allow-read --allow-write --allow-ffi --allow-env
```

### CI Pipeline
```bash
# Run local CI checks
./scripts/ci.sh

# Or individual steps
deno lint
deno fmt --check
deno task build
```

## 🐳 Docker Deployment

### Multi-stage Builds from Source
The Dockerfiles now build everything from source code:

**Server (Dockerfile.server):**
- Build stage: Uses `denoland/deno:2.1.4` to compile TypeScript → Linux binary
- Runtime stage: Minimal Alpine Linux with just the binary
- No pre-built artifacts required

**Client (Dockerfile.client):**
- Build stage: Uses Deno to run Vite and build React app → static assets
- Runtime stage: Nginx serving the built static files
- No pre-built artifacts required

### Build Commands
```bash
# Build images from source (no local build required)
docker build -f Dockerfile.server -t suittracker-server .
docker build -f Dockerfile.client -t suittracker-client .

# Or use docker-compose (builds automatically)
docker-compose up -d
```

### Production Deployment
```bash
# Production stack
docker-compose -f docker-compose.yml up -d

# With monitoring (coming soon)
docker-compose -f docker-compose.yml -f docker-compose.monitoring.yml up -d
```

## 📊 Monitoring

### Health Checks
- **Server**: `http://localhost:8080/_health`
- **Client**: `http://localhost/health`

### Metrics (Planned)
- Application performance monitoring
- Error tracking and alerting
- Business metrics dashboard

See [MONITORING_STRATEGY.md](./MONITORING_STRATEGY.md) for complete observability implementation.

## 🔐 Security

### Current Implementation
- Secure Alpine Linux base images
- Non-root container execution
- Security headers in Nginx
- Health check endpoints

### Production Requirements
- HTTPS/TLS termination
- Secret management (HashiCorp Vault)
- Container vulnerability scanning
- Network security policies

## 🚢 CI/CD Pipeline

### GitHub Actions Workflow
- **Quality Gates**: Lint, format, type checking
- **Testing**: Unit and integration tests
- **Security**: Vulnerability scanning
- **Build**: Docker image creation
- **Deploy**: Automated staging, manual production

### Deployment Environments
- **Development**: Feature branch deployments
- **Staging**: `develop` branch auto-deployment
- **Production**: `main` branch with approval gates

## 📈 Scaling Strategy

As we grow from 4 to 20 engineers, the following practices will be implemented:

### Infrastructure
- **Container Orchestration**: Kubernetes or AWS ECS
- **Infrastructure as Code**: Terraform
- **Multi-region deployment**: High availability

### Team Collaboration
- **Git Workflow**: Feature branches + protected main
- **Code Review**: Required reviewers and automated checks
- **Documentation**: Comprehensive runbooks and procedures

### Operational Excellence
- **Incident Response**: 24/7 on-call rotation
- **Monitoring**: Full observability stack
- **Cost Management**: Resource optimization and tracking

See [SRE_SCALING_STRATEGY.md](./SRE_SCALING_STRATEGY.md) for detailed scaling plans.

## 📚 Documentation

- [Frontend Deployment Guide](./FRONTEND_DEPLOYMENT.md)
- [Monitoring Strategy](./MONITORING_STRATEGY.md)
- [SRE Scaling Strategy](./SRE_SCALING_STRATEGY.md)
- [Original Instructions](./Instructions.md)

## 🛠️ Troubleshooting

### Common Issues

**Build fails**
```bash
# Clean and rebuild
deno cache --reload **/*.ts
deno task build
```

**Docker permission errors**
```bash
# Ensure server binary is executable
chmod +x server/build/server
```

**Health check fails**
```bash
# Check server logs
docker logs suittracker-server

# Verify SQLite permissions
docker exec -it suittracker-server ls -la /app/tmp/
```

### Support
- Check GitHub Issues for known problems
- Review application logs: `docker-compose logs`
- Validate health endpoints before reporting issues

## 🎯 Success Metrics

### Technical KPIs
- **Uptime**: 99.9% availability
- **Performance**: < 200ms API response time
- **Deployment**: Daily deployment capability
- **Recovery**: < 30 minutes MTTR

### Business KPIs
- Customer insights delivery (no more faxing! 📠)
- Engineering velocity and developer satisfaction
- Cost optimization and resource efficiency

---

**Ready to deploy?** Start with `deno task build && docker-compose up -d` and watch the fashion insights flow! 👔✨
4. Follow the below instructions to complete the exercise

**Submit Your Work**

Once you’ve completed the task, please add the `tracksuit-technical-test` Github
user as a collaborator, and share the repo link with the talent manager.

<!-- Link definitions -->

[DenoInstall]: https://docs.deno.com/runtime/getting_started/installation/
[mise.toml]: ./mise.toml
[Instructions]: ./Instructions.md

## Setup

Install Deno 2.4 using your preferred method--typically this would be your
system's package manager. See [Deno's installation instructions][DenoInstall] to find the
command that's right for you.

<!-- deno-fmt-ignore-start -->

> [!Tip]
> If you happen to use Mise for version management, this repo's got you.
>
> ```sh
> mise trust && mise install
> ```

<!-- deno-fmt-ignore-end -->

This repo was developed against Deno 2.4.2.

## Common tasks

Most of the commands you'll need are provided by the Deno toolchain. You can run
tasks either from the repo root or within each package

### Building the server

```sh
cd server
deno task build
```

This is set up to output an x86_64 Linux ELF at `server/build/server`. You can
override the target architecture if necessary by setting the `ARCH` environment
variable; [see the docs here](https://docs.deno.com/runtime/reference/cli/compile/#supported-targets) for possible values.

### Building the frontend

While you don't have to worry too much about it for this exercise, you might
want to try building the frontend:

```sh
cd client
deno task build
```

### Typechecking

```sh
deno check .
```
