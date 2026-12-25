#!/usr/bin/env bash
set -euo pipefail

REGION="us-east-1"
ACCOUNT_ID="058264217690"
CLUSTER_NAME="eks-microservices-cluster"
NODEGROUP_NAME="eks-microservices-ng"
CLUSTER_ROLE_ARN="arn:aws:iam::${ACCOUNT_ID}:role/LabRole"
NODE_ROLE_ARN="arn:aws:iam::${ACCOUNT_ID}:role/LabRole"

echo "[0/5] Kiem tra phien dang nhap AWS..."
aws sts get-caller-identity --output table

echo "[1/5] Dang tra cuu Subnet ID tu ha tang VPC Tuan 1..."
SUBNET_1A=$(aws ec2 describe-subnets --region "$REGION" \
  --filters "Name=tag:Name,Values=eks-public-subnet-1a" \
  --query "Subnets[0].SubnetId" --output text)
SUBNET_1B=$(aws ec2 describe-subnets --region "$REGION" \
  --filters "Name=tag:Name,Values=eks-public-subnet-1b" \
  --query "Subnets[0].SubnetId" --output text)

if [[ -z "$SUBNET_1A" || "$SUBNET_1A" == "None" || -z "$SUBNET_1B" || "$SUBNET_1B" == "None" ]]; then
  echo "LOI: Khong tim thay eks-public-subnet-1a hoac eks-public-subnet-1b trong $REGION!"
  exit 1
fi
echo "Subnets tim thay: $SUBNET_1A, $SUBNET_1B"

echo "[2/5] Dang tao Amazon EKS Control Plane (~10-12 phut)..."
aws eks create-cluster \
  --region "$REGION" \
  --name "$CLUSTER_NAME" \
  --role-arn "$CLUSTER_ROLE_ARN" \
  --resources-vpc-config "subnetIds=${SUBNET_1A},${SUBNET_1B},endpointPublicAccess=true,endpointPrivateAccess=false" \
  --tags Project=EKS-Microservices,Owner=Thanh

aws eks wait cluster-active --region "$REGION" --name "$CLUSTER_NAME"
echo "EKS Control Plane da ACTIVE!"

echo "[3/5] Dang tao Managed Node Group (2 x t3.medium, ~5-7 phut)..."
aws eks create-nodegroup \
  --region "$REGION" \
  --cluster-name "$CLUSTER_NAME" \
  --nodegroup-name "$NODEGROUP_NAME" \
  --subnets "$SUBNET_1A" "$SUBNET_1B" \
  --node-role "$NODE_ROLE_ARN" \
  --instance-types t3.medium \
  --ami-type AL2023_x86_64_STANDARD \
  --disk-size 20 \
  --scaling-config minSize=2,maxSize=3,desiredSize=2 \
  --tags Project=EKS-Microservices,Owner=Thanh

echo "=== Auto-fixing IMDSv2 HopLimit=2 for Worker Nodes ==="
INSTANCE_IDS="$(aws ec2 describe-instances \
  --region "$REGION" \
  --filters "Name=tag:eks:cluster-name,Values=${CLUSTER_NAME}" "Name=instance-state-name,Values=running" \
  --query "Reservations[].Instances[].InstanceId" \
  --output text)"

if [ -n "$INSTANCE_IDS" ]; then
  for id in $INSTANCE_IDS; do
    echo "Setting HttpPutResponseHopLimit=2 on ${id}..."
    aws ec2 modify-instance-metadata-options \
      --region "$REGION" \
      --instance-id "$id" \
      --http-put-response-hop-limit 2 \
      --http-endpoint enabled >/dev/null
  done
  echo "Done updating IMDSv2 HopLimit=2."
else
  echo "WARN: No running worker instances found for cluster ${CLUSTER_NAME}."
fi

aws eks wait nodegroup-active --region "$REGION" \
  --cluster-name "$CLUSTER_NAME" --nodegroup-name "$NODEGROUP_NAME"
echo "Managed Node Group da ACTIVE!"

echo "[4/5] Dang cai dat add-on aws-ebs-csi-driver cho MongoDB PVC..."
aws eks create-addon \
  --region "$REGION" \
  --cluster-name "$CLUSTER_NAME" \
  --addon-name aws-ebs-csi-driver || true

echo "[5/5] Dang cap nhat kubeconfig va kiem tra Nodes..."
aws eks update-kubeconfig --region "$REGION" --name "$CLUSTER_NAME"
kubectl get nodes -o wide