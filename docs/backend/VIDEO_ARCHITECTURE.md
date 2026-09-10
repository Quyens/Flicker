# Kiến Trúc Truyền Phát & Xử Lý Video Điện Ảnh (Flicker Video Architecture)

Tài liệu này xác lập tiêu chuẩn công nghệ truyền phát video độ trễ thấp, chất lượng điện ảnh cao cấp (4K UHD, HDR10, Dolby Vision, Dolby Atmos) và cơ chế bảo vệ bản quyền số **Apple FairPlay Streaming (FPS)** cho hệ sinh thái **Flicker**, tuân thủ nguyên tắc cách ly module trong `AGENTS.md Section 13`.

---

## 1. Sơ Đồ Kiến Trúc Đường Ống Video Toàn Diện (End-to-End Pipeline)

```mermaid
graph LR
    subgraph Ingestion & Processing
        MasterSource[Video Gốc Mezzanine ProRes/MP4] --> UploadBucket[(R2 Ingest Bucket)]
        UploadBucket --> TranscodeWorker[FFmpeg Transcode Worker]
        TranscodeWorker --> EncodingLadder[Multi-Bitrate Ladder 4K/1080p/720p/480p]
        EncodingLadder --> Packager[CMAF / HLS Packager]
    end

    subgraph DRM & Encryption
        Packager --> EncryptionEngine[CBCS AES-128 Encryption]
        EncryptionEngine --> FairPlayKSM[Apple FairPlay Key Server KSM]
    end

    subgraph Storage & CDN Delivery
        EncryptionEngine --> MediaStorage[(Cloudflare R2 Public Media Bucket)]
        MediaStorage --> CloudflareEdge[Cloudflare Global CDN]
    end

    subgraph Apple Client Playback
        CloudflareEdge -->|Signed HLS Manifest .m3u8| iOSPlayer[Flicker iOS AVPlayer / AVKit]
        iOSPlayer -->|SPC Certificate & License Request| FairPlayKSM
        FairPlayKSM -->|CKC License Key| iOSPlayer
    end
```

---

## 2. Thang Mã Hóa Thích Ứng Đa Tốc Độ (Adaptive Bitrate Ladder)

Để đảm bảo phát mượt mà trên mọi điều kiện mạng (từ 4G/5G chập chờn trên tàu xe đến Wi-Fi 6 tốc độ cao tại nhà), mỗi video được chuyển mã thành thang phân giải và bitrate thích ứng sau:

| Độ Phân Giải | Tỉ Lệ Khung Hình | Tốc Độ Khung Hình | Video Codec | Bitrate Video (Kbps) | Audio Codec & Bitrate | Đối Tượng Thiết Bị |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **4K UHD (2160p)** | 16:9 / 2.39:1 | 24 / 60 fps | **HEVC (H.265)** | 16,000 - 22,000 | Dolby Atmos / E-AC-3 (448k) | iPad Pro M-Series, Apple TV 4K |
| **Full HD (1080p High)**| 16:9 / 2.39:1| 24 / 60 fps | **HEVC (H.265)** | 6,500 - 8,500 | Dolby Digital Plus 5.1 (384k) | iPhone 15/16 Pro, iPad Air |
| **Full HD (1080p Med)** | 16:9 / 2.39:1| 24 fps | **AVC (H.264)** | 4,500 - 5,500 | AAC-LC Stereo (192k) | Mọi iPhone tiêu chuẩn |
| **HD (720p)** | 16:9 | 24 fps | **AVC (H.264)** | 2,400 - 3,200 | AAC-LC Stereo (128k) | Mạng di động trung bình |
| **SD (480p)** | 16:9 | 24 fps | **AVC (H.264)** | 1,000 - 1,400 | AAC-LC Stereo (96k) | Tiết kiệm dữ liệu di động |
| **Low (360p)** | 16:9 | 24 fps | **AVC (H.264)** | 500 - 700 | AAC-LC Stereo (64k) | Khởi động tức thì khi mạng yếu |

---

## 3. Cấu Trúc Đóng Gói HLS & CMAF (HLS Packaging Standards)

