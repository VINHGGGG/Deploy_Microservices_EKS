# Project Worklog: Deploying a Microservices Application on Amazon EKS

## Thông tin chung
- **Đề tài:** Deploying a Microservices Application on Amazon EKS (Group: Containers)
- **Thành viên 1:** Lý Quang Vinh (MSSV: 22110267) – *Phụ trách: Ứng dụng MERN, Containerization (Docker/ECR), Quản lý Repo & EKS Cluster*
- **Thành viên 2:** Nguyễn Duy Thanh (MSSV: 22110227 ) – *Phụ trách: Hạ tầng mạng VPC/Subnets/Routing, Sơ đồ kiến trúc, Kubernetes Manifests & Monitoring*
- **AWS Region:** `us-east-1` (N. Virginia)
- **AWS Account ID:** `058264217690`

---

## Tổng hợp thời gian thực hiện – Week 1 (10/12/2026 – 14/12/2026)

| Thành viên | Mục tiêu tối thiểu | Tổng giờ thực tế | Trạng thái |
| :--- | :---: | :---: | :---: |
| **Lý Quang Vinh** | 8.0 giờ / tuần | **9.0 giờ** | Đạt yêu cầu |
| **Nguyễn Duy Thanh** | 8.0 giờ / tuần | **8.5 giờ** | Đạt yêu cầu |

---

## Nhật ký công việc chi tiết – Week 1

| Ngày | Thành viên | Hạng mục công việc | Kết quả đạt được (Deliverables) | Số giờ | Phần có hỗ trợ từ AI (AI-assisted) |
| :--- | :--- | :--- | :--- | :---: | :--- |
| 10/12/2026 | Lý Quang Vinh | Khởi tạo môi trường AWS Learner Lab, cài CLI & dựng khung Git Repo | Khởi động Lab, khóa vùng `us-east-1`, kiểm tra ARN của `LabEksClusterRole` và `LabRole`. Cài đặt `git`, `aws-cli`, `kubectl`, `eksctl`, `docker`; cấu hình `~/.aws/credentials` và khởi tạo GitHub repository chung. | 2.0 | **Có (Gemini):** Hướng dẫn xử lý lỗi biến môi trường `PATH` cho `eksctl` trên Git Bash và cấu hình nhánh mặc định `main`. |
| 10/12/2026 | Lý Quang Vinh | Chuẩn bị mã nguồn ứng dụng MERN ThinkBoard & phân tách 3 tầng | Rà soát cấu trúc mã nguồn Frontend (Vite/React) và Backend (Express), thiết kế phương án tách thành 3 microservices độc lập (`frontend`, `api-service`, `db`). | 2.0 | **Không:** Tự chuẩn bị mã nguồn và phân tích cấu trúc ứng dụng. |
| 10/12/2026 | Nguyễn Duy Thanh | Nghiên cứu dịch vụ AWS EKS & Cài đặt công cụ cục bộ | Tìm hiểu kiến trúc Amazon EKS (Control Plane, Managed Node Group), giới hạn tài nguyên Learner Lab (`t3.medium`, EBS ≤ 100 GB). Cài đặt bộ công cụ CLI trên máy cá nhân và clone repository chung. | 2.0 | **Không:** Tự nghiên cứu tài liệu AWS Academy và cài đặt công cụ. |
| 10/12/2026 | Nguyễn Duy Thanh | Thiết kế kiến trúc mạng VPC & phác thảo luồng kết nối hệ thống | Thiết kế dải mạng CIDR `10.0.0.0/16` trên 2 AZ (`us-east-1a`, `us-east-1b`), lựa chọn mô hình 2 Public Subnets (bật Auto-assign Public IP) thay cho NAT Gateway để tối ưu chi phí Lab. | 2.0 | **Có (Gemini):** Tham khảo giải pháp tối ưu chi phí mạng VPC cho Amazon EKS trên môi trường Learner Lab. |
| 11/12/2026 | Lý Quang Vinh | Dockerize ứng dụng MERN & kiểm thử 3 Microservices ở local | Tái cấu trúc `server.js` (bổ sung `/api/health`, loại bỏ phụ thuộc Redis ngoài), viết `Dockerfile` (multi-stage cho Vite/Nginx và Node.js), `nginx.conf` và `docker-compose.yml`. Chạy test CRUD thành công và chụp bằng chứng local. | 3.0 | **Có (Gemini):** Tham khảo cấu hình `nginx.conf` reverse proxy `/api/` sang `api-service:5001` và tối ưu `Dockerfile` multi-stage. |
| 11/12/2026 | Lý Quang Vinh | Tạo Amazon ECR Repositories & Đẩy Docker Images lên AWS | Tạo 2 kho chứa ECR (`thinkboard-frontend` gắn tag `Owner=Lý Quang Vinh`, `thinkboard-api` gắn tag `Owner=Thanh`). Build và đẩy thành công 2 image phiên bản `v1.0` lên ECR (`058264217690.dkr.ecr.us-east-1.amazonaws.com`), chụp ảnh bằng chứng Console/CLI. | 2.0 | **Có (Gemini):** Tham khảo cú pháp lệnh `aws ecr get-login-password` và gắn tag khi tạo repository. |
| 13/12/2026 | Nguyễn Duy Thanh | Vẽ sơ đồ kiến trúc (draw.io), tổng hợp Evidence & chốt sổ Week 1 | Vẽ hoàn chỉnh sơ đồ kiến trúc tổng thể (`.drawio` và `.png`) lưu vào `docs/`. Kiểm tra ảnh chụp bằng chứng trong `screenshots/week1/` (rõ Account ID, Region, ngày giờ), xác nhận chi phí Week 1 = $0.00. | 2.5 | **Có (Gemini):** Tham khảo danh sách thông số cần hiển thị trên sơ đồ kiến trúc. |
| 14/12/2026 | Nguyễn Duy Thanh | Dựng hạ tầng mạng VPC, Subnets, IGW & gắn Tag chuẩn EKS bằng CLI | Sử dụng AWS CLI tạo VPC (`eks-microservices-vpc`, bật DNS hostnames), 2 Public Subnets (`10.0.1.0/24`, `10.0.2.0/24`), Internet Gateway, Public Route Table (`0.0.0.0/0 -> IGW`) và gắn đầy đủ tag `Project=EKS-Microservices`, `Owner=Thanh`, `kubernetes.io/role/elb=1`. | 2.0 | **Có (Gemini):** Tham khảo bộ lệnh `aws ec2` CLI và các tag kỹ thuật bắt buộc (`kubernetes.io/role/elb=1`) để EKS tự nhận diện Load Balancer. |

