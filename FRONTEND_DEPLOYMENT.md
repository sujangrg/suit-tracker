# Frontend Deployment Requirements

## Overview
The Suit Tracker frontend is a React SPA (Single Page Application) built with Vite that compiles to static assets.

## Deployment Options

### Option 1: Docker + Nginx (Recommended)
- **What**: Use the provided `Dockerfile.client` which serves static files via Nginx
- **Benefits**: 
  - Built-in web server with proper MIME types
  - Gzip compression for performance
  - Security headers
  - API proxying to backend
  - Health checks
- **Command**: `docker-compose up` (serves on port 80)

### Option 2: Static File Hosting Services
- **CDN/Static Hosts**: Vercel, Netlify, AWS S3 + CloudFront, Azure Static Web Apps
- **Requirements**: 
  - Upload `client/build/*` contents
  - Configure SPA routing (redirect all routes to `index.html`)
  - Set up API proxy to backend server

### Option 3: Traditional Web Server
- **Servers**: Apache, Nginx, IIS
- **Setup**:
  - Copy `client/build/*` to web root
  - Configure SPA routing fallback
  - Set up reverse proxy for `/api/*` → backend:8080

## Network Requirements

### Ports
- **Frontend**: Port 80 (HTTP) or 443 (HTTPS)
- **Backend API**: Must be accessible from frontend (proxied through `/api` path)

### API Communication
- Frontend makes requests to `/api/*` paths
- These must be proxied to the backend server (port 8080)
- Backend should be accessible at `http://server:8080` (in Docker) or actual backend URL

### Environment Configuration
The frontend build process uses these environment variables:
- `CLIENT_PORT=3000` (development only)
- `SERVER_BASE_URL=http://localhost` (for API proxy configuration)
- `SERVER_PORT=8080` (backend port for proxy)

## Security Considerations
- Serve over HTTPS in production
- Set appropriate security headers (included in nginx.conf)
- Ensure API endpoints are properly secured
- Consider rate limiting and CORS configuration

## Performance Optimizations
- Static assets are cached for 1 year (via nginx config)
- Gzip compression enabled
- Consider CDN for global distribution
- Minimize bundle size during build

## Monitoring
- Health check endpoint: `/health` (returns 200 "healthy")
- Monitor static file serving performance
- Track API response times through proxy
- Monitor client-side errors via logging/APM tools