1. **Chuẩn Đóng Gói CMAF (Common Media Application Format):**
   - Sử dụng định dạng container `.mp4` phân đoạn (`.m4s` chunks) thay cho chuẩn `.ts` cũ.
   - Cho phép cùng một tập tin phân đoạn phục vụ cả chuẩn HLS (hệ sinh thái Apple) lẫn MPEG-DASH (nền tảng khác trong tương lai), tiết kiệm 50% dung lượng lưu trữ R2.
2. **Thời Lượng Phân Đoạn (Segment Duration):** Cố định **4.0 giây** cho mỗi phân đoạn (`EXT-X-TARGETDURATION:4`). Đây là con số lý tưởng cân bằng giữa tốc độ chuyển đổi bitrate thích ứng (ABR Switching) và số lượng yêu cầu HTTP tới máy chủ CDN.
3. **Cấu Trúc Tệp Manifest Master:**
```m3u8
#EXTM3U
#EXT-X-VERSION:7

# --- AUDIO TRACKS ---
#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="audio-main",NAME="Tiếng Việt",DEFAULT=YES,AUTOSELECT=YES,LANGUAGE="vi",URI="audio_vi.m3u8"
#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="audio-main",NAME="English Atmos",DEFAULT=NO,AUTOSELECT=YES,LANGUAGE="en",URI="audio_en_atmos.m3u8"

# --- SUBTITLE TRACKS ---
#EXT-X-MEDIA:TYPE=SUBTITLES,GROUP-ID="subs",NAME="Tiếng Việt",DEFAULT=YES,AUTOSELECT=YES,LANGUAGE="vi",URI="sub_vi.m3u8"
#EXT-X-MEDIA:TYPE=SUBTITLES,GROUP-ID="subs",NAME="English",DEFAULT=NO,AUTOSELECT=NO,LANGUAGE="en",URI="sub_en.m3u8"

# --- VIDEO STREAMS ---
#EXT-X-STREAM-INF:BANDWIDTH=18000000,AVERAGE-BANDWIDTH=16000000,RESOLUTION=3840x2160,CODECS="hvc1.2.4.L153.B0,ec-3",AUDIO="audio-main",SUBTITLES="subs"
video_4k.m3u8

#EXT-X-STREAM-INF:BANDWIDTH=5500000,AVERAGE-BANDWIDTH=4800000,RESOLUTION=1920x1080,CODECS="avc1.64002a,mp4a.40.2",AUDIO="audio-main",SUBTITLES="subs"
video_1080p.m3u8

#EXT-X-STREAM-INF:BANDWIDTH=2800000,AVERAGE-BANDWIDTH=2400000,RESOLUTION=1280x720,CODECS="avc1.4d401f,mp4a.40.2",AUDIO="audio-main",SUBTITLES="subs"
video_720p.m3u8
```

---

## 4. Bảo Vệ Bản Quyền Số Apple FairPlay Streaming (FPS DRM)

Để đáp ứng tiêu chuẩn phân phối phim Hollywood và bảo vệ bản quyền:

```mermaid
sequenceDiagram
    autonumber
    actor Client as Flicker iOS (AVPlayer)
    participant FPS as Apple FairPlay Key Server (KSM)
    participant CDN as Cloudflare CDN / R2
    participant OS as Apple iOS Secure Enclave

    Client->>CDN: Tải Master HLS Manifest (.m3u8)
    CDN-->>Client: Trả về Manifest có tag #EXT-X-KEY:METHOD=SAMPLE-AES,KEYFORMAT="com.apple.streamingkeydelivery"
    Client->>Client: AVPlayerItem phát hiện luồng mã hóa, kích hoạt AVContentKeySession
    Client->>FPS: Tải Application Certificate (.der)
    Client->>OS: Tạo Server Playback Context (SPC) mã hóa từ thiết bị
    Client->>FPS: Gửi SPC qua POST /api/v1/drm/fairplay/license
    FPS->>FPS: Xác thực quyền thuê bao người dùng & Thiết bị
    FPS->>FPS: Giải mã SPC, lấy Content Key từ Key Store
    FPS->>FPS: Sinh Content Key Context (CKC) mã hóa
    FPS-->>Client: Trả về CKC
    Client->>OS: Nạp CKC vào Secure Enclave để giải mã khung hình video trực tiếp trên phần cứng
```