---

## Cam kết minh bạch sử dụng AI & Kiểm soát chi phí (Week 1)
1. **Minh bạch AI (AI-Assisted Declaration):** Các công cụ AI (Gemini) chỉ được sử dụng để tham khảo cú pháp CLI, mẫu cấu hình `Dockerfile`/`nginx.conf` và rà soát lỗi. Toàn bộ hạ tầng AWS (VPC, Subnets, IGW, Route Table, ECR) và container đều được hai thành viên trực tiếp triển khai, kiểm thử thực tế trên AWS Learner Lab và nắm rõ nguyên lý hoạt động để sẵn sàng giải trình khi vấn đáp.
2. **Kiểm soát chi phí:** Trong Week 1, nhóm chỉ khởi tạo các tài nguyên nền không phát sinh phí theo giờ (VPC, Subnets, IGW, Route Table, ECR). Cụm EKS Cluster và Managed Node Group sẽ chỉ được khởi tạo ở Week 2 trong thời gian thực hành và xóa ngay sau mỗi phiên làm việc.

## Week 2 (12/12/2026 – 19/12/2026) — Core EKS Implementation & Component Testing

| Thành viên | Ngày | Hạng mục công việc | Số giờ | AI-assisted | Minh chứng / Commit |
| :--- | :---: | :--- | :---: | :--- | :--- |
| Lý Quang Vinh (22110267) | 15–17/12 | Thiết kế và viết trọn bộ 6 tệp Kubernetes Manifests (`k8s-manifests/00..05`): Namespace `thinkboard`, ConfigMap, Secret, StorageClass `ebs-gp3`, PVC `mongo-pvc` (10Gi), Deployment/Service cho `db`, `api-service` (liveness/readiness probe `/api/health`, podAntiAffinity) và `frontend` (AWS LoadBalancer). | 3.5 | Có (tham khảo mẫu manifest YAML & probe trên Gemini) | `d715b05` |
| Nguyễn Duy Thanh (22110227) | 16–18/12 | Viết bộ kịch bản tự động hóa AWS CLI (`scripts/01-create-eks.sh`, `scripts/02-cleanup-eks.sh`) kế thừa 2 Public Subnets Tuần 1; xử lý giới hạn `iam:PassRole` của Learner Lab bằng `LabRole`. | 3.5 | Có (tham khảo cú pháp AWS CLI EKS & kịch bản dọn dẹp) | `4a095e2`, `808f73c` |
| Nguyễn Duy Thanh (22110227) | 19/12 | Khởi tạo Amazon EKS Control Plane (`eks-microservices-cluster`), Managed Node Group (`2 × t3.medium`, AL2023, Multi-AZ `us-east-1a/1b`) và cài đặt add-on `aws-ebs-csi-driver`. | 3.0 | Không (trực tiếp thực thi & xử lý trên AWS Learner Lab) | `f86f3d7`, `screenshots/week2/` |
| Lý Quang Vinh (22110267) | 19/12 | Cập nhật cấu trúc thư mục repo và thư mục scripts; phối hợp chẩn đoán và khắc phục lỗi `ebs-csi-controller` HTTP 500 (IMDSv2 401 trên AL2023) bằng cách nâng `HttpPutResponseHopLimit = 2`; triển khai 3 microservices lên EKS và thực hiện 4 bài kiểm thử thành phần (ELB + `/api/health` + CRUD, MongoDB EBS Persistence, Manual Scaling 2→3→2, Self-healing). | 3.5 | Có (hỗ trợ phân tích log lỗi IMDSv2 trên AL2023) | `d0ea4da`, `5264dbe`, `f86f3d7` |
| Nguyễn Duy Thanh (22110227) | 19/12 | Phối hợp kiểm thử self-healing, chạy script `02-cleanup-eks.sh` xóa sạch ELB, PVC/EBS, Managed Node Group và EKS Cluster; xác minh trên AWS Console không còn tài nguyên tính phí. | 2.5 | Không | `screenshots/week2/10-cleanup-verified.png` |
| Lý Quang Vinh (22110267) | 19/12 | Tổng hợp nhật ký kiểm thử, ảnh minh chứng, cập nhật `worklog.md`, `README.md` và hoàn thiện Báo cáo tiến độ Tuần 2. | 2.0 | Có (hỗ trợ rà soát bố cục báo cáo) | Commit chốt tài liệu Tuần 2 |

