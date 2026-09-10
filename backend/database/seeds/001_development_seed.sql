-- Flicker Development Seed Data (Populates realistic cinematic data from MockData.swift)
-- Target Environment: Development ONLY

-- 1. SEED GENRES
INSERT INTO genres (id, name, slug) VALUES
(878, 'Sci-Fi', 'sci-fi'),
(28, 'Action', 'action'),
(18, 'Drama', 'drama'),
(12, 'Adventure', 'adventure'),
(53, 'Thriller', 'thriller'),
(80, 'Crime', 'crime'),
(16, 'Animation', 'animation'),
(9648, 'Mystery', 'mystery')
ON CONFLICT (id) DO NOTHING;

-- 2. SEED DIRECTORS & ACTORS (PEOPLE)
INSERT INTO people (id, name, original_name, profile_image_url, biography) VALUES
('d1', 'Christopher Nolan', 'Christopher Edward Nolan', 'https://image.tmdb.org/t/p/w185/xuAIuYSmsUzKlUMBFGVZaWsY3Z5.jpg', 'Visionary British-American filmmaker renowned for complex non-linear narratives.'),
('d2', 'Denis Villeneuve', 'Denis Villeneuve', 'https://image.tmdb.org/t/p/w185/pdw8x9f4aH7p86uO6nZ4W4z87V5.jpg', 'Acclaimed French-Canadian director famous for sci-fi epics.'),
('d3', 'Bong Joon-ho', 'Bong Joon-ho', 'https://image.tmdb.org/t/p/w185/8yY6T81d5fC9bY2wZ3j7k0w8GvX.jpg', 'Historic South Korean Academy Award and Palme d''Or winning director.'),
('d4', 'Hayao Miyazaki', 'Hayao Miyazaki', 'https://image.tmdb.org/t/p/w185/7c0c1qK5G9xX3r8Y9j5j8g7a8Z9.jpg', 'Legendary animator, co-founder of Studio Ghibli.'),
('c1', 'Timothée Chalamet', 'Timothée Hal Chalamet', 'https://image.tmdb.org/t/p/w185/BE2sdjpgsa2rNTFa66f7upkaOP.jpg', 'Academy Award-nominated American actor.'),
('c2', 'Zendaya', 'Zendaya Maree Stoermer Coleman', 'https://image.tmdb.org/t/p/w185/so3G5b6eGj3aX8v9g1K5h7b8Z9X.jpg', 'Emmy Award-winning American actress and cultural icon.'),
('c3', 'Rebecca Ferguson', 'Rebecca Louisa Ferguson Sundström', 'https://image.tmdb.org/t/p/w185/6NR8H9qJ3k8X7y0G6j8a9b8Z9X1.jpg', 'Swedish actress acclaimed for dramatic intensity.'),
('c4', 'Cillian Murphy', 'Cillian Murphy', 'https://image.tmdb.org/t/p/w185/dm6lG8bY3k9X7w0G6j8a9b8Z9X2.jpg', 'Academy Award-winning Irish actor renowned for intense roles.'),
('c5', 'Robert Downey Jr.', 'Robert John Downey Jr.', 'https://image.tmdb.org/t/p/w185/5q6lG8bY3k9X7w0G6j8a9b8Z9X3.jpg', 'Academy Award-winning American actor.'),
('c6', 'Emily Blunt', 'Emily Olivia Leah Blunt', 'https://image.tmdb.org/t/p/w185/8y6lG8bY3k9X7w0G6j8a9b8Z9X4.jpg', 'Acclaimed British actress.'),
('c7', 'Matthew McConaughey', 'Matthew David McConaughey', 'https://image.tmdb.org/t/p/w185/9y6lG8bY3k9X7w0G6j8a9b8Z9X5.jpg', 'Academy Award-winning actor.'),
('c8', 'Anne Hathaway', 'Anne Jacqueline Hathaway', 'https://image.tmdb.org/t/p/w185/1y6lG8bY3k9X7w0G6j8a9b8Z9X6.jpg', 'Academy Award-winning American actress.'),
('c9', 'Ryan Gosling', 'Ryan Thomas Gosling', 'https://image.tmdb.org/t/p/w185/2y6lG8bY3k9X7w0G6j8a9b8Z9X7.jpg', 'Oscar-nominated Canadian actor.'),
('c10', 'Harrison Ford', 'Harrison Ford', 'https://image.tmdb.org/t/p/w185/3y6lG8bY3k9X7w0G6j8a9b8Z9X8.jpg', 'Iconic American cultural actor.'),
('c11', 'Leonardo DiCaprio', 'Leonardo Wilhelm DiCaprio', 'https://image.tmdb.org/t/p/w185/4y6lG8bY3k9X7w0G6j8a9b8Z9X9.jpg', 'Academy Award-winning American actor.'),
('c12', 'Christian Bale', 'Christian Charles Philip Bale', 'https://image.tmdb.org/t/p/w185/7y6lG8bY3k9X7w0G6j8a9b8Z9X0.jpg', 'Transformative Academy Award-winning actor.'),
('c13', 'Heath Ledger', 'Heath Andrew Ledger', 'https://image.tmdb.org/t/p/w185/8z6lG8bY3k9X7w0G6j8a9b8Z9X1.jpg', 'Legendary Academy Award-winning actor.'),
('c14', 'Song Kang-ho', 'Song Kang-ho', 'https://image.tmdb.org/t/p/w185/9z6lG8bY3k9X7w0G6j8a9b8Z9X2.jpg', 'Veteran South Korean actor and Cannes Best Actor winner.'),
('c15', 'Robert Pattinson', 'Robert Douglas Thomas Pattinson', 'https://image.tmdb.org/t/p/w185/1z6lG8bY3k9X7w0G6j8a9b8Z9X3.jpg', 'Acclaimed British actor.')
ON CONFLICT (id) DO NOTHING;

