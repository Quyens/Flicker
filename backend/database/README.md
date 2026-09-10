# Flicker Production Database Layer

Thư mục này chứa toàn bộ tầng cơ sở dữ liệu quan hệ **PostgreSQL 16+** của hệ sinh thái streaming Flicker.

---

## 1. Cấu Trúc Thư Mục

```
backend/database/
├── config/
│   ├── .env.example             # Mẫu biến môi trường kết nối database
│   └── environments.json        # Cấu hình cụ thể cho Development / Staging / Production
├── migrations/                  # 8 Cặp migrations chuẩn SQL UP/DOWN
│   ├── 000001_create_users_and_profiles.{up,down}.sql
│   ├── 000002_create_catalog_and_people.{up,down}.sql
│   ├── 000003_create_seasons_and_episodes.{up,down}.sql
│   ├── 000004_create_video_assets_subtitles_audio.{up,down}.sql
│   ├── 000005_create_user_state_and_playback.{up,down}.sql
│   ├── 000006_create_ratings_and_reviews.{up,down}.sql
│   ├── 000007_create_notifications_and_subscriptions.{up,down}.sql
│   └── 000008_create_triggers_and_indexes.{up,down}.sql
├── seeds/
│   └── 001_development_seed.sql # Seed 9 phim điện ảnh, đạo diễn, diễn viên, user demo
├── scripts/
│   └── migrate.py               # CLI tool kiểm tra và quản lý migrations
├── tests/
│   └── test_schema_integrity.py # Bộ kiểm thử tự động toàn vẹn lược đồ quan hệ
├── docker-compose.yml           # Khởi động PostgreSQL 16 & Redis 7 nội bộ
└── README.md
```

---

## 2. Danh Sách 20 Thực Thể Đã Triển Khai

1. `users`: Tài khoản định danh gốc, email duy nhất, password hash, vai trò.
2. `profiles`: Hồ sơ thành viên gia đình, chế độ trẻ em (Kids), PIN 4 số.
3. `movies`: Danh mục tác phẩm điện ảnh/series, điểm đánh giá, số lượt bình chọn.
4. `genres`: 8 thể loại phim chuẩn (Sci-Fi, Action, Drama, Thriller...).
5. `movie_genres`: Bảng liên kết nhiều-nhiều giữa Phim và Thể loại.
6. `people`: Nghệ sĩ (Đạo diễn, Diễn viên, Biên kịch).
7. `movie_cast`: Dàn diễn viên theo phim, tên nhân vật, thứ tự hiển thị.
8. `directors`: Đạo diễn chỉ đạo tác phẩm.
9. `seasons`: Các mùa phim của TV Series.
10. `episodes`: Các tập phim, thời lượng, hình ảnh trích đoạn.
11. `video_assets`: Luồng HLS manifest, thời lượng, chuẩn 4K, HDR10, Dolby Vision, FairPlay DRM.
12. `subtitles`: Phụ đề đa ngôn ngữ WebVTT.
13. `audio_tracks`: Kênh âm thanh Dolby Atmos, Dolby Digital Plus 5.1.
14. `watchlist`: Danh sách lưu phim xem sau theo từng Profile.
15. `watch_history`: Lịch sử xem phim, tự động tính tỷ lệ hoàn thành.
16. `playback_progress`: Lưu vị trí dừng phát thời gian thực phục vụ Tiếp Tục Xem (Continue Watching).
17. `ratings`: Điểm đánh giá sao của người dùng.
18. `reviews`: Nhận xét bình luận, kiểm duyệt nội dung, cờ tiết lộ nội dung (spoiler).
19. `notifications`: Thông báo đẩy và thông báo ứng dụng.
20. `subscriptions`: Quản lý gói thuê bao Free/Standard/Premium tích hợp Apple StoreKit 2.

---

## 3. Hướng Dẫn Khởi Chạy

### 3.1. Khởi động Cơ sở dữ liệu nội bộ với Docker
```bash
cd backend/database
docker compose up -d
```

### 3.2. Chạy Kiểm Thử Toàn Vẹn Lược Đồ
```bash
python3 backend/database/tests/test_schema_integrity.py
```

### 3.3. Áp dụng Migrations vào PostgreSQL trực tiếp
```bash
# Nạp toàn bộ migrations vào database
for f in backend/database/migrations/*.up.sql; do
    psql -h localhost -U flicker_admin -d flicker_dev -f "$f"
done

# Nạp dữ liệu mẫu cho môi trường Development
psql -h localhost -U flicker_admin -d flicker_dev -f backend/database/seeds/001_development_seed.sql
```
