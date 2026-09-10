# Kiến Trúc Hệ Thống Backend Flicker (Production Backend Architecture)

Tài liệu này xác lập tiêu chuẩn thiết kế kiến trúc hệ sinh thái Backend phục vụ ứng dụng truyền phát video điện ảnh **Flicker** trên nền tảng iOS, iPadOS và các thiết bị tương lai, tuân thủ các nguyên tắc thiết kế cốt lõi trong `AGENTS.md`.

---

## 1. Tổng Quan Kiến Trúc Hệ Thống (System Overview & Topology)

Hệ thống Backend của Flicker được xây dựng theo mô hình **Modular Monolith** (hoặc tập hợp các Micro-services hướng domain khi quy mô mở rộng) xoay quanh một lõi API hiệu năng cao, cơ sở dữ liệu quan hệ mạnh mẽ, mạng lưới phân phối nội dung toàn cầu (CDN) và đường ống xử lý video thích ứng chuyên dụng.

```mermaid
graph TB
    subgraph Client Layer
        iOSClient["Flicker iOS / iPadOS App"]
        AppleTV["Flicker tvOS (Future)"]
    end

    subgraph Edge & Security Layer
        DNS["Cloudflare DNS (Anycast)"]
        WAF["Cloudflare WAF / DDoS Shield"]
        EdgeCDN["Cloudflare Global CDN (300+ PoPs)"]
    end

    subgraph API Gateway & Core Application
        LB["Reverse Proxy / Nginx / Envoy"]
        APIServer["Flicker Core API Server (Go Fiber / NestJS)"]
        AuthMiddleware["JWT & Rate Limit Middleware"]
    end

    subgraph Core Domain Services
        AuthSvc["Auth & Profiles"]
        CatalogSvc["Catalog & Metadata"]
        PlaybackSvc["Playback & Heartbeat Sync"]
        SocialSvc["Watchlist, Reviews & History"]
        PaymentSvc["StoreKit 2 Subscriptions"]
        NotifySvc["APNs Push Dispatcher"]
    end

    subgraph Data & Storage Layer
        Postgres[(PostgreSQL 16 Primary)]
        PostgresReplica[(PostgreSQL Read Replica)]
        Redis[(Redis 7 Cluster)]
        Meili[(MeiliSearch Engine)]
    end

    subgraph Media & Video Streaming Pipeline
        R2Storage[(Cloudflare R2 Object Storage)]
        Transcoder["FFmpeg Worker / MediaConvert"]
        FPS["Apple FairPlay DRM Key Server (KSM)"]
    end

    iOSClient --> DNS
    AppleTV --> DNS
    DNS --> WAF
    WAF --> EdgeCDN
    EdgeCDN -->|API Dynamic Requests| LB
    EdgeCDN -->|Cached HLS Segments & Images| R2Storage
    
    LB --> APIServer
    APIServer --> AuthMiddleware
    AuthMiddleware --> AuthSvc
    AuthMiddleware --> CatalogSvc
    AuthMiddleware --> PlaybackSvc
    AuthMiddleware --> SocialSvc
    AuthMiddleware --> PaymentSvc
    AuthMiddleware --> NotifySvc

    CatalogSvc --> PostgresReplica
    AuthSvc & PlaybackSvc & SocialSvc & PaymentSvc --> Postgres
    CatalogSvc & PlaybackSvc --> Redis
    CatalogSvc --> Meili
    
    PlaybackSvc --> FPS
    Transcoder --> R2Storage
```

---

## 2. Lựa Chọn Nền Tảng Công Nghệ & Luận Chứng (Technology Selection)

### 2.1. Backend Framework
- **Khuyến nghị chính:** **Go (Golang)** với **Fiber** hoặc **Chi**.
  - *Lý do:* 
    - **Hiệu năng & Concurrency:** Go được thiết kế từ đầu với mô hình Goroutines và Channels, xử lý hàng trăm nghìn kết nối đồng thời với mức sử dụng RAM cực thấp (< 30MB khi khởi động).
    - **Tải Heartbeat Video:** Khi hàng trăm ngàn người dùng xem phim, ứng dụng iOS liên tục gửi ping tiến độ (`playback/heartbeat`) mỗi 10 giây. Go giải quyết bài toán này với độ trễ phản hồi < 2ms, giảm thiểu chi phí máy chủ tối đa.
    - **Strongly Typed & Binary Deployment:** Biên dịch thành 1 file nhị phân duy nhất, không phụ thuộc runtime bên ngoài, khởi động trong vài mili-giây, cực kỳ lý tưởng cho container/Kubernetes.