-- 3. SEED MOVIES (9 CINEMATIC MASTERPIECES)
INSERT INTO movies (id, title, original_title, slug, type, overview, release_year, release_date, runtime_minutes, rating, vote_count, poster_url, backdrop_url, is_featured, is_coming_soon, country, content_rating, popularity_score) VALUES
('m_dune2', 'Dune: Part Two', 'Dune: Part Two', 'dune-part-two', 'movie', 'Paul Atreides unites with Chani and the Fremen while seeking revenge against the conspirators who destroyed his family.', '2024', '2024-03-01', 166, 8.5, 4200, 'https://image.tmdb.org/t/p/w500/1pdfLvkbY9ohJlCjQH2CZjjYVvJ.jpg', 'https://image.tmdb.org/t/p/w1280/xOMo8BRK7PfcJv9JCnx7s5hj0PX.jpg', TRUE, FALSE, 'United States', 'PG-13', 985.50),
('m_oppenheimer', 'Oppenheimer', 'Oppenheimer', 'oppenheimer', 'movie', 'The story of J. Robert Oppenheimer’s role in the development of the atomic bomb during World War II.', '2023', '2023-07-21', 180, 8.9, 12800, 'https://image.tmdb.org/t/p/w500/8Gxv8gSFCU0XGDykEGv7zR1n2ua.jpg', 'https://image.tmdb.org/t/p/w1280/fm6KqXpk3M2HVveHwCrBSSBaO0V.jpg', FALSE, FALSE, 'United States', 'R', 890.20),
('m_interstellar', 'Interstellar', 'Interstellar', 'interstellar', 'movie', 'The adventures of a group of explorers who make use of a newly discovered wormhole to surpass the limitations on human space travel.', '2014', '2014-11-07', 169, 8.7, 34500, 'https://image.tmdb.org/t/p/w500/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg', 'https://image.tmdb.org/t/p/w1280/rAiYTsqJJR9voYo4ED0doNuZ1Zg.jpg', FALSE, FALSE, 'United States', 'PG-13', 750.40),
('m_dark_knight', 'The Dark Knight', 'The Dark Knight', 'the-dark-knight', 'movie', 'Batman raises the stakes in his war on crime with the help of Lt. Jim Gordon and District Attorney Harvey Dent.', '2008', '2008-07-18', 152, 9.0, 32000, 'https://image.tmdb.org/t/p/w500/qJ2tW6WMUDux911r6m7haRef0WH.jpg', 'https://image.tmdb.org/t/p/w1280/nMKdUUepR0i5zn0y1T4CsSB5chy.jpg', FALSE, FALSE, 'United States', 'PG-13', 680.10),
('m_inception', 'Inception', 'Inception', 'inception', 'movie', 'Cobb, a skilled thief who commits corporate espionage by infiltrating the subconscious of his targets.', '2010', '2010-07-16', 148, 8.8, 36200, 'https://image.tmdb.org/t/p/w500/oYuLEt3zVCKq57qu2F8dT7NIa6f.jpg', 'https://image.tmdb.org/t/p/w1280/8ZTVqvKDQ8emSGUEMjsS4yHAwrp.jpg', FALSE, FALSE, 'United States', 'PG-13', 620.80),
('m_br2049', 'Blade Runner 2049', 'Blade Runner 2049', 'blade-runner-2049', 'movie', 'Thirty years after the events of the first film, a new blade runner unearths a long-buried secret.', '2017', '2017-10-06', 164, 8.0, 13500, 'https://image.tmdb.org/t/p/w500/gajva2L0rPYkEWjzgFlBXCAVBE5.jpg', 'https://image.tmdb.org/t/p/w1280/ilRyazdMJwN05exqhwK4tMKBYZs.jpg', FALSE, FALSE, 'United States', 'R', 540.30),
('m_parasite', 'Parasite', 'Gisaengchung', 'parasite', 'movie', 'All unemployed, Ki-taek''s family takes peculiar interest in the wealthy and glamorous Parks.', '2019', '2019-05-30', 132, 8.5, 17800, 'https://image.tmdb.org/t/p/w500/7IiTTgloJzvGI1TAYymCfbfl3vT.jpg', 'https://image.tmdb.org/t/p/w1280/TU9NIjwzjoKPwQHoHshkFcQUCG.jpg', FALSE, FALSE, 'South Korea', 'R', 510.90),
('m_spirited_away', 'Spirited Away', 'Sen to Chihiro no Kamikakushi', 'spirited-away', 'movie', 'A 10-year-old girl wanders into a world ruled by gods, witches, and spirits, where humans are changed into beasts.', '2001', '2001-07-20', 125, 8.6, 16500, 'https://image.tmdb.org/t/p/w500/39wmItIWsg5sZMyRUHLkWBcuVCM.jpg', 'https://image.tmdb.org/t/p/w1280/Ab8mkHmkYADjU7wQiOkia9BzGvS.jpg', FALSE, FALSE, 'Japan', 'PG', 480.00),
('m_mickey17', 'Mickey 17', 'Mickey 17', 'mickey-17', 'movie', 'An expendable employee on a human expedition sent to colonize the ice world refuses to let his clone replacement take his place.', '2025', '2025-01-31', 139, 0.0, 0, 'https://image.tmdb.org/t/p/w500/edKpE9B5qN3e559OuMCLZdW1iBZ.jpg', 'https://image.tmdb.org/t/p/w1280/hZkgoQYus5vegHoetLkCJzb17zJ.jpg', FALSE, TRUE, 'United States', 'R', 320.00)
ON CONFLICT (id) DO NOTHING;

