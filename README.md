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

## Kết quả triển khai & Kiểm thử Tuần 2 (Amazon EKS)

- **Hạ tầng EKS:** Cluster `eks-microservices-cluster` + Managed Node Group `2 × t3.medium` (AL2023) trải rộng 2 AZ (`us-east-1a`, `us-east-1b`), sử dụng `LabRole` và add-on `aws-ebs-csi-driver` (`HttpPutResponseHopLimit = 2`).
- **Triển khai Kubernetes:** Namespace `thinkboard` với 5 Pods (`1 db` gắn EBS `gp3` 10Gi, `2 api-service`, `2 frontend` mở công khai qua AWS ELB).

| Mã Test | Kịch bản kiểm thử thành phần | Kết quả |
| :---: | :--- | :---: |
| TC-01 | Truy cập công khai qua AWS ELB, `/api/health` & thao tác CRUD ThinkBoard | PASS |
| TC-02 | Độ bền dữ liệu MongoDB (EBS `gp3` Persistence) sau khi xóa Pod `db` | PASS |
| TC-03 | Mở rộng & thu gọn Pod thủ công (`api-service`: 2 → 3 → 2 replicas) | PASS |
| TC-04 | Tự phục hồi (Self-Healing) khi xóa Pod `frontend` không gián đoạn web | PASS |
