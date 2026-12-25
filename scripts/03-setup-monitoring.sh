
#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

CLUSTER_NAME="${CLUSTER_NAME:-eks-microservices-cluster}"
REGION="${AWS_REGION:-us-east-1}"
DASHBOARD_NAME="${DASHBOARD_NAME:-thinkboard-eks-dashboard}"
ALARM_NAME="${ALARM_NAME:-thinkboard-node-high-cpu}"
CPU_THRESHOLD="${CPU_THRESHOLD:-60}"

echo "=== [1/4] Installing Metrics Server ==="
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl rollout status deployment/metrics-server -n kube-system --timeout=120s

echo "=== [2/4] Enabling Amazon CloudWatch Observability Add-on ==="
if aws eks describe-addon \
  --cluster-name "$CLUSTER_NAME" \
  --addon-name amazon-cloudwatch-observability \
  --region "$REGION" >/dev/null 2>&1; then
  echo "Add-on amazon-cloudwatch-observability already exists. Skipping create."
else
  aws eks create-addon \
    --cluster-name "$CLUSTER_NAME" \
    --addon-name amazon-cloudwatch-observability \
    --region "$REGION"
fi

echo "Waiting for CloudWatch add-on to become ACTIVE..."
aws eks wait addon-active \
  --cluster-name "$CLUSTER_NAME" \
  --addon-name amazon-cloudwatch-observability \
  --region "$REGION" || echo "WARN: Wait timed out, check addon status manually."

echo "=== [3/4] Creating CloudWatch Dashboard: ${DASHBOARD_NAME} ==="
cd "$REPO_ROOT" || exit 1
aws cloudwatch put-dashboard \
  --dashboard-name "$DASHBOARD_NAME" \
  --dashboard-body "file://monitoring/cloudwatch-dashboard.json" \
  --region "$REGION"

echo "=== [4/4] Creating CloudWatch Alarm: ${ALARM_NAME} (CPU >= ${CPU_THRESHOLD}%) ==="
aws cloudwatch put-metric-alarm \
  --alarm-name "$ALARM_NAME" \
  --alarm-description "Trigger when average EKS node CPU utilization >= ${CPU_THRESHOLD}% for 2 minutes" \
  --namespace "ContainerInsights" \
  --metric-name "node_cpu_utilization" \
  --dimensions "Name=ClusterName,Value=${CLUSTER_NAME}" \
  --statistic "Average" \
  --period 60 \
  --evaluation-periods 2 \
  --threshold "$CPU_THRESHOLD" \
  --comparison-operator "GreaterThanOrEqualToThreshold" \
  --treat-missing-data "notBreaching" \
  --region "$REGION"

echo "=== Done! Check pods in amazon-cloudwatch & Dashboard in AWS Console ==="
kubectl get pods -n amazon-cloudwatch || true

