# Báo Cáo Kiểm Toán Toàn Bộ Mock Data Hiện Tại (Flicker Mock Data Audit)

Tài liệu này ghi nhận và đối soát toàn diện mọi thành phần giả lập (Mock), lưu trữ cục bộ (Local Storage/UserDefaults/Keychain) và dịch vụ bên thứ ba tạm thời đang được sử dụng trong dự án iOS Flicker trước khi bước vào giai đoạn xây dựng Backend sản xuất.

---

## 1. Mục Đích & Phạm Vi Đối Soát

- **Bảo toàn tính ổn định:** Đảm bảo toàn bộ mã nguồn iOS hiện có tiếp tục hoạt động độc lập và có thể chạy thử nghiệm ngoại tuyến (offline testing) mà không bị phụ thuộc ngay vào Backend.
- **Lộ trình chuyển đổi (Migration Roadmap):** Xác định chính xác từng Mock Repository tương ứng với Entity cơ sở dữ liệu và Endpoint API nào trên Backend thực tế.
- **Phân loại mức độ ưu tiên:** Lập thứ tự chuyển đổi từ các tính năng cốt lõi (Catalog, Auth, Playback) đến các tính năng phụ trợ (Analytics, Downloads, Recommendations).

---

## 2. Danh Sách Chi Tiết Các Tệp Mock & Local Implementation

### 2.1. Nhóm Dữ Liệu Tĩnh & Kho Mock Core (`Flicker/Data/Repositories/Mock/`)