-- 4. LINK MOVIE GENRES
INSERT INTO movie_genres (movie_id, genre_id) VALUES
('m_dune2', 878), ('m_dune2', 12), ('m_dune2', 18),
('m_oppenheimer', 18),
('m_interstellar', 878), ('m_interstellar', 18), ('m_interstellar', 12),
('m_dark_knight', 28), ('m_dark_knight', 80), ('m_dark_knight', 18),
('m_inception', 28), ('m_inception', 878), ('m_inception', 12),
('m_br2049', 878), ('m_br2049', 18), ('m_br2049', 53),
('m_parasite', 18), ('m_parasite', 53), ('m_parasite', 80),
('m_spirited_away', 16), ('m_spirited_away', 12),
('m_mickey17', 878), ('m_mickey17', 12)
ON CONFLICT DO NOTHING;

-- 5. LINK DIRECTORS
INSERT INTO directors (movie_id, person_id) VALUES
('m_dune2', 'd2'),
('m_oppenheimer', 'd1'),
('m_interstellar', 'd1'),
('m_dark_knight', 'd1'),
('m_inception', 'd1'),
('m_br2049', 'd2'),
('m_parasite', 'd3'),
('m_spirited_away', 'd4'),
('m_mickey17', 'd3')
ON CONFLICT DO NOTHING;