### Các Tính Năng Bảo Vệ Phần Cứng Được Kích Hoạt Trên iOS:
- **Ngăn Chặn Quay Màn Hình & Chụp Màn Hình:** Khi người dùng bật tính năng Screen Recording trên iOS, hệ thống Secure Enclave của Apple tự động che đen toàn bộ khung hình video của `AVPlayerLayer`.
- **Hạn Chế Ngõ Ra HDMI (HDCP 2.2):** Tự động hạ độ phân giải nếu kết nối với màn hình ngoài không hỗ trợ chuẩn mã hóa bản quyền số HDCP 2.2.
- **Tải Về Ngoại Tuyến Được Cấp Phép (Offline FairPlay Lease):** Khi người dùng tải phim về máy để xem offline, máy chủ cấp chứng chỉ **Persistent Content Key** có thời hạn sử dụng (ví dụ: 30 ngày kể từ ngày tải, hoặc 48 giờ kể từ khi bấm xem lần đầu tiên). Hết hạn, key tự động bị trục xuất khỏi máy.

---

## 5. Mạng Phân Phối Video Không Phí Egress (Cloudflare R2 + CDN)

Hạ tầng lưu trữ và phân phối video của Flicker được tối ưu hóa đặc biệt về chi phí:
1. **Lưu Trữ Gốc (Origin Storage):** Toàn bộ file master và phân đoạn HLS được lưu trên **Cloudflare R2**. Nhờ chính sách **Zero Egress Fees**, việc truyền tải hàng trăm Terabyte video mỗi tháng từ R2 tới CDN không phát sinh bất kỳ chi phí băng thông nào.
2. **Chữ Ký Truy Cập Bảo Mật (Signed URLs / Signed Cookies):**
   - Không cho phép truy cập trực tiếp file video tĩnh.
   - Mỗi phiên phát chỉ được cấp quyền xem qua URL có chữ ký HMAC kèm thời hạn sống (Token Expiry 6 giờ):
   `https://stream.flicker.tv/media/dune2/master.m3u8?token=exp=1725980000&hmac=4b8c...`
   - URL gắn chặt với địa chỉ IP hoặc dải mạng của thiết bị, chống việc chia sẻ link phát lậu ra bên ngoài.

---

## 6. Cơ Chế Đồng Bộ Tiến Độ Nhịp Tim Thời Gian Thực (Playback Heartbeat Engine)

Để thực hiện lời hứa trải nghiệm người dùng trong `AGENTS.md Section 9`:
> *"Xem phim dừng ở 43:21 trên iPhone -> Đóng app -> Mở app trên iPad -> Tiếp tục xem chính xác tại 43:21."*

1. **Chu Kỳ Báo Cáo:** `PlayerManager` trên iOS gửi `POST /api/v1/playback/heartbeat` đều đặn mỗi **10 giây**.
2. **Xử Lý Bất Đồng Bộ Cực Nhanh (High-throughput Ingestion):**
   - Yêu cầu heartbeat không ghi trực tiếp vào PostgreSQL (để tránh làm nghẽn I/O cơ sở dữ liệu khi có hàng chục nghìn người xem cùng lúc).
   - Dữ liệu được đẩy thẳng vào **Redis Hash**: `progress:{profileId}:{movieId}` (độ trễ phản hồi < 2ms).
   - Một **Worker nền** chạy định kỳ cứ mỗi 30 giây sẽ flush đồng loạt các bản ghi tiến độ từ Redis vào bảng `playback_progress` của PostgreSQL theo lô (Batch Upsert).
3. **Phát Hiện Hoàn Tất (Completion Detection):**
   - Khi tỷ lệ xem đạt `>= 95%` thời lượng (`is_completed = TRUE`), hệ thống tự động gỡ phim khỏi thanh Continue Watching và ghi nhận vào Lịch sử Xem Hoàn Thành.
