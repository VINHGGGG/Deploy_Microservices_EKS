# Deploying a Microservices Application on Amazon EKS (ThinkBoard)

![Kubernetes](https://img.shields.io/badge/Kubernetes-1.37-326CE5?logo=kubernetes&logoColor=white)
![Amazon EKS](https://img.shields.io/badge/AWS-Amazon%20EKS-FF9900?logo=amazon-aws&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/CI-Kubeconform%20%26%20ShellCheck%20Passing-2088FF?logo=github-actions&logoColor=white)

Dự án triển khai ứng dụng Microservices **ThinkBoard** (Frontend React/Nginx, Backend Node.js/Express API, và Database MongoDB 7 lưu trữ bền vững trên Amazon EBS) lên **Amazon EKS** đa vùng sẵn sàng (Multi-AZ) trong môi trường **AWS Academy Learner Lab**.

- **Nhóm chủ đề:** Containers
- **Thành viên thực hiện:**
  - Lý Quang Vinh — MSSV: `22110267`
  - Nguyễn Duy Thanh — MSSV: `22110227`
- **Môi trường AWS:** `us-east-1` | Account ID: `058264217690` | IAM Role: `LabRole`

---

## 1. Kiến trúc hệ thống

- **Mạng (VPC):** 2 Availability Zones (`us-east-1a`, `us-east-1b`), cô lập hoàn toàn `api-service` (cổng `5001`) và `db-service` (cổng `27017`) bằng Kubernetes `ClusterIP`; chỉ mở duy nhất cổng `80` công khai qua AWS Classic Load Balancer (`frontend-service`).
- **Compute & Storage:** Cụm `eks-microservices-cluster` (`2 × t3.medium`, `AL2023_x86_64_STANDARD`), add-on `aws-ebs-csi-driver` cấp phát động `mongo-pvc` (`10Gi`, `ebs-gp3`).
- **Auto-Scaling (HPA v2):** Kubernetes Metrics Server + `HorizontalPodAutoscaler` (`autoscaling/v2`) cho `api-service` (`2–5` pods, ngưỡng `50%` CPU) và `frontend` (`2–4` pods, ngưỡng `60%` CPU).
- **Monitoring:** Add-on `amazon-cloudwatch-observability` (Container Insights), Custom Dashboard `thinkboard-eks-dashboard` (4 biểu đồ) và CloudWatch Alarm `thinkboard-node-high-cpu`.
- **Security & Governance:** Hardening `securityContext` (`automountServiceAccountToken: false`, `seccompProfile: RuntimeDefault`, `allowPrivilegeEscalation: false`, `capabilities.drop: ["ALL"]`), chuẩn hóa `requests/limits`, `ResourceQuota` và `LimitRange` cho namespace `thinkboard`.
- **CI/CD Validation:** GitHub Actions tự động kiểm tra toàn bộ Kubernetes YAML bằng **Kubeconform (`-strict`)** và kiểm tra bash script bằng **ShellCheck** trên mọi push/PR vào nhánh `main`.

![Sơ đồ kiến trúc Amazon EKS](./docs/architecture-diagram.png)
---

## 2. Cấu trúc thư mục

```text
.
├── .github/workflows/
│   └── ci-validate.yml               # GitHub Actions CI: Kubeconform & ShellCheck
├── docs/
│   ├── demo-script.md                # Kịch bản trình diễn cuối kỳ (phân vai Vinh/Thanh)
│   └── week3-logs/                   # Nhật ký đo tải HPA & dọn dẹp Tuần 3
├── k8s-manifests/
│   ├── 00-namespace.yaml             # Namespace thinkboard
│   ├── 01-storageclass.yaml          # StorageClass ebs-gp3
│   ├── 02-config-secret.yaml         # ConfigMap & Secret
│   ├── 03-db.yaml                    # MongoDB 7 + PVC 10Gi + Hardening
│   ├── 04-api-service.yaml           # ThinkBoard API + Probes + Anti-Affinity + Hardening
│   ├── 05-frontend.yaml              # Nginx Frontend + LoadBalancer + Hardening
│   ├── 06-hpa.yaml                   # HPA v2 (api-service & frontend)
│   └── 07-resource-quota.yaml        # ResourceQuota & LimitRange
├── monitoring/
│   └── cloudwatch-dashboard.json     # Cấu hình 4 biểu đồ CloudWatch Dashboard
├── screenshots/
│   ├── week2/                        # Minh chứng triển khai & 4 bài test thành phần Tuần 2
│   └── week3/                        # 13 ảnh minh chứng CI, Security, CloudWatch, HPA & Billing
├── scripts/
│   ├── 01-create-eks.sh              # Dựng cụm EKS, Node Group, EBS CSI & IMDSv2 HopLimit=2
│   ├── 02-cleanup-eks.sh             # Dọn sạch CloudWatch, ELB, PVC/EBS, Node Group & EKS
│   ├── 03-setup-monitoring.sh        # Cài Metrics Server, CloudWatch Insights, Dashboard & Alarm
│   └── 04-security-audit.sh          # Kiểm toán Security Group, ECR & Pod securityContext
└── worklog.md                        # Nhật ký công việc & sự cố từng tuần
```

---

## 3. Hướng dẫn triển khai & dọn dẹp nhanh

```bash
# Bước 1: Dựng cụm EKS & cấu hình EBS CSI / IMDSv2
bash scripts/01-create-eks.sh

# Bước 2: Cập nhật kubeconfig & triển khai ứng dụng + HPA + ResourceQuota
aws eks update-kubeconfig --region us-east-1 --name eks-microservices-cluster
kubectl apply -f k8s-manifests/

# Bước 3: Cài đặt Metrics Server, CloudWatch Container Insights, Dashboard & Alarm
bash scripts/03-setup-monitoring.sh

# Bước 4: Chạy kiểm toán bảo mật (Security Group, ECR, Pod securityContext)
bash scripts/04-security-audit.sh

# Bước 5: Dọn dẹp toàn bộ tài nguyên tính phí sau khi hoàn tất phiên Lab
bash scripts/02-cleanup-eks.sh
```

---

## 4. Tổng hợp kết quả kiểm thử (Tuần 2 & Tuần 3)

### 4.1. Kiểm thử chức năng & độ bền (Tuần 2 — `TC-01` → `TC-04`)

- **Hạ tầng EKS:** Cluster `eks-microservices-cluster` + Managed Node Group `2 × t3.medium` (AL2023) trải rộng 2 AZ (`us-east-1a`, `us-east-1b`), sử dụng `LabRole` và add-on `aws-ebs-csi-driver` (`HttpPutResponseHopLimit = 2`).
- **Triển khai Kubernetes:** Namespace `thinkboard` với 5 Pods (`1 db` gắn EBS `gp3` 10Gi, `2 api-service`, `2 frontend` mở công khai qua AWS ELB).

| Mã Test | Kịch bản kiểm thử thành phần | Kết quả |
| :---: | :--- | :---: |
| TC-01 | Truy cập công khai qua AWS ELB, `/api/health` & thao tác CRUD ThinkBoard | PASS |
| TC-02 | Độ bền dữ liệu MongoDB (EBS `gp3` Persistence) sau khi xóa Pod `db` | PASS |
| TC-03 | Mở rộng & thu gọn Pod thủ công (`api-service`: 2 → 3 → 2 replicas) | PASS |
| TC-04 | Tự phục hồi (Self-Healing) khi xóa Pod `frontend` không gián đoạn web | PASS |

- **TC-01 (Health Check & CRUD qua ELB):** `PASS` — 5/5 Pod Running, tạo/đọc/xóa dữ liệu qua ELB thành công.
- **TC-02 (Self-Healing):** `PASS` — Xóa Pod `api-service`, ReplicaSet tự khởi tạo lại trong vài giây.
- **TC-03 (Data Persistence trên EBS):** `PASS` — Xóa Pod `db`, dữ liệu MongoDB vẫn bảo toàn trên `mongo-pvc`.
- **TC-04 (Network Isolation):** `PASS` — Chỉ cổng `80` mở công khai; cổng `5001` và `27017` chỉ truy cập nội bộ.

### 4.2. Kiểm thử chịu tải, HPA, CloudWatch & Bảo mật (Tuần 3 — `TC-05` → `TC-09`)

| Giai đoạn kiểm thử (26/12/2026) | Mốc giờ | `api-service-hpa` (CPU / Pods) | `frontend-hpa` (CPU / Pods) | Worker Nodes (`kubectl top nodes`) | Minh chứng |
| :--- | :---: | :---: | :---: | :--- | :--- |
| **Baseline (TC-05)** | `20:11` | `2% / 50%` — `2` pods | `2% / 60%` — `2` pods | `3%` & `4%` CPU; `41%` & `35%` RAM | `05-hpa-baseline.log` |
| **Peak Load Scale-Up (TC-06 & TC-07)** | `20:30–20:31` | **`226% / 50%`** *(đỉnh `238%`)* — **`2 → 4 → 5` pods** | `2% / 60%` — `2` pods | `ip-10-0-1-4`: **`43%`** CPU (`847m`)<br>`ip-10-0-2-43`: **`42%`** CPU (`815m`) | `06-hpa-scaleup.log`, ảnh `08`, `09` |
| **Scale-Down (TC-08)** | `20:50` | **`2% / 50%`** — **`5 → 2` pods** | `2% / 60%` — `2` pods | Trở về mức tải nền | `07-hpa-scaledown.log`, ảnh `10` |

- **Security Audit (TC-09):** `PASS` — Xác minh Security Group, ECR và Pod `securityContext` (`03-security-hardening-check.jpg`, `04-security-group-audit.jpg`).
- **GitHub Actions CI:** `PASS (2/2)` — Kubeconform & ShellCheck (`01-github-actions-ci.png`).

---

## 5. Quản trị chi phí trên AWS Academy Learner Lab

- Toàn bộ tài nguyên tính phí (EKS Control Plane, 2 × `t3.medium`, ELB, EBS, CloudWatch Dashboard/Alarm/Add-on) đều được teardown ngay sau mỗi phiên kiểm thử bằng `scripts/02-cleanup-eks.sh`.
- **Chi phí đã đồng bộ trên Learner Lab (sau Tuần 3):** **`$0.40 / $100.00`** (còn dư `$99.60`, minh chứng tại `screenshots/week3/12-learner-lab-billing.png`).