- **Phương án thay thế tương đương:** **Node.js (TypeScript) với NestJS**.
  - *Lý do:* Cấu trúc module, Dependency Injection, Controller, UseCase, Repository DTO trong NestJS có sự tương đồng 1:1 với kiến trúc Clean Architecture của Flicker iOS, giúp đội ngũ phát triển chuyển đổi mượt mà.

### 2.2. Cơ Sở Dữ Liệu (Primary Database)
- **Công nghệ:** **PostgreSQL 16+**.
- **Lý do:**
  - ACID Compliant: Đảm bảo tính toàn vẹn tuyệt đối cho các giao dịch nhạy cảm như thanh toán gói thuê bao và tài khoản người dùng.
  - Hỗ trợ kiểu dữ liệu đa dạng: `UUIDv7` (tối ưu hóa phân trang theo thời gian), `JSONB` cho metadata động (thông số kỹ thuật HDR, Dolby Vision, Audio codecs).
  - Tích hợp extension `pgvector` phục vụ tính toán độ tương đồng gợi ý phim (AI/ML vector search) ngay trong cơ sở dữ liệu mà không cần triển khai vector DB riêng.

### 2.3. Bộ Nhớ Đệm & Quản Lý Phiên (In-Memory Cache)
- **Công nghệ:** **Redis 7+ (Cluster)**.
- **Nhiệm vụ:**
  - Cache tầng ứng dụng cho các API có tần suất đọc cực cao: Bảng xếp hạng phim thịnh hành (`trending`), chi tiết danh mục phim, cấu hình hệ thống.
  - Lưu trữ Refresh Tokens và Blacklist Token tức thì khi người dùng đăng xuất.
  - Rate Limiting (chống spam API, brute force đăng nhập).
  - Pub/Sub điều phối sự kiện thời gian thực và đếm số lượng người đang xem trực tiếp (Live concurrent viewers).

### 2.4. Lưu Trữ Đối Tượng (Object Storage)
- **Công nghệ:** **Cloudflare R2** (Tương thích S3 API).
- **Lý do sống còn:**
  - **Zero Egress Fees (Miễn phí 100% băng thông xuất dữ liệu):** Trong một ứng dụng video streaming, chi phí băng thông truyền tải dữ liệu (egress) của AWS S3 chiếm đến 70-80% tổng hóa đơn hạ tầng. Cloudflare R2 loại bỏ hoàn toàn chi phí này.
  - Lưu trữ toàn bộ các Master Video file, HLS video manifests (`.m3u8`), các phân đoạn video mã hóa (`.m4s`/`.ts`), poster phim chất lượng cao và ảnh chân dung diễn viên.

### 2.5. Mạng Lưới Phân Phối Nội Dung (CDN)
- **Công nghệ:** **Cloudflare CDN**.
- **Nhiệm vụ:**
  - Caching tại hơn 300 trạm Edge PoP trên toàn cầu.
  - Cache các tệp video tĩnh và ảnh poster với thời gian phản hồi dưới 15ms.
  - Kích hoạt tính năng Cloudflare Polish / WebP / AVIF tối ưu hóa tự động kích thước ảnh poster gửi về cho thiết bị iOS tương ứng với mật độ màn hình Retina.

### 2.6. Công Cụ Tìm Kiếm (Search Engine)
- **Công nghệ:** **MeiliSearch**.
- **Lý do:**
  - Tối ưu hóa đặc thù cho tìm kiếm trên ứng dụng di động: Tốc độ trả lời dưới 20ms ngay khi người dùng gõ từng ký tự (Typo-tolerant instant search as you type).
  - Xử lý mượt mà tiếng Việt có dấu, không dấu và tên quốc tế của đạo diễn, diễn viên, tựa gốc của phim.

