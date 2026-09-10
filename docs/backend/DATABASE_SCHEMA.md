# Đặc Tả Lược Đồ Cơ Sở Dữ Liệu PostgreSQL (Flicker Database Schema)

Tài liệu này định nghĩa lược đồ quan hệ chuẩn hóa bậc 3 (3NF) trên nền tảng **PostgreSQL 16+** cho hệ sinh thái streaming Flicker, bao gồm mã DDL chi tiết, khóa chính, khóa ngoại, ràng buộc toàn vẹn và các chỉ mục tối ưu hóa hiệu năng cao.

---

## 1. Sơ Đồ Thực Thể Quan Hệ (Entity-Relationship Diagram)

```mermaid
erDiagram
    users ||--o{ profiles : "has many"
    users ||--o{ subscriptions : "owns"
    
    profiles ||--o{ watchlist : "saves"
    profiles ||--o{ watch_history : "watches"
    profiles ||--o{ playback_progress : "tracks"
    profiles ||--o{ ratings : "rates"
    profiles ||--o{ reviews : "writes"
    profiles ||--o{ notifications : "receives"

    movies ||--o{ movie_genres : "categorized in"
    genres ||--o{ movie_genres : "contains"
    
    movies ||--o{ movie_cast : "features"
    people ||--o{ movie_cast : "acts as"
    
    movies ||--o{ directors : "directed by"
    people ||--o{ directors : "directs"

    movies ||--o{ seasons : "contains (if series)"
    seasons ||--o{ episodes : "has"

    movies ||--o{ video_assets : "has stream asset"
    episodes ||--o{ video_assets : "has episode stream"

    video_assets ||--o{ subtitles : "has subtitles"
    video_assets ||--o{ audio_tracks : "has audio"

    movies ||--o{ watchlist : "bookmarked"
    movies ||--o{ watch_history : "logged"
    movies ||--o{ playback_progress : "progress saved"
    movies ||--o{ ratings : "rated"
    movies ||--o{ reviews : "reviewed"
```

---

## 2. Tiêu Chuẩn & Quy Ước Thiết Kế Dữ Liệu

1. **Khóa chính (Primary Key):** Toàn bộ các bảng sử dụng kiểu `UUID` (ưu tiên sinh bằng thuật toán **UUIDv7** để bảo đảm tính ngẫu nhiên nhưng sắp xếp tuần tự theo thời gian tạo, giúp cây B-Tree Index không bị phân mảnh và phân trang theo thời gian đạt hiệu năng cao nhất).
2. **Thời gian:** Mọi trường thời gian sử dụng kiểu `TIMESTAMPTZ` (Timestamp with Time Zone, chuẩn UTC).
3. **Quy tắc đặt tên:** Tên bảng và tên cột tuân theo chuẩn `snake_case` số nhiều cho bảng (`users`, `movies`) và số ít cho cột (`user_id`, `created_at`).
4. **Xóa mềm (Soft Delete):** Các bảng nhạy cảm (`users`, `profiles`, `reviews`) hỗ trợ cột `deleted_at TIMESTAMPTZ NULL`.
5. **Metadata mở rộng:** Sử dụng kiểu `JSONB` cho các trường có cấu trúc linh hoạt theo từng phim (ví dụ: thông số dải động HDR10, Dolby Vision, thông tin cấp phép bản quyền).

---

## 3. Mã Nguồn SQL DDL Chi Tiết (PostgreSQL 16)

### 3.1. Nhóm Người Dùng & Hồ Sơ (Users & Profiles)

