# Kiến Trúc Xác Thực & Phân Quyền Bảo Mật (Flicker Authentication & Authorization)

Tài liệu này chi tiết hóa kiến trúc bảo mật danh tính, quản lý phiên làm việc, xác thực tài khoản Apple và kiểm soát quyền truy cập nội dung đa cấp độ cho hệ sinh thái streaming **Flicker**, tuân thủ các quy tắc bảo mật nghiêm ngặt trong `AGENTS.md Section 19`.

---

## 1. Nguyên Tắc Thiết Kế Cốt Lõi (Core Principles)

1. **Không Lưu Mật Khẩu Dạng Bản Rõ (Zero Plaintext Passwords):** Mật khẩu người dùng được băm (hash) bằng thuật toán **Argon2id** (chuẩn thắng giải Password Hashing Competition), có bổ sung muối ngẫu nhiên (salt) chống tấn công Rainbow Table và GPU brute-force.
2. **Cơ Chế Token Kép (Dual-Token JWT Architecture):**
   - **Access Token:** Tuổi thọ ngắn (**15 phút**), ký bằng khóa bí mật bất đối xứng (Ed25519 hoặc RS256). Chứa claims định danh `user_id`, `role`, `subscription_tier`.
   - **Refresh Token:** Tuổi thọ dài (**30 ngày**), lưu trữ mã hash trong cơ sở dữ liệu và Redis, hỗ trợ cơ chế **Xoay Vòng Token (Refresh Token Rotation)** và phát hiện giả mạo (Reuse Detection).
3. **Bảo Mật Máy Khách iOS:** Access và Refresh Token được lưu an toàn trong **iOS Keychain Services** với cờ bảo mật `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`. Tuyệt đối không lưu token vào `UserDefaults` hoặc file cache.

---

## 2. Quy Trình Xác Thực Chi Tiết (Authentication Flows)

### 2.1. Đăng Nhập Email / Mật Khẩu & Xoay Vòng Token

```mermaid
sequenceDiagram
    autonumber
    actor User as Người Dùng iOS
    participant App as Flicker iOS App
    participant Gateway as API Gateway
    participant AuthService as Auth Service
    participant Redis as Redis Cache
    participant DB as PostgreSQL

    User->>App: Nhập Email & Mật Khẩu
    App->>Gateway: POST /api/v1/auth/login
    Gateway->>AuthService: Chuyển tiếp Request
    AuthService->>DB: Tìm user theo email
    DB-->>AuthService: Trả về record + password_hash
    AuthService->>AuthService: Xác minh Argon2id(password, hash)
    
    rect rgb(20, 35, 60)
        Note over AuthService,Redis: Tạo Bộ Đôi Token
        AuthService->>AuthService: Ký Access Token (15m, Ed25519)
        AuthService->>AuthService: Sinh Refresh Token ngẫu nhiên (UUIDv7 + 64 bytes entropy)
        AuthService->>DB: Lưu Refresh Token Hash + Device Info
        AuthService->>Redis: Cache User Session + Subscription Plan
    end

    AuthService-->>App: Trả về Access Token, Refresh Token, User & Profiles
    App->>App: Lưu an toàn vào Keychain Storage
```

### 2.2. Cơ Chế Xoay Vòng Refresh Token & Phát Hiện Tấn Công (Token Rotation & Theft Detection)

Để ngăn chặn việc đánh cắp Refresh Token:
1. Khi máy khách gửi `POST /api/v1/auth/refresh` với `RefreshToken_A`:
   - Máy chủ kiểm tra nếu `RefreshToken_A` đã từng được sử dụng trước đó (đã bị vô hiệu hóa): **Phát hiện dấu hiệu rò rỉ token!** Hệ thống ngay lập tức thu hồi toàn bộ các Refresh Token thuộc về phiên đăng nhập của thiết bị đó, ép buộc đăng nhập lại.
2. Nếu `RefreshToken_A` hợp lệ:
   - Hủy bỏ `RefreshToken_A`.
   - Sinh ra `RefreshToken_B` mới cùng `AccessToken_Mới`.
   - Cập nhật chuỗi liên kết phiên trong Redis và Database.

---

### 2.3. Quy Trình Đăng Nhập Với Apple (Sign in with Apple)

Ứng dụng Flicker tận dụng cơ chế đăng nhập gốc của Apple trên iOS:

