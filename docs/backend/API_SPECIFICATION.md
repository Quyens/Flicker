# Đặc Tả Kỹ Thuật Giao Diện Lập Trình RESTful API (Flicker API Specification)

Tài liệu này quy chuẩn toàn bộ 10 nhóm API máy chủ phục vụ ứng dụng iOS Flicker. Toàn bộ các yêu cầu và phản hồi đều sử dụng chuẩn mã hóa **JSON qua giao thức HTTPS / HTTP/2 hoặc HTTP/3**.

---

## 1. Quy Chuẩn Chung & Cấu Trúc Khung (Standard Envelope)

### 1.1. Base URL Theo Môi Trường
- **Development:** `http://localhost:8080/api/v1`
- **Staging:** `https://staging-api.flicker.tv/api/v1`
- **Production:** `https://api.flicker.tv/api/v1`

### 1.2. Tiêu Đề HTTP Bắt Buộc (Headers)
```http
Content-Type: application/json
Accept: application/json
Authorization: Bearer <JWT_ACCESS_TOKEN>
X-Profile-ID: <PROFILE_UUID>           # Bắt buộc với các endpoint gắn với từng thành viên
X-Device-ID: <IOS_IDENTIFIER_FOR_VENDOR>
X-App-Version: 1.0.0
```

### 1.3. Cấu Trúc Phản Hồi Thống Nhất (Unified Envelope)

**Khi thành công (`HTTP 200 / 201`):**
```json
{
  "success": true,
  "data": {},
  "error": null,
  "meta": {
    "page": 1,
    "limit": 20,
    "totalItems": 150,
    "totalPages": 8
  }
}
```

**Khi xảy ra lỗi (`HTTP 4xx / 5xx`):**
```json
{
  "success": false,
  "data": null,
  "error": {
    "code": "INVALID_CREDENTIALS",
    "message": "Email hoặc mật khẩu không chính xác.",
    "details": []
  },
  "meta": null
}
```

---

## 2. Nhóm 1: Xác Thực & Quản Lý Hồ Sơ (Authentication & Profiles)

### 2.1. Đăng Ký Tài Khoản Mới
- **Endpoint:** `POST /api/v1/auth/register`
- **Request Body:**
```json
{
  "email": "user@flicker.tv",
  "password": "SecurePassword123!",
  "name": "Alex Rivera"
}
```
- **Response (`201 Created`):**
```json
{
  "success": true,
  "data": {
    "user": {
      "id": "018e6a12-89ab-7000-8000-000000000001",
      "email": "user@flicker.tv",
      "role": "subscriber",
      "createdAt": "2026-09-10T00:00:00Z"
    },
    "defaultProfile": {
      "id": "018e6a12-89ab-7000-8000-000000000002",
      "name": "Alex Rivera",
      "avatarUrl": "https://cdn.flicker.tv/avatars/default_1.png",
      "isKids": false
    },
    "tokens": {
      "accessToken": "eyJhbGciOiJIUzI1NiIsInR5c...",
      "refreshToken": "d8f3a9b1c7e24a5...",
      "expiresIn": 900
    }
  }
}
```

### 2.2. Đăng Nhập Email / Mật Khẩu
- **Endpoint:** `POST /api/v1/auth/login`
- **Request Body:**
```json
{
  "email": "alex.flicker@cinematic.io",
  "password": "Password123!"
}
```
- **Response (`200 OK`):** Tương tự đăng ký, trả về thông tin `user`, danh sách `profiles` và bộ đôi token.

### 2.3. Đăng Nhập Bằng Apple (Sign in with Apple)
- **Endpoint:** `POST /api/v1/auth/apple`
- **Request Body:**
```json
{
  "identityToken": "eyJraWQiOiJXNldjT0tRIiw...",
  "authorizationCode": "c4b8e...",
  "fullName": {
    "givenName": "Alex",
    "familyName": "Rivera"
  }
}
```

### 2.4. Gia Hạn Access Token (Refresh Token)
- **Endpoint:** `POST /api/v1/auth/refresh`
- **Request Body:**
```json
{
  "refreshToken": "d8f3a9b1c7e24a5..."
}
```
- **Response (`200 OK`):** Cấp phát Access Token mới (15 phút) và xoay vòng Refresh Token mới.

### 2.5. Đăng Xuất (Logout)
- **Endpoint:** `POST /api/v1/auth/logout`
- **Header:** `Authorization: Bearer <token>`
- **Response (`200 OK`):** Đưa Access Token vào Redis Blacklist, xóa Refresh Token trong cơ sở dữ liệu.

---

## 3. Nhóm 2: Danh Mục Phim & Khám Phá (Movies & Catalog)

