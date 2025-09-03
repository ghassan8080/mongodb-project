#!/bin/bash

echo "Creating EKS cluster..."

# Create EKS cluster
aws eks create-cluster \
    --name mongodb-cluster \
    --region us-west-2 \
    --role-arn arn:aws:iam::302263041335:role/eks-cluster-role \
    --resources-vpc-config subnetIds=subnet-12345,subnet-67890,securityGroupIds=sg-12345 \
    --kubernetes-version 1.28

echo "Waiting for cluster to be ready..."
aws eks wait cluster-active --name mongodb-cluster --region us-west-2

echo "Updating kubeconfig..."
aws eks update-kubeconfig --name mongodb-cluster --region us-west-2

echo "Installing EBS CSI Driver..."
kubectl apply -k "github.com/kubernetes-sigs/aws-ebs-csi-driver/deploy/kubernetes/overlays/stable/?ref=release-1.27"

echo "Done! Cluster is ready."