```sql
-- Kích hoạt extension UUID và Vector
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Bảng người dùng gốc (users)
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'suspended', 'pending_verification')),
    role VARCHAR(50) NOT NULL DEFAULT 'subscriber' CHECK (role IN ('subscriber', 'admin', 'content_manager')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ NULL
);

CREATE INDEX idx_users_email ON users(email) WHERE deleted_at IS NULL;

-- Bảng hồ sơ xem phim cho từng thành viên trong gia đình (profiles)
CREATE TABLE profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    avatar_url TEXT NULL,
    is_kids BOOLEAN NOT NULL DEFAULT FALSE,
    pin_code VARCHAR(4) NULL,
    language_code VARCHAR(10) NOT NULL DEFAULT 'vi',
    maturity_rating VARCHAR(10) NOT NULL DEFAULT 'R' CHECK (maturity_rating IN ('G', 'PG', 'PG-13', 'R', 'NC-17')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ NULL
);

CREATE INDEX idx_profiles_user_id ON profiles(user_id);
```

---

### 3.2. Nhóm Danh Mục Phim, Thể Loại & Nghệ Sĩ (Catalog, Genres & People)

```sql
-- Bảng thể loại phim (genres)
CREATE TABLE genres (
    id INT PRIMARY KEY, -- Giữ id số nguyên tương thích mã TMDB (vd: 878: Sci-Fi, 28: Action)
    name VARCHAR(100) NOT NULL UNIQUE,
    slug VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Bảng danh mục tác phẩm phim/series (movies)
CREATE TABLE movies (
    id VARCHAR(100) PRIMARY KEY, -- Cho phép dùng định dạng mã định danh linh hoạt (vd: 'm_dune2' hoặc UUID)
    title VARCHAR(255) NOT NULL,
    original_title VARCHAR(255) NULL,
    slug VARCHAR(255) NOT NULL UNIQUE,
    type VARCHAR(20) NOT NULL DEFAULT 'movie' CHECK (type IN ('movie', 'series')),
    overview TEXT NOT NULL DEFAULT '',
    release_year VARCHAR(4) NOT NULL,
    release_date DATE NULL,
    runtime_minutes INT NULL,
    rating NUMERIC(3, 1) NOT NULL DEFAULT 0.0 CHECK (rating >= 0.0 AND rating <= 10.0),
    vote_count INT NOT NULL DEFAULT 0,
    poster_url TEXT NULL,
    backdrop_url TEXT NULL,
    trailer_url TEXT NULL,
    is_featured BOOLEAN NOT NULL DEFAULT FALSE,
    is_coming_soon BOOLEAN NOT NULL DEFAULT FALSE,
    country VARCHAR(100) NULL,
    content_rating VARCHAR(20) NOT NULL DEFAULT 'PG-13',
    popularity_score NUMERIC(10, 2) NOT NULL DEFAULT 0.0,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb, -- Thông số âm thanh, tỷ lệ khung hình, v.v.
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_movies_is_featured ON movies(is_featured) WHERE is_featured = TRUE;
CREATE INDEX idx_movies_rating_popularity ON movies(rating DESC, popularity_score DESC);
CREATE INDEX idx_movies_release_year ON movies(release_year);

-- Bảng liên kết Phim và Thể loại (movie_genres)
CREATE TABLE movie_genres (
    movie_id VARCHAR(100) NOT NULL REFERENCES movies(id) ON DELETE CASCADE,
    genre_id INT NOT NULL REFERENCES genres(id) ON DELETE CASCADE,
    PRIMARY KEY (movie_id, genre_id)
);

CREATE INDEX idx_movie_genres_genre_id ON movie_genres(genre_id);

-- Bảng nghệ sĩ: Diễn viên, Đạo diễn, Biên kịch (people)
CREATE TABLE people (
    id VARCHAR(100) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    original_name VARCHAR(255) NULL,
    profile_image_url TEXT NULL,
    biography TEXT NULL,
    birth_date DATE NULL,
    place_of_birth VARCHAR(255) NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Bảng danh sách diễn viên của phim (movie_cast)
CREATE TABLE movie_cast (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    movie_id VARCHAR(100) NOT NULL REFERENCES movies(id) ON DELETE CASCADE,
    person_id VARCHAR(100) NOT NULL REFERENCES people(id) ON DELETE CASCADE,
    character_name VARCHAR(255) NOT NULL,
    order_index INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (movie_id, person_id, character_name)
);

CREATE INDEX idx_movie_cast_movie_id ON movie_cast(movie_id, order_index ASC);

-- Bảng đạo diễn của phim (directors)
CREATE TABLE directors (
    movie_id VARCHAR(100) NOT NULL REFERENCES movies(id) ON DELETE CASCADE,
    person_id VARCHAR(100) NOT NULL REFERENCES people(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (movie_id, person_id)
);

CREATE INDEX idx_directors_person_id ON directors(person_id);
```

