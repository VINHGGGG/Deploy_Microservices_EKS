# Project Worklog: Deploying a Microservices Application on Amazon EKS

## Thông tin chung
- **Đề tài:** Deploying a Microservices Application on Amazon EKS (Group: Containers)
- **Thành viên 1:** Lý Quang Vinh (MSSV: 22110267) – *Phụ trách: Ứng dụng MERN, Containerization (Docker/ECR), Quản lý Repo & EKS Cluster*
- **Thành viên 2:** Nguyễn Duy Thanh (MSSV: 22110227 ) – *Phụ trách: Hạ tầng mạng VPC/Subnets/Routing, Sơ đồ kiến trúc, Kubernetes Manifests & Monitoring*
- **AWS Region:** `us-east-1` (N. Virginia)
- **AWS Account ID:** `058264217690`

---

## Tổng hợp thời gian thực hiện – Week 1 (10/12/2026 – 11/12/2026)

| Thành viên | Mục tiêu tối thiểu | Tổng giờ thực tế | Trạng thái |
| :--- | :---: | :---: | :---: |
| **Lý Quang Vinh** | 8.0 giờ / tuần | **9.0 giờ** | Đạt yêu cầu |
| **Nguyễn Duy Thanh** | 8.0 giờ / tuần | **8.5 giờ** | Đạt yêu cầu |

---

## Nhật ký công việc chi tiết – Week 1

