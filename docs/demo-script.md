# Kịch bản Demo Cuối kỳ — Deploying a Microservices Application on Amazon EKS

- **Đề tài:** Deploying a Microservices Application on Amazon EKS (Nhóm chủ đề: Containers)
- **Thành viên trình bày:**
  - **Nguyễn Duy Thanh (22110227):** Phần 1 (Hạ tầng, CI/CD, Ứng dụng & Bảo mật) + Phần 4 (Dọn dẹp & Chi phí)
  - **Lý Quang Vinh (22110267):** Phần 2 (CloudWatch Monitoring) + Phần 3 (Load Test & HPA Auto-Scaling)
- **Thời lượng dự kiến:** 10 – 12 phút (không tính thời gian dựng cụm trước buổi demo)
- **Môi trường:** AWS Academy Learner Lab (`us-east-1`, Account `058264217690`, Cluster `eks-microservices-cluster`)

---

## 0. Chuẩn bị trước giờ Demo (T-25 phút)

> **Lưu ý:** Để không mất thời gian chờ tạo cụm EKS (~15 phút) trong lúc thuyết trình, nhóm chạy sẵn các bước dưới đây trước giờ bảo vệ và mở sẵn 3 tab trình duyệt: **GitHub Actions**, **AWS CloudWatch Dashboard (`thinkboard-eks-dashboard`)**, và **URL ứng dụng ThinkBoard (ELB)**.

```bash
# 1. Dựng cụm EKS, Node Group, EBS CSI & cấu hình IMDSv2 HopLimit=2
bash scripts/01-create-eks.sh

# 2. Cập nhật kubeconfig
aws eks update-kubeconfig --region us-east-1 --name eks-microservices-cluster

# 3. Triển khai toàn bộ ứng dụng, HPA và ResourceQuota
kubectl apply -f k8s-manifests/

# 4. Cài đặt Metrics Server, CloudWatch Container Insights, Dashboard & Alarm
bash scripts/03-setup-monitoring.sh

# 5. Lấy URL truy cập ứng dụng (ELB)
kubectl get svc frontend-service -n thinkboard
```

---

## Phần 1: Tổng quan Hạ tầng, CI/CD & Kiểm toán Bảo mật (3 phút — Thanh)

### 1.1. Trình bày CI/CD & Trạng thái cụm EKS
- Mở tab **GitHub Actions** chỉ vào workflow `Validate Kubernetes Manifests & AWS Scripts` (`2/2 Passed`: Kubeconform + ShellCheck).
- Chạy lệnh kiểm tra nhanh trạng thái Node, Pod, PVC và ResourceQuota:

```bash
kubectl get nodes -o wide
kubectl get pods,svc,pvc,hpa -n thinkboard -o wide
kubectl describe resourcequota thinkboard-quota -n thinkboard
```

- **Kết quả kỳ vọng:**
  - 2 Worker Nodes `t3.medium` phân bổ trên 2 AZ (`us-east-1a`, `us-east-1b`), trạng thái `Ready`.
  - 5/5 Pod (`db`, 2 `api-service`, 2 `frontend`) đều `1/1 Running`, `0` restart; `mongo-pvc` ở trạng thái `Bound` (`ebs-gp3`, `10Gi`).
  - `ResourceQuota` hiển thị rõ mức tiêu thụ hiện tại (`5/15` pods) nằm trong trần giới hạn.

### 1.2. Demo ứng dụng & Kiểm toán Bảo mật
- Mở tab **ThinkBoard Web UI** (URL ELB cổng 80): tạo nhanh 1 ghi chú mới để chứng minh luồng `ELB → frontend → api-service → MongoDB (EBS)` hoạt động thông suốt.
- Chạy kịch bản kiểm toán bảo mật:

```bash
bash scripts/04-security-audit.sh
```

- **Điểm nhấn cần nói với GVHD:**
  - Security Group công khai (`0.0.0.0/0`) chỉ mở duy nhất **cổng 80** trên ELB.
  - Cổng `5001` (`api-service`) và `27017` (`db-service`) dùng `ClusterIP`, hoàn toàn cô lập trong VPC.
  - Toàn bộ Pod đã tắt `automountServiceAccountToken: false`, bật `seccompProfile: RuntimeDefault`, `allowPrivilegeEscalation: false` và thu hồi Linux capabilities (`drop: ["ALL"]`).

---

## Phần 2: Giám sát tập trung với Amazon CloudWatch (2 phút — Vinh)

- Chuyển sang tab **AWS Console → CloudWatch → Container Insights** và mở Custom Dashboard **`thinkboard-eks-dashboard`**.
- Giới thiệu nhanh 4 biểu đồ đang cập nhật theo chu kỳ 60s:
  1. **Node CPU & Memory Utilization (%)**
  2. **ThinkBoard Namespace Pod CPU & Memory Utilization (%)**
  3. **Cluster Nodes & Running Pods (`thinkboard`)**
  4. **Network Traffic (RX/TX Bytes/sec)**
- Chuyển qua mục **CloudWatch Alarms** chỉ vào cảnh báo **`thinkboard-node-high-cpu`** (giám sát `node_cpu_utilization`, `period: 60s`, `evaluation-periods: 2`).

