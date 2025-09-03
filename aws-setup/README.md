# AWS Setup Guide

## Prerequisites
1. AWS Account
2. IAM User with appropriate permissions
3. AWS CLI installed and configured

## Required AWS Permissions
- AmazonEBSCSIDriverPolicy
- Additional permissions for EBS volume management

## Setup Instructions

1. Create IAM User:
   ```bash
   # Create IAM user through AWS Console or CLI
   aws iam create-user --user-name mongodb-k8s-user
   ```

2. Attach Required Policies:
   ```bash
   aws iam attach-user-policy --user-name mongodb-k8s-user --policy-arn arn:aws:iam::aws:policy/AmazonEBSCSIDriverPolicy
   ```

3. Generate Access Keys:
   ```bash
   aws iam create-access-key --user-name mongodb-k8s-user
   ```

4. Update Credentials:
   - Edit `aws-credentials-secret.yaml`
   - Replace placeholder values with your AWS credentials:
     - YOUR_AWS_ACCESS_KEY_ID
     - YOUR_AWS_SECRET_ACCESS_KEY
     - YOUR_AWS_REGION

## Verification
```bash
# Apply the credentials secret
kubectl apply -f aws-credentials-secret.yaml

# Verify the secret was created
kubectl get secret aws-credentials
```

## Security Notes
- Keep your AWS credentials secure
- Never commit aws-credentials-secret.yaml to version control
- Regularly rotate your AWS access keys
- Use IAM roles when possible instead of access keys