```mermaid
sequenceDiagram
    autonumber
    actor User as Người Dùng
    participant App as Flicker iOS App
    participant Apple as Apple Identity Provider
    participant Backend as Flicker Auth Service
    participant DB as PostgreSQL

    User->>App: Nhấn nút "Sign in with Apple"
    App->>Apple: Yêu cầu xác thực qua AuthenticationServices
    Apple-->>App: Trả về ASAuthorizationAppleIDCredential (identityToken, user identifier)
    App->>Backend: POST /api/v1/auth/apple { identityToken, authorizationCode }
    
    rect rgb(30, 20, 40)
        Note over Backend,Apple: Xác Minh Máy Chủ - Máy Chủ
        Backend->>Apple: Lấy Apple Public Keys (JWKS từ appleid.apple.com)
        Backend->>Backend: Xác minh chữ ký identityToken (RS256)
        Backend->>Backend: Kiểm tra audience (com.flicker.app) & issuer (appleid.apple.com)
        Backend->>Backend: Trích xuất Apple User ID (sub claim) & Email
    end

    Backend->>DB: Tìm kiếm hoặc Tạo mới User theo apple_user_id
    Backend-->>App: Cấp phát Flicker JWT Access & Refresh Token
```

---

## 3. Quản Lý Hồ Sơ Đa Người Dùng (Multi-Profile Architecture)

Mỗi tài khoản Flicker (User) cho phép tối đa **5 hồ sơ (Profiles)** phục vụ các thành viên trong gia đình:

```
User (Tài Khoản Gốc)
├── Profile 1: Alex (Adult - Master Profile)
├── Profile 2: Sarah (Adult - PIN 4 số bảo vệ)
└── Profile 3: Leo (Kids Mode - Giới hạn PG/G)
```

1. **Hồ sơ Trẻ Em (Kids Mode):**
   - Khi `is_kids = TRUE`, máy chủ tự động lọc bỏ toàn bộ các bộ phim có độ tuổi `content_rating` thuộc danh mục `R`, `NC-17` hoặc `TV-MA`.
   - Vô hiệu hóa tính năng bình luận công khai hoặc xem chi tiết gói cước thanh toán.
2. **Khóa Mã PIN (4-Digit Profile PIN):**
   - Các hồ sơ người lớn có thể thiết lập mã PIN 4 số.
   - Mã PIN được băm bằng thuật toán SHA-256 + salt lưu tại bảng `profiles`.
   - Khi chuyển hồ sơ trên ứng dụng iOS, máy khách gửi `POST /api/v1/profiles/{id}/verify-pin` để nhận `ProfileSessionToken`.

---

## 4. Kiểm Soát Quyền Hạn Theo Gói Thuê Bao (Subscription Entitlements)

Hệ thống phân quyền truy cập nội dung và chất lượng hình ảnh thông qua Middleware xác thực quyền hạn:

| Gói Dịch Vụ | Quyền Hạn Danh Mục | Độ Phân Giải Tối Đa | Âm Thanh Tối Đa | Số Thiết Bị Phát Đồng Thời | Xem Offline |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Free** | Phim miễn phí giới hạn | 720p HD | Stereo 2.0 | 1 thiết bị | ❌ Không |
| **Standard** | Toàn bộ kho phim điện ảnh | 1080p Full HD | 5.1 Surround | 2 thiết bị | ❌ Không |
| **Premium VIP** | Toàn bộ kho phim + Phim sớm | **4K UHD + HDR10 / Dolby Vision** | **Dolby Atmos** | **4 thiết bị** | ✅ Có tải về |

### Cơ Chế Kiểm Soát Luồng Đồng Thời (Concurrent Stream Enforcement):
1. Mỗi khi bắt đầu phát phim (`POST /api/v1/playback/session`), Backend tạo một khóa phiên trong Redis: `stream:user:{userId}:{deviceId}` với TTL 30 giây.
2. Quá trình gửi `playback/heartbeat` mỗi 10 giây sẽ tự động gia hạn (refresh TTL) của khóa này.
3. Nếu số lượng thiết bị đang active vượt quá hạn mức gói thuê bao, máy chủ trả về mã lỗi `HTTP 403 CONCURRENT_STREAM_LIMIT_EXCEEDED` và yêu cầu người dùng dừng phát trên thiết bị cũ.

---

## 5. Danh Mục Mã Lỗi Xác Thực Chuẩn Hóa

| Mã Lỗi (Error Code) | HTTP Status | Ý Nghĩa & Hướng Dẫn Hiển Thị Cho Client |
| :--- | :--- | :--- |
| `INVALID_CREDENTIALS` | 401 | Email hoặc mật khẩu không chính xác. |
| `TOKEN_EXPIRED` | 401 | Phiên đăng nhập hết hạn, yêu cầu refresh token. |
| `TOKEN_INVALID` | 401 | Token không hợp lệ hoặc đã bị đưa vào blacklist. |
| `EMAIL_ALREADY_IN_USE` | 409 | Email này đã được đăng ký tài khoản trước đó. |
| `ACCOUNT_SUSPENDED` | 403 | Tài khoản tạm thời bị khóa do vi phạm điều khoản. |
| `PROFILE_PIN_REQUIRED` | 403 | Cần nhập mã PIN 4 số để truy cập hồ sơ này. |
| `SUBSCRIPTION_REQUIRED`| 403 | Nội dung này yêu cầu nâng cấp gói cước Premium. |
| `STREAM_LIMIT_EXCEEDED`| 403 | Đã đạt giới hạn số thiết bị cùng phát video. |
