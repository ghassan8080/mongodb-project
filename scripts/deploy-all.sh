#!/bin/bash
set -e

# Function to check if a resource exists
check_resource() {
    local resource_type=$1
    local resource_name=$2
    kubectl get $resource_type $resource_name &> /dev/null
}

# Function to wait for deployment
wait_for_deployment() {
    local deployment_name=$1
    local timeout=$2
    echo "⏳ Waiting for deployment $deployment_name to be ready..."
    kubectl wait --for=condition=available deployment/$deployment_name --timeout=${timeout}s
}

# Function to verify MongoDB connection
verify_mongodb() {
    local pod_name=$(kubectl get pod -l app=mongodb -o jsonpath="{.items[0].metadata.name}")
    echo "� Verifying MongoDB connection..."
    kubectl exec $pod_name -- mongosh --eval "db.adminCommand('ping')" || return 1
}

echo "�🚀 Starting MongoDB project deployment..."

# Phase 1: Check Prerequisites
echo "📋 Checking prerequisites..."
if ! check_resource storageclass mongodb-sc; then
    echo "Creating StorageClass..."
    kubectl apply -f mongodb/mongodb-storageclass.yaml
fi

# Phase 2: MongoDB Setup
echo "🔑 Creating MongoDB secrets..."
kubectl apply -f mongodb/mongodb-secret.yaml

echo "💾 Creating MongoDB PVC..."
kubectl apply -f mongodb/mongodb-pvc.yaml

echo "🍃 Deploying MongoDB..."
kubectl apply -f mongodb/mongodb-deployment.yaml
kubectl apply -f mongodb/mongodb-service.yaml

# Wait for MongoDB deployment
wait_for_deployment mongodb 300 || {
    echo "❌ MongoDB deployment failed!"
    exit 1
}

# Verify MongoDB is running correctly
echo "🔍 Verifying MongoDB..."
sleep 10  # Give some time for the pod to initialize
if ! verify_mongodb; then
    echo "❌ MongoDB verification failed!"
    exit 1
fi

# Phase 3: Mongo Express Setup
echo "⚙️ Creating Mongo Express ConfigMap..."
kubectl apply -f mongo-express/mongo-express-configmap.yaml

echo "🖥️ Deploying Mongo Express..."
kubectl apply -f mongo-express/mongo-express-deployment.yaml
kubectl apply -f mongo-express/mongo-express-service.yaml

# Wait for Mongo Express deployment
wait_for_deployment mongo-express 300 || {
    echo "❌ Mongo Express deployment failed!"
    exit 1
}

# Get service information
echo "✅ Deployment completed successfully!"
echo "� Getting service information..."
MONGO_EXPRESS_URL=$(kubectl get svc mongo-express-service -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
MONGO_EXPRESS_PORT=$(kubectl get svc mongo-express-service -o jsonpath='{.spec.ports[0].port}')

echo ""
echo "📝 Deployment Summary:"
echo "----------------------"
echo "MongoDB Status:"
kubectl get pods -l app=mongodb
echo ""
echo "Mongo Express Status:"
kubectl get pods -l app=mongo-express
echo ""
echo "🌐 Access Information:"
echo "----------------------"
echo "MongoDB (Internal): mongodb-service:27017"
echo "Mongo Express URL: http://$MONGO_EXPRESS_URL:$MONGO_EXPRESS_PORT"
echo ""
echo "🔐 Credentials:"
echo "----------------------"
echo "MongoDB Admin - Check mongodb-secret"
echo "Mongo Express - Check mongo-express-configmap"
echo ""
echo "📊 To check status anytime, run: ./scripts/check-status.sh"
echo "🗑️  To cleanup, run: ./scripts/cleanup.sh"
