# Troubleshooting Guide

## Common Issues

### PVC Stuck in Pending
- **Cause**: EBS CSI Driver not installed or configured properly
- **Solution**: 
  ```bash
  kubectl describe pvc mongodb-pvc
  kubectl get csidriver
  ```

### Pod CrashLoopBackOff
- **Cause**: Incorrect secrets or missing volume mounts
- **Solution**:
  ```bash
  kubectl logs <pod-name>
  kubectl describe pod <pod-name>
  ```

### Cannot Access Mongo Express
- **Cause**: Service configuration or MongoDB connection issues
- **Solution**:
  ```bash
  kubectl get svc
  kubectl port-forward svc/mongo-express-service 8081:8081
  ```

### AWS Permissions Issues
- **Cause**: Insufficient IAM permissions
- **Solution**: Verify IAM user/role has `AmazonEBSCSIDriverPolicy`

## Debug Commands
```bash
# Check all resources
kubectl get all -l project=mongodb-k8s

# Check events
kubectl get events --sort-by=.metadata.creationTimestamp

# Check logs
kubectl logs -l app=mongodb
kubectl logs -l app=mongo-express
```

## Storage Issues
### Volume Not Attaching
```bash
# Check PV status
kubectl get pv
kubectl describe pv <pv-name>

# Check StorageClass
kubectl get sc mongodb-sc
```

### Data Persistence Issues
1. Verify PVC is bound:
```bash
kubectl get pvc mongodb-pvc
```
2. Check volume mounts:
```bash
kubectl describe pod -l app=mongodb
```

## Network Issues
### Service Discovery Problems
```bash
# Test MongoDB connectivity
kubectl run mongodb-test --rm -it --image=mongo -- \
  mongo mongodb-service:27017 -u admin -p password123

# Check DNS resolution
kubectl run dnsutils --rm -it --image=gcr.io/kubernetes-e2e-test-images/dnsutils -- \
  nslookup mongodb-service
```

## Security Issues
### Authentication Failures
1. Verify secrets are created:
```bash
kubectl get secrets
```
2. Check secret contents (encoded):
```bash
kubectl get secret mongodb-secret -o yaml
```
3. Verify environment variables in pods:
```bash
kubectl exec <pod-name> -- env | grep MONGO
```

## Recovery Procedures
### MongoDB Recovery
1. Scale down deployment:
```bash
kubectl scale deployment mongodb --replicas=0
```
2. Backup data (if possible):
```bash
kubectl exec mongodb-pod -- mongodump
```
3. Scale up deployment:
```bash
kubectl scale deployment mongodb --replicas=1
```

### Complete Reset
```bash
# Run cleanup script
./scripts/cleanup.sh

# Delete persistent volumes if needed
kubectl delete pv --all

# Redeploy
./scripts/deploy-all.sh
```
