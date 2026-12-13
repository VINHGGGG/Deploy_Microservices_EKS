# Deploying a Microservices Application on Amazon EKS

## Thông tin nhóm
- **Thành viên 1:** Lý Quang Vinh 22110267
- **Thành viên 2:** Nguyễn Duy Thanh 22110227
- **AWS Region:** `us-east-1`

## Cấu trúc thư mục
- `app/`: Mã nguồn và Dockerfile của 3 microservices (`frontend`, `api`, `db`)
- `k8s-manifests/`: Các file YAML Deployment, Service, Ingress/LoadBalancer
- `iac/`: Cấu hình `eksctl` / hạ tầng
- `docs/`: Sơ đồ kiến trúc và tài liệu báo cáo / teardown
- `screenshots/`: Ảnh chụp bằng chứng Console & CLI theo từng tuần

![Sơ đồ kiến trúc Amazon EKS](./docs/architecture-diagram.png)