---

### 3.3. Nhóm Phim Bộ: Mùa & Tập (Seasons & Episodes)

```sql
-- Bảng các mùa phim của TV Series (seasons)
CREATE TABLE seasons (
    id VARCHAR(100) PRIMARY KEY,
    movie_id VARCHAR(100) NOT NULL REFERENCES movies(id) ON DELETE CASCADE,
    season_number INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    overview TEXT NOT NULL DEFAULT '',
    poster_url TEXT NULL,
    air_date DATE NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (movie_id, season_number)
);

CREATE INDEX idx_seasons_movie_id ON seasons(movie_id, season_number ASC);

-- Bảng các tập phim (episodes)
CREATE TABLE episodes (
    id VARCHAR(100) PRIMARY KEY,
    season_id VARCHAR(100) NOT NULL REFERENCES seasons(id) ON DELETE CASCADE,
    episode_number INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    overview TEXT NOT NULL DEFAULT '',
    runtime_minutes INT NULL,
    still_url TEXT NULL,
    air_date DATE NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (season_id, episode_number)
);

CREATE INDEX idx_episodes_season_id ON episodes(season_id, episode_number ASC);
```

---

### 3.4. Nhóm Tài Nguyên Truyền Phát & Bản Quyền (Video Assets, Subtitles & Audio)

```sql
-- Bảng tài nguyên video HLS master và file nguồn (video_assets)
CREATE TABLE video_assets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    movie_id VARCHAR(100) NULL REFERENCES movies(id) ON DELETE CASCADE,
    episode_id VARCHAR(100) NULL REFERENCES episodes(id) ON DELETE CASCADE,
    hls_manifest_url TEXT NOT NULL,       -- URL tới master.m3u8 trên CDN
    dash_manifest_url TEXT NULL,          -- URL tới master.mpd (nếu có)
    master_source_url TEXT NULL,          -- Đường dẫn file gốc trên Cloudflare R2 nội bộ
    duration_seconds DOUBLE PRECISION NOT NULL,
    aspect_ratio VARCHAR(20) NOT NULL DEFAULT '16:9',
    max_resolution VARCHAR(20) NOT NULL DEFAULT '1080p' CHECK (max_resolution IN ('480p', '720p', '1080p', '4K')),
    hdr_format VARCHAR(20) NOT NULL DEFAULT 'SDR' CHECK (hdr_format IN ('SDR', 'HDR10', 'Dolby Vision')),
    drm_scheme VARCHAR(20) NOT NULL DEFAULT 'none' CHECK (drm_scheme IN ('none', 'fairplay', 'widevine')),
    fairplay_key_id VARCHAR(100) NULL,    -- Khóa cấp phép FairPlay KSM
    status VARCHAR(50) NOT NULL DEFAULT 'ready' CHECK (status IN ('uploading', 'processing', 'ready', 'failed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CHECK (
        (movie_id IS NOT NULL AND episode_id IS NULL) OR
        (movie_id IS NULL AND episode_id IS NOT NULL)
    )
);

CREATE INDEX idx_video_assets_movie_id ON video_assets(movie_id);
CREATE INDEX idx_video_assets_episode_id ON video_assets(episode_id);

-- Bảng phụ đề đa ngôn ngữ (subtitles)
CREATE TABLE subtitles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    video_asset_id UUID NOT NULL REFERENCES video_assets(id) ON DELETE CASCADE,
    language_code VARCHAR(10) NOT NULL, -- 'vi', 'en', 'fr', 'ko'
    label VARCHAR(100) NOT NULL,        -- 'Tiếng Việt', 'English [CC]'
    vtt_url TEXT NOT NULL,              -- Đường dẫn file WebVTT
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    is_forced_narrative BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (video_asset_id, language_code, label)
);

CREATE INDEX idx_subtitles_asset_id ON subtitles(video_asset_id);

-- Bảng kênh âm thanh đa ngôn ngữ (audio_tracks)
CREATE TABLE audio_tracks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    video_asset_id UUID NOT NULL REFERENCES video_assets(id) ON DELETE CASCADE,
    language_code VARCHAR(10) NOT NULL,
    label VARCHAR(100) NOT NULL,        -- 'Tiếng Việt gốc', 'English - Dolby Atmos'
    codec VARCHAR(50) NOT NULL DEFAULT 'aac' CHECK (codec IN ('aac', 'eac3', 'ac3', 'atmos')),
    channels VARCHAR(10) NOT NULL DEFAULT '5.1' CHECK (channels IN ('2.0', '5.1', '7.1', 'spatial')),
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_audio_tracks_asset_id ON audio_tracks(video_asset_id);
```