| Tệp Nguồn | Vai Trò Hiện Tại | Dữ Liệu Đang Giả Lập | Tương Ứng Trên Backend Thật |
| :--- | :--- | :--- | :--- |
| [`MockData.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/Data/Repositories/Mock/MockData.swift) | Kho dữ liệu chuẩn điện ảnh cho toàn bộ ứng dụng | - 8 Thể loại phim (`sciFi`, `action`, `drama`...)<br>- 4 Đạo diễn (`nolan`, `villeneuve`, `bong`, `miyazaki`)<br>- 15 Diễn viên hàng đầu (`chalamet`, `murphy`, `dicaprio`...)<br>- 9 Phim điện ảnh hoàn chỉnh (`dunePartTwo`, `oppenheimer`, `interstellar`, `theDarkKnight`, `inception`, `bladeRunner2049`, `parasite`, `spiritedAway`, `mickey17`)<br>- Lịch sử xem mẫu (`sampleHistory`)<br>- Đánh giá mẫu (`sampleReviews`) | - Bảng: `movies`, `genres`, `people`, `movie_cast`, `directors`, `seasons`, `episodes`<br>- API: `GET /api/v1/movies/*` |
| [`MockMovieRepository.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/Data/Repositories/Mock/MockMovieRepository.swift) | Giả lập toàn bộ giao thức `MovieRepository` | Cung cấp danh sách Trending, Popular, Featured, Detail, Search, Similar, Top Rated, New Releases, Coming Soon và lọc Discovery từ `MockData.allMovies`. | Service: `MovieCatalogService`<br>Database: PostgreSQL + MeiliSearch |
| [`MockWatchlistRepository.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/Data/Repositories/Mock/MockWatchlistRepository.swift) | Giả lập bộ nhớ tạm Watchlist | Lưu danh sách phim trong mảng in-memory `var items: [WatchlistItem]`. | Bảng: `watchlist`<br>API: `/api/v1/watchlist` |
| [`MockHistoryRepository.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/Data/Repositories/Mock/MockHistoryRepository.swift) | Giả lập bộ nhớ tạm Lịch sử xem | Lưu lịch sử trong mảng in-memory `var history: [WatchHistoryItem]`. | Bảng: `watch_history`, `playback_progress`<br>API: `/api/v1/history` |

---

### 2.2. Nhóm Lưu Trữ Cục Bộ Giả Lập Dịch Vụ Mạng (`Flicker/Data/Repositories/Local/`)

| Tệp Nguồn | Cơ Chế Hiện Tại | Chi Tiết Dữ Liệu Giả Lập | Hạn Chế Hiện Tại | Giải Pháp Backend Sản Xuất |
| :--- | :--- | :--- | :--- | :--- |
| [`LocalUserRepository.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/Data/Repositories/Local/LocalUserRepository.swift) | In-Memory Dictionary + iOS Keychain | - Tài khoản mẫu cứng: `alex.flicker@cinematic.io` / `Password123!` (Alex Rivera, Gói Premium).<br>- Token phiên: Mock JWT `demo_jwt_token_{UUID}` lưu vào Keychain. | Không có xác thực máy chủ, không mã hóa salt password chuẩn, mất dữ liệu người dùng đăng ký mới khi xóa app. | - Bảng: `users`, `profiles`, `refresh_tokens`.<br>- Hash: Argon2id.<br>- OAuth 2.0 / JWT Auth Service kèm Sign in with Apple. |
| [`UserDefaultsWatchlistRepository.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/Data/Repositories/Local/UserDefaultsWatchlistRepository.swift) | `UserDefaults` (Key: `com.flicker.watchlist.items`) | Chuyển đổi mảng `[WatchlistItem]` thành JSON Data lưu vào thiết bị. | Không đồng bộ giữa iPhone và iPad/Apple TV, giới hạn dung lượng UserDefaults. | Bảng: `watchlist` gắn theo `profile_id`, đồng bộ thời gian thực qua REST API. |
| [`UserDefaultsHistoryRepository.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/Data/Repositories/Local/UserDefaultsHistoryRepository.swift) | `UserDefaults` (Key: `com.flicker.history.items`) | Lưu từ điển `[String: WatchHistoryItem]` vị trí dừng phát (giây) và tổng thời lượng. Seed mẫu từ `MockData.sampleHistory`. | Không có cơ chế giải quyết xung đột tiến độ giữa nhiều thiết bị cùng xem một tài khoản. | Bảng: `playback_progress` có `device_id` và timestamp, cơ chế heartbeat ping mỗi 10 giây. |
| [`UserDefaultsReviewRepository.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/Data/Repositories/Local/UserDefaultsReviewRepository.swift) | `UserDefaults` (Key: `com.flicker.reviews.items`) | Lưu các bài đánh giá theo từng phim, tự động seed 2 bình luận cho mỗi phim. | Người dùng khác không thể xem bình luận của nhau, không có kiểm duyệt nội dung (toxic/spoiler). | Bảng: `reviews`, `review_likes` có quy trình kiểm duyệt (Content Moderation Pipeline). |
| [`UserDefaultsSearchHistoryRepository.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/Data/Repositories/Local/UserDefaultsSearchHistoryRepository.swift) | `UserDefaults` (Key: `com.flicker.search.history`) | Mảng 10 từ khóa tìm kiếm gần nhất. | Chỉ lưu cục bộ trên máy. | Có thể lưu đồng bộ đám mây qua bảng `search_history` hoặc giữ local riêng tư tùy sở thích người dùng. |
| [`LocalSubscriptionRepository.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/Data/Repositories/Local/LocalSubscriptionRepository.swift) | In-memory State + `UserDefaults` | Mock gói Free / Standard / VIP, cho phép nhấn nâng cấp và tự kích hoạt trạng thái VIP tức thì. | Không xác thực biên lai App Store thật, không quản lý được chu kỳ gia hạn/hủy gói. | Bảng: `subscriptions`, tích hợp Apple App Store Server Notifications v2 (StoreKit 2 server verification). |
| [`LocalNotificationRepository.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/Data/Repositories/Local/LocalNotificationRepository.swift) | `UserDefaults` + `UNUserNotificationCenter` | Seed sẵn 4 thông báo đẩy mẫu (`notif_1` đến `notif_4`). Lên lịch nhắc cục bộ qua `UNTimeIntervalNotificationTrigger`. | Không có khả năng đẩy thông báo từ xa (Remote Push) khi có phim mới phát hành trên hệ thống. | Tích hợp Apple Push Notification service (APNs) qua HTTP/2, lưu trữ bảng `notifications`. |
| [`LocalDownloadRepository.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/Data/Repositories/Local/LocalDownloadRepository.swift) | In-Memory + `URLSessionDownloadTask` | Tạo 1 download mẫu của Dune 2 (3.4 GB) với URL video test công khai. | Chưa mã hóa video tải về (Cleartext mp4), vi phạm yêu cầu bảo mật DRM của các nhà phát hành. | Bảng: `downloads`, cấp phát FairPlay Offline DRM Keys với thời hạn tự hết hạn (License Lease). |
| [`LocalRecommendationRepository.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/Data/Repositories/Local/LocalRecommendationRepository.swift) | Thuật toán Client-side In-memory | Lấy danh sách thể loại từ Watchlist và History, sau đó lọc các phim cùng thể loại trong `MockMovieRepository`. | Tốn tài nguyên CPU/pin của điện thoại, chỉ phân tích được tập phim nhỏ đang có trên máy khách. | Recommendation Service chạy trên server sử dụng Collaborative Filtering và Vector Similarity (pgvector). |
| [`LocalAnalyticsRepository.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/Data/Repositories/Local/LocalAnalyticsRepository.swift) | `UserDefaults` (giới hạn 100 sự kiện) | Lưu trữ các sự kiện mở phim, phát video, tìm kiếm vào mảng JSON trên máy. | Sự kiện không gửi về máy chủ để phân tích hành vi và báo cáo kinh doanh. | Ingestion Pipeline: Kinesis / Kafka / Redis Streams đưa vào ClickHouse hoặc PostgreSQL analytical tables. |

---

### 2.3. Nhóm Tích Hợp Mạng & Media Tạm Thời

| Thành Phần | Tệp Nguồn | Trạng Thái Tạm Thời | Yêu Cầu Thay Thế Bằng Backend Thực |
| :--- | :--- | :--- | :--- |
| **Dịch Vụ Phim Bên Thứ Ba** | [`RemoteMovieRepository.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/Data/Repositories/RemoteMovieRepository.swift) | Gọi trực tiếp API bên thứ 3 (TMDB API v3) từ client iOS bằng `APIClient`. Khi lỗi hoặc với các mục phức tạp (Similar, TopRated, Discover), tự động kích hoạt fallback về `MockMovieRepository`. | Client iOS chỉ giao tiếp duy nhất với Flicker Core Backend (`https://api.flicker.tv/v1`). Backend sẽ chịu trách nhiệm đồng bộ dữ liệu, lưu cache và kiểm soát bản quyền. |
| **Luồng Video Mẫu** | [`PlayerConfiguration.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/Core/VideoPlayer/PlayerConfiguration.swift) | `fallbackHLSStream` trỏ tới video MP4 công khai mẫu của Google Cloud Storage (`BigBuckBunny.mp4`). | Video được phân phối qua Cloudflare Stream / CloudFront CDN dưới dạng HLS Đa luồng bitrate (Master Playlist `.m3u8` có chữ ký bảo mật Signed URL). |
| **Cấu Hình API Base URL**| [`AppConfiguration.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/App/AppConfiguration.swift) | `apiBaseURL = URL(string: "https://api.themoviedb.org/3")!` | Chuyển đổi linh hoạt theo biến môi trường: Development (`http://localhost:8080/api/v1`), Staging (`https://staging-api.flicker.tv/v1`), Production (`https://api.flicker.tv/v1`). |

---

## 3. Bản Đồ Chuyển Đổi Thực Thể & API (Mock-to-Backend Entity Map)

```mermaid
classDiagram
    class MockData {
        +allMovies: [Movie]
        +sampleHistory: [WatchHistoryItem]
        +sampleReviews: [UserReview]
    }
    class PostgresBackend {
        +table movies
        +table video_assets
        +table watch_history
        +table playback_progress
        +table reviews
        +table users
        +table subscriptions
    }
    class RedisCache {
        +trending_movies
        +user_sessions
        +playback_heartbeat
    }
    MockData ..> PostgresBackend : Migrate to Relational Tables
    MockData ..> RedisCache : High-speed In-Memory Cache
```

| Dữ Liệu Trong iOS Mock | Entity Đích Trên PostgreSQL | Nhóm API Quản Lý | Giai Đoạn Chuyển Đổi (Phases) |
| :--- | :--- | :--- | :--- |
| `MockData.allMovies` | `movies`, `genres`, `movie_genres`, `people`, `movie_cast`, `directors`, `seasons`, `episodes` | `/api/v1/movies/*`, `/api/v1/search` | **Giai đoạn 1 (Core)** |
| `LocalUserRepository` | `users`, `profiles`, `refresh_tokens` | `/api/v1/auth/*`, `/api/v1/profiles/*` | **Giai đoạn 1 (Core)** |
| `UserDefaultsWatchlistRepository` | `watchlist` | `/api/v1/watchlist/*` | **Giai đoạn 2 (User State)** |
| `UserDefaultsHistoryRepository` | `watch_history`, `playback_progress` | `/api/v1/history/*`, `/api/v1/playback/*` | **Giai đoạn 2 (User State)** |
| `UserDefaultsReviewRepository` | `ratings`, `reviews`, `review_likes` | `/api/v1/reviews/*`, `/api/v1/movies/{id}/ratings`| **Giai đoạn 3 (Social & Push)** |
| `LocalNotificationRepository` | `notifications`, `device_tokens` | `/api/v1/notifications/*` | **Giai đoạn 3 (Social & Push)** |
| `LocalSubscriptionRepository` | `subscriptions`, `subscription_history` | `/api/v1/subscriptions/*` | **Giai đoạn 4 (Monetization)** |
| `LocalRecommendationRepository` | Vector embeddings trong `movies` (`pgvector`) | `/api/v1/recommendations/*` | **Giai đoạn 4 (Monetization)** |
| `PlayerConfiguration.fallbackStream` | `video_assets`, `subtitles`, `audio_tracks` | HLS CDN Endpoint qua Cloudflare R2 | **Giai đoạn 2 (Media Streaming)** |

---

## 4. Chiến Lược Giữ Nguyên Mã Nguồn iOS Trong Quá Trình Phát Triển

Để tuân thủ tuyệt đối quy tắc **RULE 1, RULE 2 & RULE 3 trong `AGENTS.md`**:
1. Toàn bộ các thư mục `Mock/` và `Local/` sẽ được bảo lưu nguyên vẹn trong Xcode project.
2. Việc chuyển đổi trên iOS sẽ chỉ diễn ra tại một vị trí duy nhất: [`AppContainer.swift`](file:///Users/vanquyen/Documents/Flicker/Flicker/App/DI/AppContainer.swift).
3. `AppContainer` sẽ cho phép cấu hình cờ chuyển mạch (Feature Flag / Environment Switch):
   - Khi chạy `Mock/Offline`: Sử dụng các mock/local repositories có sẵn.
   - Khi chạy `Development/Production`: Khởi tạo các Remote Repositories mới kết nối tới Backend (`RemoteWatchlistRepository`, `RemoteHistoryRepository`, `RemoteUserRepository`...).
4. Giao diện (SwiftUI Views) và logic điều hướng hoàn toàn không bị ảnh hưởng và không cần viết lại bất kỳ màn hình nào.