---

## Phần 3: Kiểm thử chịu tải (Load Test) & HPA Auto-Scaling (4 phút — Vinh)

### 3.1. Ghi nhận mức tải nền (Baseline)
Mở 2 cửa sổ terminal song song (Terminal A theo dõi HPA, Terminal B tạo tải):

```bash
# Terminal A: Theo dõi HPA theo thời gian thực
kubectl top nodes
kubectl get hpa -n thinkboard -w
```

- **Kết quả kỳ vọng:** `api-service-hpa` ở mức `~2%/50%` (`2` replicas), `frontend-hpa` ở mức `~2%/60%` (`2` replicas).

### 3.2. Kích hoạt Load Test (Scale-Up `2 → 4 → 5`)
Chạy lệnh tạo tải trên **Terminal B** (dùng `MSYS_NO_PATHCONV=1` nếu chạy trên Windows Git Bash):

```bash
# Terminal B: Khởi chạy pod load-generator trong namespace default (không ăn quota của thinkboard)
MSYS_NO_PATHCONV=1 kubectl run load-generator -n default --image=alpine:3.19 --restart=Never -- sh -c '
  apk add --no-cache apache2-utils &&
  (while true; do ab -q -n 50000 -c 40 http://api-service.thinkboard.svc.cluster.local:5001/api/health; done) &
  (while true; do ab -q -n 50000 -c 30 http://frontend-service.thinkboard.svc.cluster.local:80/ >/dev/null 2>&1; done) &
  wait
'
```

- **Quan sát sau ~1–2 phút:**
  - Trên Terminal A: `api-service-hpa` tăng vọt vượt ngưỡng `50%` (lên `~226%–238%`) và tự động scale `2 → 4 → 5` pods (`MAXPODS`).
  - Kiểm tra phân bổ Pod trên 2 Node:
    ```bash
    kubectl top pods -n thinkboard
    kubectl get pods -n thinkboard -o wide
    ```
  - Chuyển sang tab **CloudWatch Dashboard** (bấm Refresh): chỉ vào đỉnh CPU & Network tăng vọt khớp thời điểm chạy tải.

### 3.3. Dừng tải & Xác minh Scale-Down (`5 → 2`)
```bash
kubectl delete pod load-generator -n default --force --grace-period=0
```
- Giải thích ngắn: Sau cửa sổ ổn định (`stabilizationWindowSeconds: 60`), HPA sẽ tự động thu gọn `api-service` về lại `2` replicas (nếu hết giờ bảo vệ có thể mở ngay ảnh `screenshots/week3/10-hpa-scaledown.png` và log `docs/week3-logs/07-hpa-scaledown.log` để minh chứng).

---

## Phần 4: Quản trị Chi phí & Dọn dẹp Hạ tầng (1–2 phút — Thanh)

- Trình bày quy trình teardown tự động bằng `scripts/02-cleanup-eks.sh` (xóa CloudWatch Alarm/Dashboard/Add-on → xóa ELB → xóa Namespace/PVC/EBS → xóa Node Group → xóa EKS Cluster) nhằm tránh rò rỉ chi phí trên Learner Lab.
- Mở ảnh đối chiếu `screenshots/week3/12-learner-lab-billing.png` (`$0.40 / $100.00` đã đồng bộ sau Tuần 2–3).

---

## Phương án dự phòng (Backup Plan)

Nếu AWS Academy Learner Lab gặp sự cố khởi tạo hoặc mạng hội trường chập chờn trong giờ bảo vệ, nhóm trình chiếu trực tiếp bộ bằng chứng đã lưu sẵn trên nhánh `main`:
- **Ảnh chụp trực tiếp (13 ảnh):** `screenshots/week3/01..12-*`
- **Nhật ký thực thi (4 file log):** `docs/week3-logs/05-hpa-baseline.log`, `06-hpa-scaleup.log`, `07-hpa-scaledown.log`, `08-cleanup-eks.log`

---

## Gợi ý trả lời nhanh các câu hỏi Vấn đáp (Q&A)

1. **Tại sao HPA báo `226%` CPU?**
   Kubernetes HPA tính phần trăm theo `requests.cpu` (`100m` của `api-service`), không tính trên tổng CPU của node. Khi mỗi pod tiêu thụ `~226m` (sát mức trần `limits.cpu: 250m`), tỷ lệ là `226m / 100m = 226%`.
2. **Tại sao phải chỉnh `IMDSv2 HopLimit=2` trên Worker Nodes?**
   Mặc định AL2023 đặt `HopLimit=1` khiến container `ebs-csi-controller` (cách host 1 hop mạng) không lấy được credentials từ `LabRole` qua Instance Metadata Service, dẫn đến `CrashLoopBackOff` và `mongo-pvc` kẹt `Pending`.
3. **Tại sao `db` dùng chiến lược `Recreate` thay vì `RollingUpdate`?**
   Amazon EBS `gp3` có chế độ truy cập `ReadWriteOnce` (RWO) chỉ gắn được vào 1 node/pod tại một thời điểm; `Recreate` đảm bảo pod cũ dừng và nhả volume trước khi pod mới khởi tạo.