### 3.1. Lấy Danh Sách Phim Thịnh Hành (Trending Movies)
- **Endpoint:** `GET /api/v1/movies/trending`
- **Query Params:** `time_window=day` (hoặc `week`), `page=1`, `limit=10`
- **Response (`200 OK`):**
```json
{
  "success": true,
  "data": [
    {
      "id": "m_dune2",
      "title": "Dune: Part Two",
      "overview": "Paul Atreides unites with Chani and the Fremen...",
      "posterUrl": "https://cdn.flicker.tv/posters/dune2.jpg",
      "backdropUrl": "https://cdn.flicker.tv/backdrops/dune2.jpg",
      "rating": 8.5,
      "voteCount": 4200,
      "releaseYear": "2024",
      "runtimeMinutes": 166,
      "genres": [{ "id": 878, "name": "Sci-Fi" }],
      "isFeatured": true
    }
  ]
}
```

### 3.2. Lấy Phim Nổi Bật Trang Chủ (Featured Movie)
- **Endpoint:** `GET /api/v1/movies/featured`
- **Response (`200 OK`):** Trả về 1 đối tượng Movie hoàn chỉnh có backdrop tỉ lệ 16:9 độ phân giải 4K cho Hero Carousel.

### 3.3. Lấy Chi Tiết Phim Hoàn Chỉnh (Movie Detail)
- **Endpoint:** `GET /api/v1/movies/{id}`
- **Response (`200 OK`):** Bao gồm chi tiết nội dung, thể loại, danh sách diễn viên hàng đầu (`cast`), đạo diễn (`directors`), trailer URL, danh sách mùa/tập (nếu là series) và cờ trạng thái `inWatchlist` của người dùng hiện tại.

### 3.4. Lấy Danh Sách Phim Tương Tự (Similar Movies)
- **Endpoint:** `GET /api/v1/movies/{id}/similar`

### 3.5. Danh Mục Khám Phá Theo Nhóm (Discovery Categories)
- `GET /api/v1/movies/top-rated`
- `GET /api/v1/movies/new-releases`
- `GET /api/v1/movies/coming-soon`

---

## 4. Nhóm 3: Tìm Kiếm Đa Chiều (Search API)

### 4.1. Tìm Kiếm Phim & Lọc Nâng Cao
- **Endpoint:** `GET /api/v1/search`
- **Query Params:**
  - `q`: Từ khóa tìm kiếm (ví dụ: `dune`, `nolan`, `oppenheimer`)
  - `genre_id`: Lọc theo mã thể loại (ví dụ: `878`)
  - `year`: Lọc theo năm phát hành (ví dụ: `2024`)
  - `min_rating`: Điểm đánh giá tối thiểu (ví dụ: `8.0`)
  - `country`: Quốc gia sản xuất (ví dụ: `United States`)
  - `sort`: `popularity.desc` | `rating.desc` | `release_date.desc`
  - `page`: Số trang (mặc định 1)
- **Response (`200 OK`):** Danh sách kết quả phù hợp với độ trễ < 25ms qua MeiliSearch.

---

## 5. Nhóm 4: Danh Sách Xem Sau (Watchlist API)

- **Lấy danh sách Watchlist của Profile:**
  - `GET /api/v1/watchlist`
  - **Response (`200 OK`):** Danh sách mảng các phim được người dùng thêm vào, kèm timestamp `addedAt`.
- **Thêm phim vào Watchlist:**
  - `POST /api/v1/watchlist/{movieId}`
  - **Response (`201 Created`):** `{ "success": true, "message": "Đã thêm vào Watchlist" }`
- **Xóa phim khỏi Watchlist:**
  - `DELETE /api/v1/watchlist/{movieId}`
  - **Response (`200 OK`):** `{ "success": true, "message": "Đã xóa khỏi Watchlist" }`
- **Kiểm tra trạng thái:**
  - `GET /api/v1/watchlist/check/{movieId}`
  - **Response (`200 OK`):** `{ "isInWatchlist": true }`

---

## 6. Nhóm 5: Lịch Sử & Tiếp Tục Xem (History & Continue Watching)

- **Lấy danh sách Tiếp Tục Xem (Continue Watching):**
  - `GET /api/v1/history/continue-watching`
  - **Logic máy chủ:** Tự động lọc các phim có tiến độ `completionPercentage >= 0.01` và `<= 0.95`, sắp xếp theo lần xem gần nhất (`updated_at DESC`).
- **Lấy toàn bộ lịch sử xem:**
  - `GET /api/v1/history` (hỗ trợ phân trang)
- **Xóa 1 phim khỏi lịch sử:**
  - `DELETE /api/v1/history/{movieId}`
- **Xóa toàn bộ lịch sử:**
  - `DELETE /api/v1/history`

---

## 7. Nhóm 6: Truyền Phát Video & Đồng Bộ Nhịp Tim (Playback & Heartbeat)

