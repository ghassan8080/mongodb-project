#!/bin/bash

echo "📊 MongoDB Project Status..."
echo "=========================="

echo "🟢 Pods:"
kubectl get pods -l project=mongodb-k8s

echo -e "\n🔌 Services:"
kubectl get svc -l project=mongodb-k8s

echo -e "\n💾 PVC & PV:"
kubectl get pvc
kubectl get pv

echo -e "\n📦 StorageClass:"
kubectl get sc mongodb-sc

echo -e "\n🔐 Secrets:"
kubectl get secrets | grep -E "(mongodb|aws)"

echo -e "\n⚙️ ConfigMaps:"
kubectl get cm | grep mongodb
