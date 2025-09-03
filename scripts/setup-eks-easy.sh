#!/bin/bash

echo "Creating EKS cluster..."

# Create EKS cluster with eksctl
eksctl create cluster \
    --name mongodb-cluster \
    --region us-west-2 \
    --version 1.28 \
    --node-type t3.medium \
    --nodes 2 \
    --nodes-min 1 \
    --nodes-max 3 \
    --managed \
    --with-oidc

echo "Waiting for cluster to be ready..."
# eksctl waits automatically, no need for additional wait command

echo "Installing EBS CSI Driver..."
kubectl apply -k "github.com/kubernetes-sigs/aws-ebs-csi-driver/deploy/kubernetes/overlays/stable/?ref=release-1.28"

echo "Verifying installation..."
kubectl get nodes
kubectl get pods -n kube-system | grep ebs-csi-controller

echo "Done! Cluster is ready."
