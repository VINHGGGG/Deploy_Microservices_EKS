#!/usr/bin/env bash
set -euo pipefail

REGION="us-east-1"
CLUSTER_NAME="eks-microservices-cluster"
NODEGROUP_NAME="eks-microservices-ng"

echo "[1/4] Xoa LoadBalancer Service va Namespace (giai phong ELB & EBS)..."
kubectl delete svc frontend-service -n thinkboard --ignore-not-found
echo "Doi 60 giay de AWS go bo hoan toan ELB..."
sleep 60
kubectl delete namespace thinkboard --ignore-not-found
sleep 15

echo "[2/4] Dang xoa Managed Node Group..."
aws eks delete-nodegroup \
  --region "$REGION" \
  --cluster-name "$CLUSTER_NAME" \
  --nodegroup-name "$NODEGROUP_NAME"

aws eks wait nodegroup-deleted --region "$REGION" \
  --cluster-name "$CLUSTER_NAME" --nodegroup-name "$NODEGROUP_NAME"
echo "Da xoa xong Managed Node Group."


echo "=== Cleaning up CloudWatch Alarm, Dashboard & Observability Add-on ==="
aws cloudwatch delete-alarms \
  --alarm-names "${ALARM_NAME:-thinkboard-node-high-cpu}" \
  --region "$REGION" || true
aws cloudwatch delete-dashboards \
  --dashboard-names "${DASHBOARD_NAME:-thinkboard-eks-dashboard}" \
  --region "$REGION" || true
aws eks delete-addon \
  --cluster-name "$CLUSTER_NAME" \
  --addon-name amazon-cloudwatch-observability \
  --region "$REGION" || true

echo "=== Cleaning up CloudWatch Alarm, Dashboard & Observability Add-on ==="
aws cloudwatch delete-alarms \
  --alarm-names "${ALARM_NAME:-thinkboard-node-high-cpu}" \
  --region "$REGION" || true
aws cloudwatch delete-dashboards \
  --dashboard-names "${DASHBOARD_NAME:-thinkboard-eks-dashboard}" \
  --region "$REGION" || true
aws eks delete-addon \
  --cluster-name "$CLUSTER_NAME" \
  --addon-name amazon-cloudwatch-observability \
  --region "$REGION" || true

echo "[3/4] Dang xoa Amazon EKS Cluster..."
aws eks delete-cluster --region "$REGION" --name "$CLUSTER_NAME"
aws eks wait cluster-deleted --region "$REGION" --name "$CLUSTER_NAME"
echo "Da xoa xong EKS Cluster!"

echo "[4/4] Kiem tra nhanh xem con sot EC2 hay LoadBalancer nao khong..."
aws ec2 describe-instances --region "$REGION" \
  --filters "Name=instance-state-name,Values=running,pending" \
  --query "Reservations[].Instances[].InstanceId" --output table
aws elb describe-load-balancers --region "$REGION" \
  --query "LoadBalancerDescriptions[].LoadBalancerName" --output table
