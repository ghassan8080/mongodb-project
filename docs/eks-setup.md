# EKS Cluster Setup Guide

## Prerequisites

### 1. Install Required Tools
```bash
# Install AWS CLI
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install

# Install eksctl
curl --silent --location "https://github.com/weaveworks/eksctl/releases/latest/download/eksctl_$(uname -s)_amd64.tar.gz" | tar xz -C /tmp
sudo mv /tmp/eksctl /usr/local/bin
```

### 2. Configure AWS CLI
```bash
aws configure
# Enter your AWS credentials when prompted
```

## Quick Setup Using eksctl

Instead of manual setup, we can use eksctl to create everything we need:

```bash
eksctl create cluster \
    --name mongodb-cluster \
    --region us-west-2 \
    --node-type t3.medium \
    --nodes 2 \
    --nodes-min 1 \
    --nodes-max 3 \
    --with-oidc \
    --ssh-access \
    --ssh-public-key your-key \
    --managed
```

This command will:
1. Create a VPC
2. Create subnets
3. Create security groups
4. Create IAM roles
5. Create EKS cluster
6. Create node group

## Manual Setup Steps (if needed)

### 1. Create VPC
```bash
aws ec2 create-vpc --cidr-block 10.0.0.0/16 --tag-specifications 'ResourceType=vpc,Tags=[{Key=Name,Value=eks-vpc}]'
```

### 2. Create Subnets
```bash
aws ec2 create-subnet --vpc-id <vpc-id> --cidr-block 10.0.1.0/24 --availability-zone us-west-2a
aws ec2 create-subnet --vpc-id <vpc-id> --cidr-block 10.0.2.0/24 --availability-zone us-west-2b
```

### 3. Create IAM Roles
```bash
# Create EKS cluster role
aws iam create-role \
    --role-name eks-cluster-role \
    --assume-role-policy-document '{
      "Version": "2012-10-17",
      "Statement": [
        {
          "Effect": "Allow",
          "Principal": {
            "Service": "eks.amazonaws.com"
          },
          "Action": "sts:AssumeRole"
        }
      ]
    }'

# Attach required policies
aws iam attach-role-policy \
    --role-name eks-cluster-role \
    --policy-arn arn:aws:iam::aws:policy/AmazonEKSClusterPolicy
```

### 4. Create Security Group
```bash
aws ec2 create-security-group \
    --group-name eks-cluster-sg \
    --description "Security group for EKS cluster" \
    --vpc-id <vpc-id>
```

## Post-Setup

### 1. Install EBS CSI Driver
```bash
kubectl apply -k "github.com/kubernetes-sigs/aws-ebs-csi-driver/deploy/kubernetes/overlays/stable/?ref=release-1.27"
```

### 2. Verify Setup
```bash
# Check nodes
kubectl get nodes

# Check EBS CSI Driver
kubectl get pods -n kube-system | grep ebs-csi-controller
```
