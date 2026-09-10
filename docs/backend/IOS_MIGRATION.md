# Chiến Lược & Lộ Trình Di Chuyển Ứng Dụng iOS (Flicker iOS Migration Guide)

Tài liệu này vạch ra chiến lược từng bước để di chuyển ứng dụng **Flicker iOS** từ giai đoạn nguyên mẫu (Frontend Prototype sử dụng Mock/Local Storage) sang kết nối với **Production Backend**, bảo đảm tuân thủ nguyên tắc **RULE 1, RULE 2 & RULE 3 trong `AGENTS.md`**:
- **Tuyệt đối không thay đổi mã giao diện SwiftUI (Views).**
- **Bảo lưu 100% mã nguồn Mock để phục vụ kiểm thử ngoại tuyến (Offline Unit Testing).**
- **Hoán đổi phụ thuộc tại một vị trí duy nhất thông qua Dependency Injection (`AppContainer.swift`).**

---

## 1. Nguyên Lý Chuyển Đổi Không Phá Vỡ (Zero-Breakage Architecture)

Nhờ tuân thủ cấu trúc phân tầng nghiêm ngặt (Clean Feature-Oriented Architecture) ngay từ Phase 0:

```
SwiftUI View
    ↓ (Không thay đổi)
ViewModel
    ↓ (Không thay đổi)
UseCase Protocol
    ↓ (Không thay đổi)
Repository Protocol (MovieRepository, WatchlistRepository, UserRepository...)
    ↓ (Hoán đổi tại đây thông qua Dependency Injection)
[ Mock / Local Implementation ]  ──►  [ Remote Backend Implementation ]
```

Toàn bộ các ViewModel và UseCase hiện tại chỉ phụ thuộc vào **Protocol** trừu tượng, hoàn toàn không phụ thuộc vào việc dữ liệu được đọc từ `UserDefaults`, `MockData.swift` hay gọi API qua `URLSession`. Do đó, quá trình chuyển đổi chỉ đơn giản là tạo thêm các class `Remote...Repository` mới và cấu hình trong `AppContainer`.

---

## 2. Thiết Kế Cơ Chế Chuyển Mạch Môi Trường (Environment Switcher)

Cập nhật [`AppConfiguration.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/App/AppConfiguration.swift) để hỗ trợ 4 chế độ hoạt động:

```swift
public struct AppConfiguration: Sendable {
    public enum DataSourceMode: String, Sendable {
        case mockOnly         // Sử dụng 100% dữ liệu giả lập offline (dành cho Unit Test)
        case development      // Kết nối tới Backend cục bộ: http://localhost:8080/api/v1
        case staging          // Kết nối tới môi trường tiền phát hành: https://staging-api.flicker.tv/api/v1
        case production       // Kết nối tới máy chủ sản xuất chính thức: https://api.flicker.tv/api/v1
    }
    
    public let currentMode: DataSourceMode
    public let apiBaseURL: URL
    // ...
}
```

Tại [`AppContainer.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/App/DI/AppContainer.swift), chúng ta quyết định khởi tạo repository tương ứng dựa trên `currentMode`:

```swift
// Minh họa cấu hình hoán đổi linh hoạt trong AppContainer
let resolvedWatchlistRepository: WatchlistRepository
switch configuration.currentMode {
case .mockOnly:
    resolvedWatchlistRepository = UserDefaultsWatchlistRepository()
case .development, .staging, .production:
    resolvedWatchlistRepository = RemoteWatchlistRepository(
        apiClient: resolvedAPIClient,
        fallbackLocal: UserDefaultsWatchlistRepository() // Fallback an toàn khi mất mạng
    )
}
```

---

## 3. Lộ Trình Di Chuyển 4 Giai Đoạn (4-Phase Migration Roadmap)

### Giai Đoạn 1: Danh Mục Phim & Tìm Kiếm (Catalog & Search Service)
- **Mục tiêu:** Thay thế việc gọi trực tiếp TMDB API / MockData bằng Flicker Catalog Backend.
- **Các bước thực hiện:**
  1. Tạo `RemoteCatalogRepository.swift` tuân thủ protocol `MovieRepository`.
  2. Kết nối các endpoint:
     - `GET /api/v1/movies/trending`
     - `GET /api/v1/movies/featured`
     - `GET /api/v1/movies/{id}`
     - `GET /api/v1/search`
  3. Kiểm tra hiển thị Home Screen, Movie Detail và Search Screen trên iOS.
- **Rủi ro & Giảm thiểu:** Sử dụng `ImageCacheManager` hiện có để lưu trữ poster từ CDN mới.

---