| Ngày | Thành viên | Hạng mục công việc | Kết quả đạt được (Deliverables) | Số giờ | Phần có hỗ trợ từ AI (AI-assisted) |
| :--- | :--- | :--- | :--- | :---: | :--- |
| 10/12/2026 | Lý Quang Vinh | Khởi tạo môi trường AWS Learner Lab, cài CLI & dựng khung Git Repo | Khởi động Lab, khóa vùng `us-east-1`, kiểm tra ARN của `LabEksClusterRole` và `LabRole`. Cài đặt `git`, `aws-cli`, `kubectl`, `eksctl`, `docker`; cấu hình `~/.aws/credentials` và khởi tạo GitHub repository chung. | 2.0 | **Có (Gemini):** Hướng dẫn xử lý lỗi biến môi trường `PATH` cho `eksctl` trên Git Bash và cấu hình nhánh mặc định `main`. |
| 10/12/2026 | Nguyễn Duy Thanh | Chuẩn bị mã nguồn ứng dụng MERN ThinkBoard & phân tách 3 tầng | Rà soát cấu trúc mã nguồn Frontend (Vite/React) và Backend (Express), thiết kế phương án tách thành 3 microservices độc lập (`frontend`, `api-service`, `db`). | 2.0 | **Không:** Tự chuẩn bị mã nguồn và phân tích cấu trúc ứng dụng. |
| 10/12/2026 | Nguyễn Duy Thanh | Nghiên cứu dịch vụ AWS EKS & Cài đặt công cụ cục bộ | Tìm hiểu kiến trúc Amazon EKS (Control Plane, Managed Node Group), giới hạn tài nguyên Learner Lab (`t3.medium`, EBS ≤ 100 GB). Cài đặt bộ công cụ CLI trên máy cá nhân và clone repository chung. | 2.0 | **Không:** Tự nghiên cứu tài liệu AWS Academy và cài đặt công cụ. |
| 10/12/2026 | Nguyễn Duy Thanh | Thiết kế kiến trúc mạng VPC & phác thảo luồng kết nối hệ thống | Thiết kế dải mạng CIDR `10.0.0.0/16` trên 2 AZ (`us-east-1a`, `us-east-1b`), lựa chọn mô hình 2 Public Subnets (bật Auto-assign Public IP) thay cho NAT Gateway để tối ưu chi phí Lab. | 2.0 | **Có (Gemini):** Tham khảo giải pháp tối ưu chi phí mạng VPC cho Amazon EKS trên môi trường Learner Lab. |
| 11/12/2026 | Lý Quang Vinh | Dockerize ứng dụng MERN & kiểm thử 3 Microservices ở local | Tái cấu trúc `server.js` (bổ sung `/api/health`, loại bỏ phụ thuộc Redis ngoài), viết `Dockerfile` (multi-stage cho Vite/Nginx và Node.js), `nginx.conf` và `docker-compose.yml`. Chạy test CRUD thành công và chụp bằng chứng local. | 3.0 | **Có (Gemini):** Tham khảo cấu hình `nginx.conf` reverse proxy `/api/` sang `api-service:5001` và tối ưu `Dockerfile` multi-stage. |
| 11/12/2026 | Lý Quang Vinh | Tạo Amazon ECR Repositories & Đẩy Docker Images lên AWS | Tạo 2 kho chứa ECR (`thinkboard-frontend` gắn tag `Owner=Lý Quang Vinh`, `thinkboard-api` gắn tag `Owner=Thanh`). Build và đẩy thành công 2 image phiên bản `v1.0` lên ECR (`058264217690.dkr.ecr.us-east-1.amazonaws.com`), chụp ảnh bằng chứng Console/CLI. | 2.0 | **Có (Gemini):** Tham khảo cú pháp lệnh `aws ecr get-login-password` và gắn tag khi tạo repository. |
| 11/12/2026 | Nguyễn Duy Thanh | Dựng hạ tầng mạng VPC, Subnets, IGW & gắn Tag chuẩn EKS bằng CLI | Sử dụng AWS CLI tạo VPC (`eks-microservices-vpc`, bật DNS hostnames), 2 Public Subnets (`10.0.1.0/24`, `10.0.2.0/24`), Internet Gateway, Public Route Table (`0.0.0.0/0 -> IGW`) và gắn đầy đủ tag `Project=EKS-Microservices`, `Owner=Thanh`, `kubernetes.io/role/elb=1`. | 2.0 | **Có (Gemini):** Tham khảo bộ lệnh `aws ec2` CLI và các tag kỹ thuật bắt buộc (`kubernetes.io/role/elb=1`) để EKS tự nhận diện Load Balancer. |
| 11/12/2026 | Nguyễn Duy Thanh | Vẽ sơ đồ kiến trúc (draw.io), tổng hợp Evidence & chốt sổ Week 1 | Vẽ hoàn chỉnh sơ đồ kiến trúc tổng thể (`.drawio` và `.png`) lưu vào `docs/`. Kiểm tra ảnh chụp bằng chứng trong `screenshots/week1/` (rõ Account ID, Region, ngày giờ), xác nhận chi phí Week 1 = $0.00 và hoàn thiện `worklog.md`. | 2.5 | **Có (Gemini):** Tham khảo danh sách thông số cần hiển thị trên sơ đồ kiến trúc và chuẩn hóa mẫu bảng `worklog.md`. |

---

## Cam kết minh bạch sử dụng AI & Kiểm soát chi phí (Week 1)
1. **Minh bạch AI (AI-Assisted Declaration):** Các công cụ AI (Gemini) chỉ được sử dụng để tham khảo cú pháp CLI, mẫu cấu hình `Dockerfile`/`nginx.conf` và rà soát lỗi. Toàn bộ hạ tầng AWS (VPC, Subnets, IGW, Route Table, ECR) và container đều được hai thành viên trực tiếp triển khai, kiểm thử thực tế trên AWS Learner Lab và nắm rõ nguyên lý hoạt động để sẵn sàng giải trình khi vấn đáp.
2. **Kiểm soát chi phí:** Trong Week 1, nhóm chỉ khởi tạo các tài nguyên nền không phát sinh phí theo giờ (VPC, Subnets, IGW, Route Table, ECR). Cụm EKS Cluster và Managed Node Group sẽ chỉ được khởi tạo ở Week 2 trong thời gian thực hành và xóa ngay sau mỗi phiên làm việc.
