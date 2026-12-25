
#!/usr/bin/env bash
set -euo pipefail

CLUSTER_NAME="${CLUSTER_NAME:-eks-microservices-cluster}"
REGION="${AWS_REGION:-us-east-1}"
NAMESPACE="${NAMESPACE:-thinkboard}"

echo "=== [1/4] Security Groups linked to cluster ${CLUSTER_NAME} ==="
aws ec2 describe-security-groups \
  --region "$REGION" \
  --filters "Name=tag-key,Values=kubernetes.io/cluster/${CLUSTER_NAME}" \
  --query 'SecurityGroups[].[GroupId,GroupName,Description]' \
  --output table

echo "=== [2/4] Check inbound rules open to 0.0.0.0/0 (verify only port 80 is exposed publicly for app) ==="
aws ec2 describe-security-groups \
  --region "$REGION" \
  --filters "Name=tag-key,Values=kubernetes.io/cluster/${CLUSTER_NAME}" \
  --query 'SecurityGroups[].{GroupId:GroupId,Name:GroupName,PublicRules:IpPermissions[?IpRanges[?CidrIp==`0.0.0.0/0`]].{Proto:IpProtocol,From:FromPort,To:ToPort}}' \
  --output json

echo "=== [3/4] Check ECR repositories scanning & encryption settings ==="
for repo in thinkboard-api thinkboard-frontend; do
  echo "--- Repo: ${repo} ---"
  aws ecr describe-repositories \
    --repository-names "$repo" \
    --region "$REGION" \
    --query 'repositories[].[repositoryName,imageScanningConfiguration.scanOnPush,encryptionConfiguration.encryptionType]' \
    --output table || echo "INFO: Repository ${repo} not found or inaccessible."
done

echo "=== [4/4] Check Kubernetes Pod SecurityContext & Resources (${NAMESPACE}) ==="
kubectl get deployments -n "$NAMESPACE" -o jsonpath='{range .items[*]}{"Deployment: "}{.metadata.name}{"\n  automountServiceAccountToken: "}{.spec.template.spec.automountServiceAccountToken}{"\n  seccompProfile: "}{.spec.template.spec.securityContext.seccompProfile.type}{"\n"}{range .spec.template.spec.containers[*]}{"  Container: "}{.name}{"\n    allowPrivilegeEscalation: "}{.securityContext.allowPrivilegeEscalation}{"\n    capabilities.drop: "}{.securityContext.capabilities.drop}{"\n    capabilities.add: "}{.securityContext.capabilities.add}{"\n    requests: cpu="}{.resources.requests.cpu}{", mem="}{.resources.requests.memory}{"\n    limits: cpu="}{.resources.limits.cpu}{", mem="}{.resources.limits.memory}{"\n"}{end}{"\n"}{end}'