**Tổng thời lượng Tuần 2:** Lý Quang Vinh: **9.0 giờ** | Nguyễn Duy Thanh: **9.0 giờ** (đạt yêu cầu ≥ 8.0 giờ/SV).

## Week 3 (22/12/2026 – 26/12/2026): Integration (HPA & Load Test), Security Hardening, CloudWatch Monitoring & CI/CD

### 1. Phân công & Thời gian thực hiện

| Thành viên | Nhiệm vụ chính (Offline & Online trên AWS Learner Lab) | Mã Commit tiêu biểu | Số giờ |
| :--- | :--- | :--- | :---: |
| **Lý Quang Vinh** (`22110267`) | • Thiết kế `06-hpa.yaml` (HPA v2 cho `api-service` & `frontend`)<br>• Gia cố `securityContext`, tinh chỉnh `requests/limits` cho `03..05-*.yaml` và bổ sung `07-resource-quota.yaml`<br>• Thiết lập GitHub Actions CI (`.github/workflows/ci-validate.yml` — Kubeconform & ShellCheck)<br>• **Online (Pha 3):** Khởi tạo phiên Lab, cập nhật `kubeconfig`, đo baseline (`20:11`), chạy Load Test (`ab`) kích hoạt HPA scale `2 → 4 → 5` (`20:31`) và scale down về `2` (`20:50`), chụp ảnh CloudWatch & Billing, tổng hợp log/ảnh & báo cáo Tuần 3 | `57030e5`, `c8a0bc3`, `04d0920`, `51618b7`, `078b32c` | **10.0h** |
| **Nguyễn Duy Thanh** (`22110227`) | • Tạo cấu hình Dashboard `monitoring/cloudwatch-dashboard.json`<br>• Viết `scripts/03-setup-monitoring.sh` & `scripts/04-security-audit.sh`<br>• Nâng cấp `01-create-eks.sh` (IMDSv2) & `02-cleanup-eks.sh` (dọn CloudWatch); sửa lỗi ShellCheck<br>• **Online (Pha 1, Pha 2 & Pha 4):** Dựng cụm EKS, xử lý IMDSv2 HopLimit=2 cho `ebs-csi`, deploy ứng dụng & khôi phục `05-frontend.yaml`, cài Metrics Server/CloudWatch, apply HPA, chạy audit bảo mật và teardown sạch tài nguyên | `b6ea1b9`, `bae3163`, `7f172a4`, `407899c` | **10.0h** |