### 7.1. Khởi Tạo Phiên Phát Video (Playback Session)
- **Endpoint:** `POST /api/v1/playback/session`
- **Mục đích:** Cấp phát URL luồng HLS có chữ ký bảo mật (Signed Cloudflare Stream / CloudFront URL) và chứng chỉ cấp phép FairPlay DRM.
- **Request Body:**
```json
{
  "movieId": "m_dune2",
  "episodeId": null
}
```
- **Response (`200 OK`):**
```json
{
  "success": true,
  "data": {
    "sessionId": "play_sess_018e6a...",
    "streamUrl": "https://stream.flicker.tv/media/dune2/master.m3u8?token=exp=1725...&hmac=4a...",
    "resumePositionSeconds": 1845.5,
    "totalDurationSeconds": 9960.0,
    "drm": {
      "scheme": "fairplay",
      "certificateUrl": "https://fps.flicker.tv/cert.der",
      "licenseServerUrl": "https://fps.flicker.tv/license"
    },
    "subtitles": [
      { "language": "vi", "label": "Tiếng Việt", "url": "https://cdn.flicker.tv/subs/dune2_vi.vtt", "isDefault": true }
    ],
    "audioTracks": [
      { "language": "en", "label": "English Atmos", "codec": "atmos", "isDefault": true }
    ]
  }
}
```

### 7.2. Gửi Báo Cáo Nhịp Tim Tiến Độ (Playback Heartbeat Ping)
- **Endpoint:** `POST /api/v1/playback/heartbeat`
- **Tần suất gửi:** Định kỳ 10 giây một lần từ iOS PlayerManager khi đang phát.
- **Request Body:**
```json
{
  "sessionId": "play_sess_018e6a...",
  "movieId": "m_dune2",
  "episodeId": null,
  "currentPositionSeconds": 1855.5,
  "totalDurationSeconds": 9960.0,
  "bufferedSeconds": 2400.0,
  "isCompleted": false
}
```
- **Response (`200 OK`):** `{ "success": true }` (Xử lý không đồng bộ qua Redis Stream, độ trễ < 3ms).

---

## 8. Nhóm 7: Đánh Giá & Bình Luận (Reviews & Ratings)

- **Lấy danh sách đánh giá của phim:**
  - `GET /api/v1/movies/{id}/reviews?page=1&sort=most_liked`
- **Gửi đánh giá và bình luận mới:**
  - `POST /api/v1/movies/{id}/reviews`
  - **Request Body:**
```json
{
  "score": 9.5,
  "reviewText": "Hình ảnh và âm thanh Hans Zimmer đỉnh cao nghệ thuật điện ảnh!",
  "isSpoiler": false
}
```
- **Thích bài đánh giá:**
  - `POST /api/v1/reviews/{reviewId}/like`
- **Xóa bài đánh giá của chính mình:**
  - `DELETE /api/v1/reviews/{reviewId}`

---

## 9. Nhóm 8: Trung Tâm Thông Báo (Notifications API)

- **Lấy danh sách thông báo:**
  - `GET /api/v1/notifications?page=1`
- **Đánh dấu đã đọc một thông báo:**
  - `PATCH /api/v1/notifications/{id}/read`
- **Đánh dấu đã đọc tất cả:**
  - `POST /api/v1/notifications/mark-all-read`
- **Đăng ký Apple Push Token (APNs):**
  - `POST /api/v1/notifications/device-token`
  - **Request Body:**
```json
{
  "deviceToken": "4f92d8a0b1c7e2...",
  "platform": "iOS",
  "appVersion": "1.0.0"
}
```
- **Cập nhật tùy chọn thông báo (Preferences):**
  - `PUT /api/v1/notifications/preferences`
  - **Request Body:**
```json
{
  "newMovies": true,
  "newEpisodes": true,
  "watchlistReleases": true,
  "continueWatchingReminders": false
}
```

---

## 10. Nhóm 9: Gợi Ý Cá Nhân Hóa (Recommendations API)

- **Lấy danh sách phim gợi ý riêng cho Profile:**
  - `GET /api/v1/recommendations/personal`
  - Thuật toán phối hợp giữa lịch sử xem gần đây và vector đặc trưng của các tựa phim người dùng yêu thích.

---

## 11. Nhóm 10: Gói Thuê Bao & Thanh Toán App Store (Subscriptions API)

### 11.1. Lấy Bảng Giá Gói Dịch Vụ
- **Endpoint:** `GET /api/v1/subscriptions/tiers`
- **Response (`200 OK`):** Chi tiết các gói Free, Standard (1080p, 2 thiết bị), Premium VIP (4K HDR, Dolby Atmos, 4 thiết bị, tải offline).

### 11.2. Xác Thực Biên Lai Apple In-App Purchase (StoreKit 2 Verification)
- **Endpoint:** `POST /api/v1/subscriptions/verify-apple-receipt`
- **Request Body:**
```json
{
  "signedTransactionInfo": "eyJhbGciOiJFUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```
- **Xử lý máy chủ:** Giải mã JWS và xác minh chứng chỉ Apple Root CA, cập nhật trạng thái gói Premium cho người dùng trong cơ sở dữ liệu.

### 11.3. Webhook Tiếp Nhận Thông Báo Từ App Store (App Store Server Notifications v2)
- **Endpoint:** `POST /api/v1/subscriptions/apple-webhook`
- **Mục đích:** Tự động lắng nghe các sự kiện gia hạn (`DID_RENEW`), hủy gói (`DID_FAIL_TO_RENEW`), hoặc hoàn tiền (`REFUND`) từ máy chủ Apple.