---

### 3.5. Nhóm Tương Tác Người Dùng & Đồng Bộ Trạng Thái (Watchlist, History & Progress)

```sql
-- Bảng danh sách xem sau (watchlist)
CREATE TABLE watchlist (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    movie_id VARCHAR(100) NOT NULL REFERENCES movies(id) ON DELETE CASCADE,
    added_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (profile_id, movie_id)
);

CREATE INDEX idx_watchlist_profile_added ON watchlist(profile_id, added_at DESC);

-- Bảng lịch sử phát lại (watch_history)
CREATE TABLE watch_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    movie_id VARCHAR(100) NOT NULL REFERENCES movies(id) ON DELETE CASCADE,
    episode_id VARCHAR(100) NULL REFERENCES episodes(id) ON DELETE CASCADE,
    last_position_seconds DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    total_duration_seconds DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    completion_percentage DOUBLE PRECISION GENERATED ALWAYS AS (
        CASE 
            WHEN total_duration_seconds > 0 THEN LEAST(GREATEST(last_position_seconds / total_duration_seconds, 0.0), 1.0)
            ELSE 0.0
        END
    ) STORED,
    watched_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (profile_id, movie_id, episode_id)
);

CREATE INDEX idx_watch_history_profile_recent ON watch_history(profile_id, watched_at DESC);

-- Bảng tiến độ tiếp tục xem thời gian thực (playback_progress)
CREATE TABLE playback_progress (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    movie_id VARCHAR(100) NOT NULL REFERENCES movies(id) ON DELETE CASCADE,
    episode_id VARCHAR(100) NULL REFERENCES episodes(id) ON DELETE CASCADE,
    position_seconds DOUBLE PRECISION NOT NULL,
    duration_seconds DOUBLE PRECISION NOT NULL,
    is_completed BOOLEAN NOT NULL DEFAULT FALSE, -- Đặt TRUE khi xem >= 95%
    device_id VARCHAR(100) NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (profile_id, movie_id, episode_id)
);

-- Chỉ mục tối ưu hóa riêng cho hàng Continue Watching: chỉ lấy các phim chưa hoàn thành (< 95%)
CREATE INDEX idx_continue_watching ON playback_progress(profile_id, updated_at DESC) 
WHERE is_completed = FALSE AND (position_seconds / NULLIF(duration_seconds, 0)) >= 0.01;
```

---

### 3.6. Nhóm Đánh Giá, Xếp Hạng & Bình Luận (Ratings & Reviews)

