# Hello World – Customer Account Dashboard — CLAUDE.md
# Shared context cho tất cả agents và team members

## Project Profile
product_type: Customer Dashboard
tech_stack: AWS (API Gateway, Lambda, Cognito, ElastiCache, CloudWatch)
compliance: standard

## Kiến trúc đã quyết định (ADRs)
- Sử dụng serverless AWS Lambda + API Gateway cho backend
- Cognito quản lý authentication và user attributes
- ElastiCache Redis làm cache layer
- Amplify hosting cho frontend
- Stateless microservices architecture

## Conventions bắt buộc
- API Gateway là entry point cho mọi request
- Xử lý lỗi thân thiện, không expose system errors
- Immutable logging với CloudWatch Logs
- Rate limiting 10 giây cho refresh
- Session timeout 15 phút

## Domain ownership
- docs/specs/ → BA Team
- database/ → Database Architect
- src/ → Dev Team
- tests/ → QA Team

## Features

| Feature | Spec | Schema | Description |
|---------|------|--------|-------------|
| Account Balance | docs/specs/account.md | database/schema.sql | Hiển thị số dư tài khoản chính |
| Recent Transactions | docs/specs/account.md | database/schema.sql | Hiển thị 5 giao dịch gần nhất |
| Personalized Greeting | docs/specs/customer.md | - | Header chào khách hàng |
| Manual Refresh | docs/specs/action.md | - | Refresh dữ liệu theo yêu cầu |
| Auto Refresh | docs/specs/action.md | - | Tự động cập nhật mỗi 5 phút |
| Transaction Navigation | docs/specs/account.md | - | Chuyển đến lịch sử giao dịch |
| Quick Actions | docs/specs/action.md | - | Nút chức năng disabled |
| Logout Management | docs/specs/session.md | - | Quản lý phiên làm việc |
| Settings Navigation | docs/specs/customer.md | - | Điều hướng đến Cài đặt |
| Error Handling | docs/specs/action.md | - | Quản lý và hiển thị lỗi |
| Audit Logging | docs/specs/audit.md | database/schema.sql | Ghi log thao tác người dùng |
| Performance Monitoring | docs/specs/audit.md | - | Giám sát hiệu suất hệ thống |

## Decisions đang chờ (pending)
- Phạm vi chính xác màn hình Cài đặt
- Chi tiết implementation của View All Transactions deep link
- Xác nhận nhu cầu thực tế của Quick Actions