-- 6. LINK CAST MEMBERS
INSERT INTO movie_cast (movie_id, person_id, character_name, order_index) VALUES
('m_dune2', 'c1', 'Paul Atreides', 0),
('m_dune2', 'c2', 'Chani', 1),
('m_dune2', 'c3', 'Lady Jessica', 2),
('m_oppenheimer', 'c4', 'J. Robert Oppenheimer', 0),
('m_oppenheimer', 'c5', 'Lewis Strauss', 1),
('m_oppenheimer', 'c6', 'Katherine Oppenheimer', 2),
('m_interstellar', 'c7', 'Joseph Cooper', 0),
('m_interstellar', 'c8', 'Dr. Amelia Brand', 1),
('m_dark_knight', 'c12', 'Bruce Wayne / Batman', 0),
('m_dark_knight', 'c13', 'Joker', 1),
('m_inception', 'c11', 'Dom Cobb', 0),
('m_br2049', 'c9', 'Officer K', 0),
('m_br2049', 'c10', 'Rick Deckard', 1),
('m_parasite', 'c14', 'Kim Ki-taek', 0),
('m_mickey17', 'c15', 'Mickey Barnes', 0)
ON CONFLICT DO NOTHING;

-- 7. SEED USERS & PROFILES (Pre-seed Alex Rivera demo account)
-- Password is 'Password123!' (Pre-hashed with bcrypt cost 10)
INSERT INTO users (id, email, password_hash, status, role) VALUES
('018e6a12-89ab-7000-8000-000000000001', 'alex.flicker@cinematic.io', '$2a$10$e8w.i1y.F4R4c2R2m0c9vOM9fK7y6lG8bY3k9X7w0G6j8a9b8Z9X2', 'active', 'subscriber')
ON CONFLICT (id) DO NOTHING;

