#!/bin/bash

echo "🗑️ Cleaning up MongoDB project..."

# Delete in reverse order
kubectl delete -f mongo-express/ --recursive --ignore-not-found=true
kubectl delete -f mongodb/ --recursive --ignore-not-found=true
kubectl delete -f aws-setup/ --ignore-not-found=true

echo "✅ Cleanup completed successfully!"