```sql
-- Bảng đánh giá điểm sao (ratings)
CREATE TABLE ratings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    movie_id VARCHAR(100) NOT NULL REFERENCES movies(id) ON DELETE CASCADE,
    score NUMERIC(3, 1) NOT NULL CHECK (score >= 1.0 AND score <= 10.0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (profile_id, movie_id)
);

CREATE INDEX idx_ratings_movie_id ON ratings(movie_id);

-- Bảng bình luận nhận xét (reviews)
CREATE TABLE reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    movie_id VARCHAR(100) NOT NULL REFERENCES movies(id) ON DELETE CASCADE,
    rating_id UUID NULL REFERENCES ratings(id) ON DELETE SET NULL,
    review_text TEXT NOT NULL,
    likes_count INT NOT NULL DEFAULT 0,
    is_spoiler BOOLEAN NOT NULL DEFAULT FALSE,
    status VARCHAR(50) NOT NULL DEFAULT 'approved' CHECK (status IN ('pending', 'approved', 'rejected')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ NULL
);

CREATE INDEX idx_reviews_movie_created ON reviews(movie_id, created_at DESC) WHERE status = 'approved' AND deleted_at IS NULL;

-- Bảng lượt thích bình luận (review_likes)
CREATE TABLE review_likes (
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    review_id UUID NOT NULL REFERENCES reviews(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (profile_id, review_id)
);
```

---

### 3.7. Nhóm Thông Báo Đẩy & Thuê Bao (Notifications & Subscriptions)

```sql
-- Bảng thông báo ứng dụng (notifications)
CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    type VARCHAR(50) NOT NULL CHECK (type IN ('newMovie', 'newEpisode', 'watchlistRelease', 'continueWatchingReminder', 'system')),
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    target_movie_id VARCHAR(100) NULL REFERENCES movies(id) ON DELETE SET NULL,
    thumbnail_url TEXT NULL,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_notifications_profile_unread ON notifications(profile_id, is_read, created_at DESC);

-- Bảng đăng ký Apple Device Token cho APNs Push
CREATE TABLE device_tokens (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    device_token VARCHAR(255) NOT NULL UNIQUE,
    platform VARCHAR(20) NOT NULL DEFAULT 'iOS' CHECK (platform IN ('iOS', 'iPadOS', 'tvOS')),
    app_version VARCHAR(20) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Bảng quản lý gói thuê bao người dùng (subscriptions)
CREATE TABLE subscriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    plan VARCHAR(50) NOT NULL DEFAULT 'free' CHECK (plan IN ('free', 'standard', 'premium')),
    status VARCHAR(50) NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'expired', 'in_billing_retry', 'revoked')),
    apple_original_transaction_id VARCHAR(100) NULL UNIQUE,
    apple_latest_transaction_id VARCHAR(100) NULL,
    apple_product_id VARCHAR(100) NULL,
    current_period_start TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    current_period_end TIMESTAMPTZ NOT NULL,
    cancel_at_period_end BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_subscriptions_user_status ON subscriptions(user_id, status);
CREATE INDEX idx_subscriptions_apple_tx ON subscriptions(apple_original_transaction_id);
```

---

## 4. Ràng Buộc Trigger Tự Động Hóa (Triggers & Automatic Calculations)

```sql
-- Trigger tự động cập nhật vote_count và rating trung bình của Movie khi có bài đánh giá mới
CREATE OR REPLACE FUNCTION update_movie_rating_stats()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE movies
    SET 
        rating = COALESCE((SELECT ROUND(AVG(score)::numeric, 1) FROM ratings WHERE movie_id = NEW.movie_id), 0.0),
        vote_count = (SELECT COUNT(*) FROM ratings WHERE movie_id = NEW.movie_id),
        updated_at = NOW()
    WHERE id = NEW.movie_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_after_rating_upsert
AFTER INSERT OR UPDATE ON ratings
FOR EACH ROW
EXECUTE FUNCTION update_movie_rating_stats();
```