INSERT INTO profiles (id, user_id, name, avatar_url, is_kids, maturity_rating) VALUES
('018e6a12-89ab-7000-8000-000000000002', '018e6a12-89ab-7000-8000-000000000001', 'Alex Rivera', 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=300', FALSE, 'R'),
('018e6a12-89ab-7000-8000-000000000003', '018e6a12-89ab-7000-8000-000000000001', 'Leo (Kids)', 'https://images.unsplash.com/photo-1544717305-2782549b5136?w=300', TRUE, 'PG')
ON CONFLICT (id) DO NOTHING;

-- 8. SEED SUBSCRIPTIONS (Alex Rivera holds Premium VIP plan)
INSERT INTO subscriptions (id, user_id, plan, status, apple_original_transaction_id, current_period_start, current_period_end) VALUES
('018e6a12-89ab-7000-8000-000000000004', '018e6a12-89ab-7000-8000-000000000001', 'premium', 'active', '1000000987654321', NOW() - INTERVAL '30 days', NOW() + INTERVAL '335 days')
ON CONFLICT (id) DO NOTHING;

-- 9. SEED VIDEO ASSETS (HLS Manifests)
INSERT INTO video_assets (id, movie_id, hls_manifest_url, duration_seconds, aspect_ratio, max_resolution, hdr_format, drm_scheme, status) VALUES
('018e6a12-89ab-7000-8000-000000000010', 'm_dune2', 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4', 9960.0, '2.39:1', '4K', 'Dolby Vision', 'none', 'ready'),
('018e6a12-89ab-7000-8000-000000000011', 'm_oppenheimer', 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/TearsOfSteel.mp4', 10800.0, '2.20:1', '4K', 'HDR10', 'none', 'ready'),
('018e6a12-89ab-7000-8000-000000000012', 'm_interstellar', 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4', 10140.0, '2.39:1', '4K', 'HDR10', 'none', 'ready')
ON CONFLICT (id) DO NOTHING;

-- 10. SEED SUBTITLES & AUDIO TRACKS
INSERT INTO subtitles (video_asset_id, language_code, label, vtt_url, is_default) VALUES
('018e6a12-89ab-7000-8000-000000000010', 'vi', 'Tiếng Việt', 'https://cdn.flicker.tv/subtitles/dune2_vi.vtt', TRUE),
('018e6a12-89ab-7000-8000-000000000010', 'en', 'English [CC]', 'https://cdn.flicker.tv/subtitles/dune2_en.vtt', FALSE)
ON CONFLICT DO NOTHING;

INSERT INTO audio_tracks (video_asset_id, language_code, label, codec, channels, is_default) VALUES
('018e6a12-89ab-7000-8000-000000000010', 'en', 'English (Dolby Atmos)', 'atmos', 'spatial', TRUE),
('018e6a12-89ab-7000-8000-000000000010', 'vi', 'Tiếng Việt Thuyết Minh (5.1)', 'eac3', '5.1', FALSE)
ON CONFLICT DO NOTHING;

-- 11. SEED WATCHLIST & PLAYBACK PROGRESS (Continue Watching)
INSERT INTO watchlist (profile_id, movie_id, added_at) VALUES
('018e6a12-89ab-7000-8000-000000000002', 'm_dune2', NOW() - INTERVAL '2 days'),
('018e6a12-89ab-7000-8000-000000000002', 'm_interstellar', NOW() - INTERVAL '5 days'),
('018e6a12-89ab-7000-8000-000000000002', 'm_inception', NOW() - INTERVAL '10 days')
ON CONFLICT DO NOTHING;

-- Dune 2: paused at 50% (4980s / 9960s) -> Valid for Continue Watching
-- Oppenheimer: finished at 98% (10600s / 10800s) -> Excluded from Continue Watching
INSERT INTO playback_progress (profile_id, movie_id, position_seconds, duration_seconds, is_completed, updated_at) VALUES
('018e6a12-89ab-7000-8000-000000000002', 'm_dune2', 4980.0, 9960.0, FALSE, NOW() - INTERVAL '1 hour'),
('018e6a12-89ab-7000-8000-000000000002', 'm_oppenheimer', 10600.0, 10800.0, TRUE, NOW() - INTERVAL '3 days')
ON CONFLICT DO NOTHING;

INSERT INTO watch_history (profile_id, movie_id, last_position_seconds, total_duration_seconds, watched_at) VALUES
('018e6a12-89ab-7000-8000-000000000002', 'm_dune2', 4980.0, 9960.0, NOW() - INTERVAL '1 hour'),
('018e6a12-89ab-7000-8000-000000000002', 'm_oppenheimer', 10600.0, 10800.0, NOW() - INTERVAL '3 days')
ON CONFLICT DO NOTHING;

-- 12. SEED REVIEWS & NOTIFICATIONS
INSERT INTO ratings (profile_id, movie_id, score) VALUES
('018e6a12-89ab-7000-8000-000000000002', 'm_dune2', 9.5),
('018e6a12-89ab-7000-8000-000000000002', 'm_oppenheimer', 9.0)
ON CONFLICT DO NOTHING;

INSERT INTO reviews (profile_id, movie_id, review_text, likes_count, is_spoiler, status) VALUES
('018e6a12-89ab-7000-8000-000000000002', 'm_dune2', 'Kỹ xảo hình ảnh và thiết kế âm thanh của Denis Villeneuve đạt chuẩn mực điện ảnh cao nhất hiện nay.', 42, FALSE, 'approved'),
('018e6a12-89ab-7000-8000-000000000002', 'm_oppenheimer', 'Diễn xuất đỉnh cao của Cillian Murphy và nhịp phim căng thẳng nghẹt thở từ đầu tới cuối.', 38, FALSE, 'approved')
ON CONFLICT DO NOTHING;

INSERT INTO notifications (profile_id, type, title, message, target_movie_id, thumbnail_url, is_read, created_at) VALUES
('018e6a12-89ab-7000-8000-000000000002', 'newMovie', 'Dune: Part Two đã có mặt trên Flicker', 'Siêu phẩm của Denis Villeneuve hiện đã sẵn sàng với chuẩn 4K Dolby Atmos.', 'm_dune2', 'https://image.tmdb.org/t/p/w500/1pdfLvkbY9ohJlCjQH2CZjjYVvJ.jpg', FALSE, NOW() - INTERVAL '2 hours'),
('018e6a12-89ab-7000-8000-000000000002', 'watchlistRelease', 'Nhắc nhở Watchlist: Oppenheimer', 'Một tác phẩm trong danh sách xem sau của bạn đã sẵn sàng thưởng thức tối nay.', 'm_oppenheimer', 'https://image.tmdb.org/t/p/w500/8Gxv8gSFCU0XGDykEGv7zR1n2ua.jpg', FALSE, NOW() - INTERVAL '18 hours')
ON CONFLICT DO NOTHING;