- **Tổng thời gian Tuần 3:** **20.0 giờ** (`10.0h + 10.0h`)
- **Kết quả kiểm thử:** `PASS 5/5` (`TC-05` → `TC-09`); GitHub Actions CI `2/2 Passed`; chi phí đồng bộ hiển thị trên Learner Lab: **`$0.40 / $100.00`**.

---

### 2. Các sự cố gặp phải trong Tuần 3 & Cách xử lý

1. **ShellCheck báo lỗi `SC2148` và `SC1128` trên GitHub Actions CI:**
   - *Nguyên nhân:* Hai file `03-setup-monitoring.sh` và `04-security-audit.sh` lần đầu bị commit khi chưa lưu nội dung (`0` byte), sau đó dòng shebang `#!/usr/bin/env bash` bị đẩy xuống dòng 2 do dư dòng trống đầu file.
   - *Khắc phục:* Ghi đầy đủ nội dung chuẩn UTF-8/LF và đưa shebang lên đúng dòng 1 (`7f172a4`) → CI xanh `2/2 Passed`.
2. **Khối `IMDSv2 HopLimit=2` trong `01-create-eks.sh` chạy trước khi Worker Nodes sẵn sàng:**
   - *Nguyên nhân:* Lệnh truy vấn EC2 chạy sớm trước khi Node Group hoàn tất tạo máy ảo nên `HopLimit` vẫn giữ mặc định `1`, làm `ebs-csi-controller` bị `CrashLoopBackOff` (`1/6`), kéo theo `mongo-pvc` kẹt `Pending` và `api-service` crash.
   - *Khắc phục:* Đợi Node Group `ACTIVE`, nâng `HttpPutResponseHopLimit=2` cho cả 2 worker node và `rollout restart` `ebs-csi-controller` cùng `api-service` → 5/5 Pod lên `1/1 Running`.
3. **`frontend-service` báo `NotFound` dù đã `kubectl apply -f 05-frontend.yaml`:**
   - *Nguyên nhân:* File `05-frontend.yaml` bị dán nhầm nội dung của `04-api-service.yaml` (cùng dung lượng `1921` byte nên vẫn vượt qua Kubeconform).
   - *Khắc phục:* Khôi phục đúng manifest `Deployment/frontend` và `Service/frontend-service` (`LoadBalancer`), apply lại và đẩy commit sửa lỗi (`407899c`).
4. **Pod `load-generator` lỗi `StartError` trên Windows Git Bash và đợt bắn tải đầu kết thúc quá nhanh:**
   - *Nguyên nhân:* Git Bash (MSYS2) tự chuyển `/bin/sh` thành `C:/Program Files/Git/usr/bin/sh`; lệnh `ab` cố định số request hoàn tất quá nhanh trong mạng nội bộ EKS.
   - *Khắc phục:* Thêm `MSYS_NO_PATHCONV=1`, dùng `sh -c` và bọc `ab` trong vòng lặp `while true` để duy trì tải ổn định đến khi chụp đủ bằng chứng HPA & CloudWatch.
