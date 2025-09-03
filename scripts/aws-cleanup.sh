#!/bin/bash

echo "🧹 Starting comprehensive AWS cleanup for mongodb-cluster resources..."

# Set the region
export AWS_DEFAULT_REGION=us-west-2

# Function to delete resources with error handling
delete_resource() {
    local resource_type=$1
    local resource_id=$2
    echo "Deleting $resource_type: $resource_id"
    if [ ! -z "$resource_id" ]; then
        aws $3 $4 $resource_id 2>/dev/null || echo "Could not delete $resource_type $resource_id"
    fi
}

echo "🔍 Finding and cleaning up resources..."

# 1. Delete EKS Cluster (if it exists)
echo "Checking for EKS cluster..."
if aws eks describe-cluster --name mongodb-cluster 2>/dev/null; then
    echo "🗑️ Deleting EKS cluster mongodb-cluster..."
    eksctl delete cluster --name mongodb-cluster --region us-west-2
fi

# 2. Find and delete Load Balancers
echo "Checking for Load Balancers..."
LBS=$(aws elbv2 describe-load-balancers --query 'LoadBalancers[*].LoadBalancerArn' --output text)
for lb in $LBS; do
    delete_resource "Load Balancer" "$lb" "elbv2" "delete-load-balancer --load-balancer-arn"
done

# 3. Find and delete NAT Gateways
echo "Checking for NAT Gateways..."
NATGWS=$(aws ec2 describe-nat-gateways --query 'NatGateways[?State!=`deleted`].NatGatewayId' --output text)
for natgw in $NATGWS; do
    delete_resource "NAT Gateway" "$natgw" "ec2" "delete-nat-gateway --nat-gateway-id"
done

# 4. Release Elastic IPs
echo "Checking for Elastic IPs..."
EIPS=$(aws ec2 describe-addresses --query 'Addresses[*].AllocationId' --output text)
for eip in $EIPS; do
    delete_resource "Elastic IP" "$eip" "ec2" "release-address --allocation-id"
done

# 5. Find and delete Security Groups
echo "Checking for Security Groups..."
SGS=$(aws ec2 describe-security-groups --filters "Name=tag:eksctl.cluster.k8s.io/v1alpha1/cluster-name,Values=mongodb-cluster" --query 'SecurityGroups[*].GroupId' --output text)
for sg in $SGS; do
    delete_resource "Security Group" "$sg" "ec2" "delete-security-group --group-id"
done

# 6. Delete Internet Gateway attachments and Internet Gateways
echo "Checking for Internet Gateways..."
VPCS=$(aws ec2 describe-vpcs --filters "Name=tag:eksctl.cluster.k8s.io/v1alpha1/cluster-name,Values=mongodb-cluster" --query 'Vpcs[*].VpcId' --output text)
for vpc in $VPCS; do
    IGW=$(aws ec2 describe-internet-gateways --filters "Name=attachment.vpc-id,Values=$vpc" --query 'InternetGateways[*].InternetGatewayId' --output text)
    for igw in $IGW; do
        echo "Detaching Internet Gateway $igw from VPC $vpc"
        aws ec2 detach-internet-gateway --internet-gateway-id $igw --vpc-id $vpc 2>/dev/null || true
        delete_resource "Internet Gateway" "$igw" "ec2" "delete-internet-gateway --internet-gateway-id"
    done
done

# 7. Delete Subnets
echo "Checking for Subnets..."
for vpc in $VPCS; do
    SUBNETS=$(aws ec2 describe-subnets --filters "Name=vpc-id,Values=$vpc" --query 'Subnets[*].SubnetId' --output text)
    for subnet in $SUBNETS; do
        delete_resource "Subnet" "$subnet" "ec2" "delete-subnet --subnet-id"
    done
done

# 8. Delete Route Tables
echo "Checking for Route Tables..."
for vpc in $VPCS; do
    RTS=$(aws ec2 describe-route-tables --filters "Name=vpc-id,Values=$vpc" --query 'RouteTables[?Associations[0].Main!=`true`].RouteTableId' --output text)
    for rt in $RTS; do
        delete_resource "Route Table" "$rt" "ec2" "delete-route-table --route-table-id"
    done
done

# 9. Delete VPCs
echo "Checking for VPCs..."
for vpc in $VPCS; do
    delete_resource "VPC" "$vpc" "ec2" "delete-vpc --vpc-id"
done

# 10. Check for any remaining volumes
echo "Checking for EBS volumes..."
VOLUMES=$(aws ec2 describe-volumes --filters "Name=tag:kubernetes.io/cluster/mongodb-cluster,Values=owned" --query 'Volumes[*].VolumeId' --output text)
for volume in $VOLUMES; do
    delete_resource "EBS Volume" "$volume" "ec2" "delete-volume --volume-id"
done

echo "✅ Cleanup completed!"
echo "Note: Some resources might take a few minutes to be fully deleted."
echo "You can run this script again after a few minutes to ensure all resources are cleaned up."
