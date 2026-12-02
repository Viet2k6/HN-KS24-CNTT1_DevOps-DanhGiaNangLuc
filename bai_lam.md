# Bài làm DevOps – ShopLite

Họ tên: Trần Đăng Việt
Mã sinh viên: PTIT-HN-048
Lớp: CNTT1
Repository: https://github.com/Viet2k6/HN-KS24-CNTT1_DevOps-DanhGiaNangLuc

## Pha 1 (không dùng AI) – tự đánh dấu phần đã push trước mốc 1

- [x] 4.1.1 Git  - [x] 4.1.2 Nginx  - [x] 4.1.3 PostgreSQL
- [x] 4.2.1 Dockerfile  - [x] 4.2.2 docker-compose  - [x] 4.2.3 CI

## Pha 2 (được dùng AI)

### Báo cáo sự cố hệ thống junior/

| # | Hiện tượng (lỗi gì, xem ở đâu) | Nguyên nhân | Cách sửa | Kiểm chứng bằng lệnh nào |
|---|---|---|---|---|
| 1 | Chạy `docker compose -f junior/docker-compose.yml up -d --build` báo lỗi `service "web" depends on undefined service "api"` ngay trên terminal | Trong `junior/docker-compose.yml`, dịch vụ `web` khai báo `depends_on: - api`, trong khi tên dịch vụ backend thực tế là `shop` | Đổi `depends_on` của `web` sang `shop` với `condition: service_healthy` | `docker compose -f junior/docker-compose.yml config` và `docker compose -f junior/docker-compose.yml up -d --build` |
| 2 | Container `web` (Nginx) lỗi khởi động (`Are you trying to mount a directory onto a file`) khi chạy `docker compose up` | Dòng volume của `web` gắn thư mục `./nginx` vào tệp `/etc/nginx/conf.d/default.conf` | Sửa thành `./nginx/default.conf:/etc/nginx/conf.d/default.conf:ro` | `docker compose -f junior/docker-compose.yml ps` (container `web` ở trạng thái `Up`) |
| 3 | Container `shop` không kết nối được PostgreSQL (`FATAL: database "shoplite" does not exist` trong `docker compose -f junior/docker-compose.yml logs shop`) | Dịch vụ `db` khai báo `POSTGRES_DB: shop` nhưng `shop` lại cấu hình `DB_NAME: shoplite` | Đổi `POSTGRES_DB` trong dịch vụ `db` thành `shoplite` cho khớp với `DB_NAME` | `curl http://localhost:8085/actuator/health` (có `"db":{"status":"UP"}`) |
| 4 | Gọi `curl http://localhost:8085/api/products` trả lỗi `502 Bad Gateway` (`Connection refused` trong `docker compose logs web`) | Dịch vụ `shop` chạy trên cổng `9090` (`SERVER_PORT: "9090"`), nhưng `junior/nginx/default.conf` lại cấu hình `proxy_pass http://shop:8080;` | Sửa `proxy_pass http://shop:9090;` trong `junior/nginx/default.conf` | `curl -i http://localhost:8085/api/products` trả mã `200 OK` |
| 5 | Khi chạy trên volume trống, `shop` khởi động trước khi PostgreSQL sẵn sàng nên bị lỗi/restart; `db` và `shop` không có trạng thái `healthy` | Thiếu `healthcheck` cho `db` và `shop`, và `depends_on` chưa dùng `condition: service_healthy` | Thêm `healthcheck` cho `db` (`pg_isready -U shoplite -d shoplite`) và `shop` (`wget -qO- http://localhost:9090/actuator/health`), cấu hình `depends_on` với `condition: service_healthy`; bổ sung `restart: unless-stopped` cho cả 3 dịch vụ và `mem_limit: 512m` cho `shop` | `docker compose -f junior/docker-compose.yml ps` (`db` và `shop` đều `healthy`) và `docker inspect --format "{{.RestartCount}}" shoplite-tk-shop-1` trả `0` |

### Pipeline phát hành (release.yml): lỗi đã sửa

Chưa thực hiện Mục 4.3.2 (chỉ hoàn thành Mục 4.3.1, 4.3.3 và 4.3.4a–b).

### Nhật ký dùng AI

| # | Bạn hỏi AI điều gì | AI gợi ý gì | Bạn giữ / sửa / bỏ, vì sao |
|---|---|---|---|
| 1 | Phân tích nguyên nhân các lỗi trong `junior/docker-compose.yml` và `junior/nginx/default.conf` khi chạy `docker compose up` không lên | Chỉ ra 4 lỗi cấu hình (`depends_on: api`, mount thư mục `./nginx` vào tệp `default.conf`, lệch tên DB `shop`/`shoplite`, sai cổng `proxy_pass` `8080` thay vì `9090`) và gợi ý thêm `healthcheck` + `condition: service_healthy` | **Giữ** toàn bộ 5 cách sửa vì khớp trực tiếp với lỗi quan sát được trong cấu hình và log container. **Kiểm chứng:** chạy `docker compose -f junior/docker-compose.yml up -d --build` trên volume trống, cả 3 dịch vụ lên xanh, `db` và `shop` chuyển `healthy`, `RestartCount = 0`, `curl http://localhost:8085/api/products` trả `200` và `/actuator/health` có `db: UP`. |
| 2 | Cách viết `healthcheck` cho dịch vụ `shop` trên image `eclipse-temurin:17-jre-alpine` chạy cổng `9090` | Gợi ý dùng `curl -f http://localhost:9090/actuator/health` hoặc `wget -qO- http://localhost:9090/actuator/health` | **Bỏ `curl`, giữ `wget`** vì image `eclipse-temurin:17-jre-alpine` chỉ có sẵn `wget`, không cài sẵn `curl` (giúp không phải cài thêm gói làm tăng dung lượng image). |
