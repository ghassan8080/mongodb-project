# MongoDB on Kubernetes with EBS Storage

## Overview
This project deploys MongoDB with Mongo Express on Kubernetes using AWS EBS for persistent storage.

## Prerequisites
- Kubernetes cluster
- AWS EBS CSI Driver
- kubectl CLI
- AWS EBS permissions

## Quick Installation
```bash
./scripts/deploy-all.sh
```

## Check Status
```bash
./scripts/check-status.sh
```

## Cleanup
```bash
./scripts/cleanup.sh
```

## Project Structure
```
mongodb-project/
├── aws-setup/          # AWS credentials and setup
├── mongodb/            # MongoDB core components
├── mongo-express/      # Mongo Express web interface
├── scripts/           # Automation scripts
└── docs/             # Documentation
```

## Detailed Documentation
- [Installation Guide](docs/installation-guide.md)
- [Troubleshooting Guide](docs/troubleshooting.md)
- [AWS Setup Guide](aws-setup/README.md)

## Access Application
1. Get external IP:
```bash
kubectl get svc mongo-express-service
```
2. Access via browser:
   - `http://<external-ip>:8081`
   - Default credentials in `mongo-express-configmap.yaml`

## Features
- MongoDB deployment with persistent storage
- Mongo Express web interface
- AWS EBS integration
- Automated deployment scripts
- Comprehensive documentation

## Security Notes
- Update default passwords before production use
- Implement proper network policies
- Use AWS IAM roles in production
- Enable MongoDB authentication

## Contributing
1. Fork the repository
2. Create your feature branch
3. Commit your changes
4. Push to the branch
5. Create a new Pull Request
