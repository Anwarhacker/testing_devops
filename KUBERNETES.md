# Testing DevOps - Complete Kubernetes Deployment

## 📁 Kubernetes Manifests Overview

This repository contains production-ready Kubernetes manifests for deploying the Next.js application.

### Core Manifests (Required)

| File | Purpose | Description |
|------|---------|-------------|
| `namespace.yml` | Namespace | Isolates resources in dedicated namespace |
| `deployment.yml` | Application Deployment | 3 replicas, health checks, resource limits |
| `service.yml` | Service Exposure | LoadBalancer service on port 80 |
| `secret.yml` | Sensitive Data | Environment variables and secrets |
| `hpa.yml` | Auto-scaling | CPU/Memory based scaling (2-10 pods) |

### Optional Manifests

| File | Purpose | Description |
|------|---------|-------------|
| `configmap.yml` | Configuration | Non-sensitive environment variables |
| `ingress.yml` | Advanced Routing | Domain-based routing, SSL termination |

## 🚀 Quick Deploy

### Deploy All Resources

```bash
# Apply all manifests
kubectl apply -f k8s/

# Watch deployment progress
kubectl get pods -l app=testing-devops -w
```

### Deploy Specific Resources

```bash
# Create namespace first
kubectl apply -f k8s/namespace.yml

# Secrets and config
kubectl apply -f k8s/secret.yml
kubectl apply -f k8s/configmap.yml

# Then deployment
kubectl apply -f k8s/deployment.yml

# Service and ingress
kubectl apply -f k8s/service.yml
kubectl apply -f k8s/ingress.yml  # Optional

# HPA (requires metrics-server)
kubectl apply -f k8s/hpa.yml
```

## 📊 Key Configuration Details

### Deployment Specs

```yaml
Replicas: 3
Resources:
  Requests: 256Mi memory, 250m CPU
  Limits: 512Mi memory, 500m CPU
Health Checks: ✓ Liveness & Readiness probes
```

### HPA Configuration

```yaml
Min Replicas: 2
Max Replicas: 10
Target CPU: 70%
Target Memory: 80%
```

### Service Configuration

```yaml
Type: LoadBalancer
External Port: 80
Container Port: 3000
```

## 🔍 Monitoring Commands

```bash
# Check all resources in namespace
kubectl get all -n testing-devops

# Check specific resources
kubectl get pods -n testing-devops -l app=testing-devops

# Watch pods
kubectl get pods -n testing-devops -l app=testing-devops -w

# View logs
kubectl logs -n testing-devops -l app=testing-devops --tail=100 -f

# Check HPA metrics
kubectl get hpa -n testing-devops testing-devops-hpa

# Resource usage
kubectl top pods -n testing-devops -l app=testing-devops
```

## 🌐 Accessing the Application

### Via LoadBalancer

```bash
# Get external IP
kubectl get service testing-devops-service

# Access at http://<EXTERNAL-IP>
```

### Via Port Forward (Testing)

```bash
kubectl port-forward service/testing-devops-service 8080:80

# Access at http://localhost:8080
```

### Via Ingress (Production)

Update `ingress.yml` with your domain and apply:
```bash
kubectl apply -f k8s/ingress.yml

# Access at http://your-domain.com
```

## 🔧 Common Operations

### Update Image

```bash
kubectl set image deployment/testing-devops nextjs-app=testing-devops:v2
kubectl rollout status deployment/testing-devops
```

### Scale Manually

```bash
kubectl scale deployment testing-devops --replicas=5
```

### Update Secrets

```bash
# Edit secret
kubectl edit secret testing-devops-secret

# Or apply updated file
kubectl apply -f k8s/secret.yml

# Restart pods to pick up changes
kubectl rollout restart deployment/testing-devops
```

### Rollback Deployment

```bash
kubectl rollout undo deployment/testing-devops
```

## 🧹 Cleanup

```bash
# Delete all resources
kubectl delete -f k8s/

# Or delete individually
kubectl delete deployment testing-devops
kubectl delete service testing-devops-service
kubectl delete hpa testing-devops-hpa
kubectl delete secret testing-devops-secret
kubectl delete configmap testing-devops-config
kubectl delete ingress testing-devops-ingress
```

## 📝 Before Production Deployment

- [ ] Update `secret.yml` with actual secrets
- [ ] Configure `ingress.yml` with your domain
- [ ] Push Docker image to container registry
- [ ] Update image reference in `deployment.yml`
- [ ] Install metrics-server for HPA
- [ ] Configure SSL/TLS certificates
- [ ] Set up monitoring (Prometheus/Grafana)
- [ ] Configure logging aggregation
- [ ] Review and adjust resource limits
- [ ] Test health check endpoints

## 📚 Additional Resources

- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Next.js Deployment](https://nextjs.org/docs/deployment)
- [kubectl Cheat Sheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)

For detailed instructions, see [k8s/README.md](k8s/README.md)
