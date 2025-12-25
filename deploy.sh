#!/bin/bash

# Kubernetes Deployment Script for testing-devops
# This script helps deploy the application to a Kubernetes cluster

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Functions
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ $1${NC}"
}

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    print_error "kubectl is not installed. Please install kubectl first."
    exit 1
fi

# Check if connected to cluster
if ! kubectl cluster-info &> /dev/null; then
    print_error "Not connected to a Kubernetes cluster. Please configure kubectl."
    exit 1
fi

print_success "Connected to Kubernetes cluster"

# Display current context
CONTEXT=$(kubectl config current-context)
print_info "Current context: $CONTEXT"

# Ask for confirmation
read -p "Deploy to this cluster? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    print_error "Deployment cancelled"
    exit 1
fi

# Deploy resources
print_info "Deploying Kubernetes resources..."

# 1. Create namespace
print_info "Creating namespace..."
kubectl apply -f k8s/namespace.yml
print_success "Namespace created"

# 2. Apply secret
print_info "Creating secrets..."
kubectl apply -f k8s/secret.yml
print_success "Secrets created"

# 3. Apply configmap
print_info "Creating configmap..."
kubectl apply -f k8s/configmap.yml
print_success "ConfigMap created"

# 4. Apply deployment
print_info "Creating deployment..."
kubectl apply -f k8s/deployment.yml
print_success "Deployment created"

# 5. Apply service
print_info "Creating service..."
kubectl apply -f k8s/service.yml
print_success "Service created"

# 6. Apply HPA (if metrics-server is available)
print_info "Creating HPA..."
if kubectl apply -f k8s/hpa.yml 2>/dev/null; then
    print_success "HPA created"
else
    print_error "HPA creation failed (metrics-server might not be installed)"
fi

# 7. Apply ingress (optional, commented by default)
# print_info "Creating ingress..."
# kubectl apply -f k8s/ingress.yml
# print_success "Ingress created"

# Wait for deployment to be ready
print_info "Waiting for deployment to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment/testing-devops -n testing-devops

print_success "Deployment is ready!"

# Display status
echo ""
print_info "Current status:"
kubectl get pods -n testing-devops -l app=testing-devops
echo ""
kubectl get service -n testing-devops testing-devops-service
echo ""

# Get service URL
SERVICE_TYPE=$(kubectl get service testing-devops-service -n testing-devops -o jsonpath='{.spec.type}')
if [ "$SERVICE_TYPE" == "LoadBalancer" ]; then
    print_info "Waiting for external IP..."
    EXTERNAL_IP=""
    while [ -z $EXTERNAL_IP ]; do
        EXTERNAL_IP=$(kubectl get service testing-devops-service -n testing-devops -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
        [ -z "$EXTERNAL_IP" ] && sleep 5
    done
    print_success "Application is accessible at: http://$EXTERNAL_IP"
else
    print_info "Service type is $SERVICE_TYPE"
    print_info "Use 'kubectl port-forward -n testing-devops service/testing-devops-service 8080:80' to access locally"
fi

# Show logs command
echo ""
print_info "To view logs, run:"
echo "  kubectl logs -n testing-devops -l app=testing-devops --tail=100 -f"

print_success "Deployment complete!"