### Giai Đoạn 2: Xác Thực, Hồ Sơ & Bảo Mật (Auth & Profiles)
- **Mục tiêu:** Thay thế `LocalUserRepository` bằng hệ thống xác thực máy chủ thực thụ.
- **Các bước thực hiện:**
  1. Tạo `RemoteUserRepository.swift` tuân thủ protocol `UserRepository`.
  2. Tạo `TokenStorageManager` lưu Access Token & Refresh Token trong iOS Keychain.
  3. Cập nhật `APIClient` tự động gắn Header `Authorization: Bearer <accessToken>`.
  4. Cài đặt Interceptor tự động bắt mã `HTTP 401 TOKEN_EXPIRED`, âm thầm gọi `POST /api/v1/auth/refresh` và thử lại request ban đầu mà không làm người dùng bị văng ra màn hình đăng nhập.
  5. Tích hợp Sign in with Apple gửi `identityToken` lên máy chủ.

---

### Giai Đoạn 3: Đồng Bộ Trạng Thái & Video Streaming (User State & Playback)
- **Mục tiêu:** Đồng bộ Watchlist, Lịch sử xem nhiều thiết bị và phát video HLS chất lượng cao.
- **Các bước thực hiện:**
  1. Tạo `RemoteWatchlistRepository.swift` gọi `/api/v1/watchlist`.
  2. Tạo `RemoteHistoryRepository.swift` gọi `/api/v1/history`.
  3. Cập nhật `PlayerViewModel.swift` và `PlayerManager.swift`:
     - Bắt đầu xem: Gọi `POST /api/v1/playback/session` để lấy stream manifest có chữ ký bảo mật và chứng chỉ FairPlay DRM.
     - Trong khi xem: `PlayerManager` kích hoạt timer định kỳ gửi `POST /api/v1/playback/heartbeat` mỗi 10 giây.
     - Tự động tiếp tục phát đúng giây đã dừng từ máy chủ khi mở ứng dụng trên bất kỳ thiết bị nào.

---

### Giai Đoạn 4: Cộng Đồng, Thông Báo & Thuê Bao (Social, APNs & StoreKit 2)
- **Mục tiêu:** Hoàn thiện toàn bộ các tính năng tương tác và thương mại hóa.
- **Các bước thực hiện:**
  1. Tạo `RemoteReviewRepository.swift` thay thế `UserDefaultsReviewRepository`.
  2. Đăng ký nhận Apple Push Token trong `AppDelegate` / `FlickerApp` và gửi lên `POST /api/v1/notifications/device-token`.
  3. Kết nối quy trình mua hàng StoreKit 2 trên iOS với `POST /api/v1/subscriptions/verify-apple-receipt` để máy chủ xác thực giao dịch trực tiếp với App Store Server API.

---

## 4. Chiến Lược Hoạt Động Ngoại Tuyến & Phòng Ngừa Sự Cố (Offline-First Resilience)

Để đảm bảo trải nghiệm người dùng luôn mượt mà kể cả khi mất sóng di động:
1. **Chiến Lược Đọc Cache Trước (Cache-First Read):**
   - Khi vào màn hình Home hoặc Watchlist, hiển thị ngay lập tức dữ liệu được lưu trong cache cục bộ để loại bỏ thời gian chờ màn hình trắng (Zero-delay launch).
   - Đồng thời kích hoạt request nền để lấy dữ liệu mới nhất từ máy chủ (Stale-While-Revalidate).
2. **Chiến Lược Ghi Ngoại Tuyến (Offline Optimistic Write):**
   - Khi người dùng nhấn nút "Thêm vào Watchlist" hoặc "Thích đánh giá": UI cập nhật trạng thái ngay lập tức (Optimistic UI update).
   - Tác vụ ghi được đẩy vào hàng đợi đồng bộ cục bộ. Nếu mất mạng, hệ thống sẽ tự động thử lại khi có kết nối trở lại.

---

## 5. Bảng Tiêu Chí Nghiệm Thu Từng Giai Đoạn (Acceptance Checklist)

| Tiêu Chí Nghiệm Thu | Giai Đoạn 1 | Giai Đoạn 2 | Giai Đoạn 3 | Giai Đoạn 4 |
| :--- | :---: | :---: | :---: | :---: |
| Dữ liệu hiển thị từ API máy chủ thật | [ ] | [ ] | [ ] | [ ] |
| Không làm thay đổi giao diện các View hiện tại | [x] | [x] | [x] | [x] |
| Chuyển đổi mượt mà giữa Online và Offline | [ ] | [ ] | [ ] | [ ] |
| Toàn bộ Unit Test trong `FlickerTestSuite` tiếp tục Pass 100% | [x] | [x] | [x] | [x] |
| Bảo mật thông tin xác thực trên Keychain | N/A | [ ] | [ ] | [ ] |
| Video HLS phát mượt mà không giật lag | N/A | N/A | [ ] | N/A |
| Đồng bộ tiếp tục xem qua 2 thiết bị khác nhau | N/A | N/A | [ ] | N/A |
