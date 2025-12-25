# Kubernetes Deployment Guide

This directory contains Kubernetes manifests for deploying the Next.js application to a Kubernetes cluster.

## Prerequisites

- Kubernetes cluster (minikube, GKE, EKS, AKS, etc.)
- kubectl configured and connected to your cluster
- Docker image built and available (either pushed to a registry or loaded locally)

## Quick Start

### 1. Push Docker Image to Registry (if using remote cluster)

```bash
# Tag your image
docker tag testing-devops:latest <your-registry>/testing-devops:latest

# Push to registry
docker push <your-registry>/testing-devops:latest
```

Update the image in `deployment.yml`:
```yaml
image: <your-registry>/testing-devops:latest
```

### 2. Apply Kubernetes Manifests

Apply all manifests in order:

```bash
# Create secret first
kubectl apply -f k8s/secret.yml

# Create deployment
kubectl apply -f k8s/deployment.yml

# Create service
kubectl apply -f k8s/service.yml

# Create HPA (optional, requires metrics-server)
kubectl apply -f k8s/hpa.yml
```

Or apply all at once:
```bash
kubectl apply -f k8s/
```

### 3. Verify Deployment

```bash
# Check pods
kubectl get pods -l app=testing-devops

# Check deployment
kubectl get deployment testing-devops

# Check service
kubectl get service testing-devops-service

# Check HPA
kubectl get hpa testing-devops-hpa
```

## Manifest Files

### `deployment.yml`
- **Replicas**: 3 pods by default
- **Resources**: 
  - Requests: 256Mi memory, 250m CPU
  - Limits: 512Mi memory, 500m CPU
- **Health Checks**: Liveness and readiness probes
- **Environment**: Production configuration

### `secret.yml`
- Stores sensitive environment variables
- **Important**: Update with your actual secrets before deploying
- Use base64 encoding for sensitive data or `stringData` for plain text

### `service.yml`
- **Type**: LoadBalancer (exposes app externally)
- **Port**: 80 (external) → 3000 (container)
- **Alternative types**:
  - `ClusterIP`: Internal only
  - `NodePort`: Access via node IP and port
  - `LoadBalancer`: Cloud load balancer (default)

### `hpa.yml`
- **Min replicas**: 2
- **Max replicas**: 10
- **Metrics**: 
  - CPU: 70% average utilization
  - Memory: 80% average utilization
- **Scaling policies**: Conservative scale-down, aggressive scale-up

## Configuration

### Update Secrets

Edit `secret.yml` and add your environment variables:

```yaml
stringData:
  DATABASE_URL: "your-database-url"
  API_KEY: "your-api-key"
  JWT_SECRET: "your-jwt-secret"
```

Then apply:
```bash
kubectl apply -f k8s/secret.yml
```

### Update Replicas

To change the number of replicas manually:

```bash
kubectl scale deployment testing-devops --replicas=5
```

Or edit `deployment.yml` and reapply.

### Update Image

After building a new image:

```bash
kubectl set image deployment/testing-devops nextjs-app=testing-devops:v2
```

## Monitoring

### View Logs

```bash
# All pods
kubectl logs -l app=testing-devops

# Specific pod
kubectl logs <pod-name>

# Follow logs
kubectl logs -f <pod-name>
```

### Check Resource Usage

```bash
# Pod metrics
kubectl top pods -l app=testing-devops

# Node metrics
kubectl top nodes
```

### Check HPA Status

```bash
kubectl get hpa testing-devops-hpa --watch
```

## Accessing the Application

### Get Service External IP

```bash
kubectl get service testing-devops-service
```

Wait for the `EXTERNAL-IP` to be assigned, then access:
```
http://<EXTERNAL-IP>
```

### Using Port Forward (for testing)

```bash
kubectl port-forward service/testing-devops-service 8080:80
```

Then access: http://localhost:8080

## Troubleshooting

### Pods not starting

```bash
# Describe pod
kubectl describe pod <pod-name>

# Check events
kubectl get events --sort-by=.metadata.creationTimestamp
```

### Image pull errors

If using a private registry:
```bash
kubectl create secret docker-registry regcred \
  --docker-server=<registry> \
  --docker-username=<username> \
  --docker-password=<password>
```

Add to deployment.yml:
```yaml
spec:
  imagePullSecrets:
  - name: regcred
```

### HPA not working

Ensure metrics-server is installed:
```bash
kubectl get deployment metrics-server -n kube-system
```

Install if missing:
```bash
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
```

## Cleanup

Remove all resources:

```bash
kubectl delete -f k8s/
```

Or individually:
```bash
kubectl delete hpa testing-devops-hpa
kubectl delete service testing-devops-service
kubectl delete deployment testing-devops
kubectl delete secret testing-devops-secret
```

## Production Considerations

1. **Secrets Management**: Use external secret managers (e.g., HashiCorp Vault, AWS Secrets Manager)
2. **Ingress**: Use Ingress controller instead of LoadBalancer for better routing
3. **Persistent Storage**: Add PersistentVolumeClaims if needed
4. **Resource Limits**: Adjust based on actual usage
5. **Monitoring**: Set up Prometheus/Grafana
6. **Logging**: Configure centralized logging (ELK, Loki)
7. **Network Policies**: Restrict pod-to-pod communication
8. **Pod Disruption Budgets**: Ensure availability during updates
9. **Resource Quotas**: Set namespace quotas
10. **Security**: Use Pod Security Standards/Policies
