# Installation Guide

## Step 1: AWS Setup
1. Create IAM user with `AmazonEBSCSIDriverPolicy`
2. Generate access keys
3. Create IAM role for EBS CSI Driver
4. Update `aws-setup/aws-credentials-secret.yaml` with your credentials

## Step 2: Verify Prerequisites
```bash
# Check EBS CSI Driver
kubectl get csidriver

# Check nodes
kubectl get csinode
```

## Step 3: Deploy
```bash
# Option 1: Use script
./scripts/deploy-all.sh

# Option 2: Manual deployment
kubectl apply -f aws-setup/
kubectl apply -f mongodb/
kubectl apply -f mongo-express/
```

## Step 4: Verify Deployment
```bash
./scripts/check-status.sh
```

## Step 5: Access Mongo Express
1. Get LoadBalancer IP:
```bash
kubectl get svc mongo-express-service
```
2. Access via browser:
   - http://<LoadBalancer-IP>:8081
   - or http://<node-ip>:31000

## Step 6: MongoDB Connection
- Within the cluster: `mongodb-service:27017`
- Authentication:
  - Username: admin (from mongodb-secret)
  - Password: password123 (from mongodb-secret)

## Step 7: Cleanup
When done:
```bash
./scripts/cleanup.sh
```

## Notes
- Keep your AWS and MongoDB credentials secure
- Monitor resource usage
- Implement backup strategy for production use