### 2.7. Hàng Đợi Nền & Lập Lịch Tác Vụ (Background Jobs & Workers)
- **Công nghệ:** **Asynq** (dựa trên Redis cho Go) hoặc **BullMQ** (cho TypeScript).
- **Nhiệm vụ:**
  - Lập lịch quét đồng bộ và kiểm tra trạng thái thuê bao Apple StoreKit 2 định kỳ.
  - Xử lý hàng đợi gửi thông báo đẩy Apple Push Notification (APNs).
  - Xử lý tổng hợp dữ liệu thống kê xem phim và tính toán gợi ý phim mới hàng đêm.

---

## 3. Phân Rã Các Domain Nghiệp Vụ (Domain Boundaries)

Hệ thống được tổ chức thành 7 module nghiệp vụ độc lập:

```
src/
├── modules/
│   ├── auth/           # Đăng ký, đăng nhập, JWT, Apple Sign-In, Session, Profile
│   ├── catalog/        # Phim, Thể loại, Mùa, Tập, Diễn viên, Đạo diễn
│   ├── playback/       # Quản lý phiên phát, Stream URL, DRM License, Heartbeat
│   ├── user_state/     # Watchlist, Lịch sử xem (History), Tiếp tục xem (Continue Watching)
│   ├── community/      # Xếp hạng sao, Đánh giá (Reviews), Like, Báo cáo vi phạm
│   ├── subscription/   # Gói cước VIP, Xác thực StoreKit 2 Apple, Webhook
│   └── notification/   # Cấu hình thông báo, APNs remote push, Hộp thư thông báo
```

---

## 4. Vòng Đời Xử Lý Yêu Cầu (Request Lifecycle)

1. **Client Request:** Ứng dụng Flicker iOS gửi HTTP/2 hoặc HTTP/3 (QUIC) request qua giao thức bảo mật TLS 1.3.
2. **Cloudflare Edge:** Kiểm tra WAF, chặn các cuộc tấn công DDoS, xác thực SSL. Nếu là tài nguyên tĩnh (video segment `.m4s` hoặc ảnh poster), CDN trả về trực tiếp từ Edge Cache với Hit Ratio > 95%.
3. **API Gateway / Ingress:** Tiếp nhận request động, kiểm tra Rate Limit theo địa chỉ IP / Device ID.
4. **Auth Middleware:** Trích xuất Bearer Access Token, xác minh chữ ký mã hóa JWT (HMAC-SHA256 hoặc Ed25519) và kiểm tra trạng thái hợp lệ trong Redis Cache.
5. **Business Controller & UseCase:** Thực thi logic nghiệp vụ tương ứng, lấy dữ liệu từ Redis Cache. Nếu Cache Miss, truy vấn cơ sở dữ liệu PostgreSQL.
6. **Data Response:** Kết quả được định dạng theo chuẩn JSON Envelope, nén bằng Brotli hoặc Gzip trước khi gửi về client.

---

## 5. Chiến Lược Caching Đa Tầng (Multi-tier Caching Strategy)

```mermaid
graph LR
    ClientCache["Client Cache (ImageCacheManager / URLCache)"] --> EdgeCDN["Edge CDN (Cloudflare)"]
    EdgeCDN --> AppMemory["In-Memory Cache (Local Go/Node cache)"]
    AppMemory --> RedisCache["Central Redis 7 Cluster"]
    RedisCache --> PostgreSQL["PostgreSQL 16 Read-Replica"]
```

| Tầng Cache | Vị Trí | Dữ Liệu Được Lưu | TTL (Thời Gian Sống) | Cơ Chế Hủy Cache (Invalidation) |
| :--- | :--- | :--- | :--- | :--- |
| **Tầng 1 (Client)** | Thiết bị iPhone / iPad | Poster images, App Configuration | 7 ngày (ảnh), 1 giờ (config) | ETag / Last-Modified headers |
| **Tầng 2 (Edge CDN)**| Cloudflare Edge | HLS `.m3u8` playlists, `.m4s` segments, ảnh | 1 ngày (segments), 60s (live manifests) | Cloudflare Purge API khi update phim |
| **Tầng 3 (Redis)** | Cụm máy chủ nội bộ | Danh sách Trending, Featured, User Profile, Session | 15 phút (Trending), 24 giờ (Session) | Chủ động xóa key khi có sự kiện thay đổi dữ liệu |
| **Tầng 4 (DB Buffer)**| PostgreSQL Shared Buffers | Các bảng danh mục, index queries | Động theo thuật toán LRU của Postgres | Tự động quản lý bởi Postgres engine |

