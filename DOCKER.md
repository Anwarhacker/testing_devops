# Docker Deployment Guide

This guide explains how to build and run the Next.js application using Docker.

## Prerequisites

- Docker installed on your system
- Docker Compose (optional, for easier deployment)

## Quick Start with Docker Compose

The easiest way to run the application:

```bash
docker-compose up --build
```

Access the application at: http://localhost:3000

To stop the application:
```bash
docker-compose down
```

## Manual Docker Commands

### Build the Docker image

```bash
docker build -t testing-devops:latest .
```

### Run the container

```bash
docker run -p 3000:3000 --name testing-devops testing-devops:latest
```

### Stop and remove the container

```bash
docker stop testing-devops
docker rm testing-devops
```

## Image Details

This Dockerfile uses a **multi-stage build** approach with 3 stages:

1. **deps**: Installs production dependencies only
2. **builder**: Builds the Next.js application
3. **runner**: Creates the minimal production image

### Key Features:

- ✅ **Alpine Linux**: Minimal base image (~5MB)
- ✅ **Multi-stage build**: Reduces final image size
- ✅ **Standalone output**: Next.js optimized for containers
- ✅ **Non-root user**: Security best practice
- ✅ **Layer caching**: Optimized for faster rebuilds
- ✅ **Production-ready**: Environment variables configured

## Environment Variables

You can pass environment variables to the container:

```bash
docker run -p 3000:3000 \
  -e NODE_ENV=production \
  -e CUSTOM_VAR=value \
  testing-devops:latest
```

Or using docker-compose.yml:
```yaml
environment:
  - NODE_ENV=production
  - CUSTOM_VAR=value
```

## Customizing the Port

To run on a different port (e.g., 8080):

```bash
docker run -p 8080:3000 testing-devops:latest
```

## Health Check

To verify the container is running:

```bash
docker ps
docker logs testing-devops
```

## Troubleshooting

### Container exits immediately
- Check logs: `docker logs testing-devops`
- Ensure the build completed successfully

### Port already in use
- Change the host port: `docker run -p 3001:3000 testing-devops:latest`
- Or stop the conflicting service

### Build fails
- Ensure all dependencies are in package.json
- Check Dockerfile syntax
- Verify next.config.ts has `output: 'standalone'`

## Production Deployment

For production deployment, consider:

1. Using environment variables for configuration
2. Setting up proper logging
3. Implementing health checks
4. Using Docker secrets for sensitive data
5. Setting resource limits

Example with resource limits:
```bash
docker run -p 3000:3000 \
  --memory="512m" \
  --cpus="1.0" \
  testing-devops:latest
```