---

## 6. Kiến Trúc Môi Trường Vận Hành (Environment Strategy)

Hệ thống được chia thành 3 môi trường biệt lập hoàn toàn:

| Tiêu Chí | Development (Phát Triển) | Staging (Tiền Sản Xuất) | Production (Sản Xuất) |
| :--- | :--- | :--- | :--- |
| **Mục đích** | Lập trình tính năng, unit/integration testing | Kiểm thử end-to-end với TestFlight, thử tải (Load test) | Phục vụ người dùng cuối trên App Store |
| **Domain API** | `http://localhost:8080/api/v1` hoặc Ngrok | `https://staging-api.flicker.tv/v1` | `https://api.flicker.tv/v1` |
| **Cơ sở dữ liệu** | Docker container cục bộ | PostgreSQL RDS t4g.medium (Multi-AZ) | PostgreSQL RDS m6g.large (Primary + Read Replica) |
| **Redis** | Redis 7 container đơn | Redis Cluster 2 nodes | AWS ElastiCache / Redis Enterprise Cluster Multi-AZ |
| **Storage (R2)** | Bucket: `flicker-dev-assets` | Bucket: `flicker-staging-assets` | Bucket: `flicker-prod-media` |
| **APNs Push** | Sandbox APNs Gateway | Sandbox APNs Gateway | Production APNs Gateway |
| **StoreKit 2** | Xcode StoreKit Configuration file | App Store Sandbox Environment | App Store Production Environment |

---

## 7. Giám Sát, Nhật Ký & Đo Đạc (Observability & Monitoring)

- **Structured Logging (Nhật ký có cấu trúc):** Toàn bộ log backend được xuất dưới định dạng JSON với các trường chuẩn: `timestamp`, `level`, `trace_id`, `user_id`, `endpoint`, `status_code`, `latency_ms`.
- **Metrics (Chỉ số thời gian thực):** Tích hợp Prometheus thu thập:
  - Tần suất yêu cầu (Requests Per Second - RPS) theo từng endpoint.
  - Thời gian phản hồi (p50, p95, p99 latency).
  - Tỷ lệ lỗi (Error Rate 4xx, 5xx).
  - Tỷ lệ cache hit/miss của Redis.
- **Trực quan hóa:** Bảng điều khiển Grafana tập trung giám sát sức khỏe hạ tầng, cảnh báo tự động qua Slack / Telegram khi tỷ lệ lỗi 5xx vượt quá 0.5%.
- **Theo dõi lỗi máy khách & máy chủ (Crash & Error Tracking):** Tích hợp Sentry theo dõi các unhandled exception và kết nối ngữ cảnh giữa log máy khách iOS và trace Backend.

---

## 8. Bảo Mật & Tuân Thủ (Security & Compliance)

1. **Zero-Trust Network:** Toàn bộ liên lạc giữa các micro-service nội bộ được mã hóa mTLS.
2. **Quản lý khóa bí mật (Secrets Management):** Sử dụng AWS Secrets Manager hoặc HashiCorp Vault. Tuyệt đối không commit API keys, khóa ký JWT hay chứng chỉ Apple APNs vào kho mã nguồn Git.
3. **Bảo vệ API chống lạm dụng (API Protection):**
   - Giới hạn tần suất gọi: 60 requests/phút đối với tài khoản ẩn danh, 300 requests/phút đối với tài khoản đã đăng nhập.
   - Chặn phân tích dữ liệu hàng loạt (Anti-Scraping) trên các endpoint danh mục phim.
4. **Bảo vệ dữ liệu người dùng:** Mã hóa toàn bộ dữ liệu lưu trữ (Data at rest) bằng AES-256 trên cơ sở dữ liệu và lưu trữ đối tượng R2. Tuân thủ chính sách App Tracking Transparency (ATT) và GDPR/CCPA.
