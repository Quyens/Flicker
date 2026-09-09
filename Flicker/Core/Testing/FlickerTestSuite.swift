import Foundation

/// Comprehensive automated test runner and verification suite for Flicker (AUDIT & HARDENING Phase).
/// Covers 9 mission-critical business logic domains with zero external test framework dependency.
public struct TestResult: Sendable {
    public let domain: String
    public let name: String
    public let passed: Bool
    public let message: String
}

public struct TestSuiteReport: Sendable {
    public let totalTests: Int
    public let passedTests: Int
    public let failedTests: Int
    public let duration: TimeInterval
    public let results: [TestResult]
    
    public var isAllPassed: Bool {
        failedTests == 0
    }
}

public enum FlickerTestSuite {
    
    // MARK: - Main Test Execution Entry Point
    
    public static func runAllTests() async -> TestSuiteReport {
        let startTime = Date()
        var results: [TestResult] = []
        
        // 1. MovieRepository Tests
        results.append(contentsOf: await runMovieRepositoryTests())
        
        // 2. SearchMoviesUseCase Tests
        results.append(contentsOf: await runSearchMoviesUseCaseTests())
        
        // 3. WatchlistRepository Tests
        results.append(contentsOf: await runWatchlistRepositoryTests())
        
        // 4. HistoryRepository Tests
        results.append(contentsOf: await runHistoryRepositoryTests())
        
        // 5. ContinueWatchingUseCase Tests
        results.append(contentsOf: await runContinueWatchingUseCaseTests())
        
        // 6. PlaybackProgress Tests
        results.append(contentsOf: runPlaybackProgressTests())
        
        // 7. Authentication Tests
        results.append(contentsOf: await runAuthenticationTests())
        
        // 8. DataMapping Tests
        results.append(contentsOf: runDataMappingTests())
        
        // 9. ErrorHandling Tests
        results.append(contentsOf: runErrorHandlingTests())
        
        let duration = Date().timeIntervalSince(startTime)
        let passed = results.filter { $0.passed }.count
        let failed = results.filter { !$0.passed }.count
        
        return TestSuiteReport(
            totalTests: results.count,
            passedTests: passed,
            failedTests: failed,
            duration: duration,
            results: results
        )
    }
    
    // MARK: - 1. MovieRepository Tests
    
    private static func runMovieRepositoryTests() async -> [TestResult] {
        var results: [TestResult] = []
        let repo = MockMovieRepository()
        
        // Test 1.1: Trending movies
        do {
            let trending = try await repo.getTrendingMovies()
            results.append(TestResult(
                domain: "MovieRepository",
                name: "test_getTrendingMovies_returnsNonEmptyList",
                passed: !trending.isEmpty,
                message: "Returned \(trending.count) trending movies"
            ))
        } catch {
            results.append(TestResult(
                domain: "MovieRepository",
                name: "test_getTrendingMovies_returnsNonEmptyList",
                passed: false,
                message: "Failed with error: \(error)"
            ))
        }
        
        // Test 1.2: Movie detail
        do {
            let movie = try await repo.getMovieDetail(id: "m_dune2")
            let hasDetails = movie.title == "Dune: Part Two" && !movie.overview.isEmpty
            results.append(TestResult(
                domain: "MovieRepository",
                name: "test_getMovieDetail_returnsCorrectMovie",
                passed: hasDetails,
                message: "Found movie '\(movie.title)' with ID \(movie.id)"
            ))
        } catch {
            results.append(TestResult(
                domain: "MovieRepository",
                name: "test_getMovieDetail_returnsCorrectMovie",
                passed: false,
                message: "Failed with error: \(error)"
            ))
        }
        
        // Test 1.3: Search movies
        do {
            let searchResults = try await repo.searchMovies(query: "Oppenheimer")
            let matches = searchResults.contains { $0.title.contains("Oppenheimer") }
            results.append(TestResult(
                domain: "MovieRepository",
                name: "test_searchMovies_returnsMatchingTitles",
                passed: matches,
                message: "Found \(searchResults.count) results matching 'Oppenheimer'"
            ))
        } catch {
            results.append(TestResult(
                domain: "MovieRepository",
                name: "test_searchMovies_returnsMatchingTitles",
                passed: false,
                message: "Failed with error: \(error)"
            ))
        }
        
        return results
    }
    
    // MARK: - 2. SearchMoviesUseCase Tests
    
    private static func runSearchMoviesUseCaseTests() async -> [TestResult] {
        var results: [TestResult] = []
        let movieRepo = MockMovieRepository()
        let searchHistoryKey = "test_search_history_\(UUID().uuidString)"
        let searchHistoryRepo = UserDefaultsSearchHistoryRepository(
            userDefaults: .standard,
            storageKey: searchHistoryKey
        )
        let useCase = DefaultSearchMoviesUseCase(
            movieRepository: movieRepo,
            searchHistoryRepository: searchHistoryRepo
        )
        
        // Test 2.1: Whitespace trimming
        do {
            let resultsWithSpaces = try await useCase.execute(query: "  Dune  ", filter: nil)
            let trimmedSuccess = resultsWithSpaces.contains { $0.title.contains("Dune") }
            results.append(TestResult(
                domain: "SearchMoviesUseCase",
                name: "test_search_withLeadingTrailingSpaces_trimsCorrectly",
                passed: trimmedSuccess,
                message: "Trimming executed successfully, returned \(resultsWithSpaces.count) results"
            ))
        } catch {
            results.append(TestResult(
                domain: "SearchMoviesUseCase",
                name: "test_search_withLeadingTrailingSpaces_trimsCorrectly",
                passed: false,
                message: "Failed with error: \(error)"
            ))
        }
        
        // Test 2.2: Empty query without active filter returns empty list
        do {
            let emptyResults = try await useCase.execute(query: "   ", filter: nil)
            results.append(TestResult(
                domain: "SearchMoviesUseCase",
                name: "test_search_emptyQueryWithoutFilter_returnsEmpty",
                passed: emptyResults.isEmpty,
                message: "Empty query correctly returned 0 results"
            ))
        } catch {
            results.append(TestResult(
                domain: "SearchMoviesUseCase",
                name: "test_search_emptyQueryWithoutFilter_returnsEmpty",
                passed: false,
                message: "Failed with error: \(error)"
            ))
        }
        
        // Test 2.3: Genre filtering
        do {
            let filter = SearchFilter(genreId: 878) // Sci-Fi
            let filteredResults = try await useCase.execute(query: "", filter: filter)
            let allMatchGenre = filteredResults.allSatisfy { movie in
                movie.genres.contains { $0.id == 878 }
            }
            results.append(TestResult(
                domain: "SearchMoviesUseCase",
                name: "test_search_withGenreFilter_filtersAccurately",
                passed: !filteredResults.isEmpty && allMatchGenre,
                message: "Filtered \(filteredResults.count) movies with Genre 878"
            ))
        } catch {
            results.append(TestResult(
                domain: "SearchMoviesUseCase",
                name: "test_search_withGenreFilter_filtersAccurately",
                passed: false,
                message: "Failed with error: \(error)"
            ))
        }
        
        return results
    }
    
    // MARK: - 3. WatchlistRepository Tests
    
    private static func runWatchlistRepositoryTests() async -> [TestResult] {
        var results: [TestResult] = []
        let testKey = "test_watchlist_\(UUID().uuidString)"
        let repo = UserDefaultsWatchlistRepository(
            userDefaults: .standard,
            storageKey: testKey
        )
        defer {
            UserDefaults.standard.removeObject(forKey: testKey)
        }
        
        let sampleMovie = MockData.allMovies[0]
        
        // Test 3.1: Add to watchlist
        do {
            try await repo.addToWatchlist(movie: sampleMovie)
            let isIn = try await repo.isInWatchlist(movieId: sampleMovie.id)
            results.append(TestResult(
                domain: "WatchlistRepository",
                name: "test_addToWatchlist_persistsMovie",
                passed: isIn,
                message: "Movie successfully added and verified in Watchlist"
            ))
        } catch {
            results.append(TestResult(
                domain: "WatchlistRepository",
                name: "test_addToWatchlist_persistsMovie",
                passed: false,
                message: "Failed with error: \(error)"
            ))
        }
        
        // Test 3.2: Prevent duplicates
        do {
            try await repo.addToWatchlist(movie: sampleMovie)
            let items = try await repo.getWatchlistItems()
            let countForMovie = items.filter { $0.movie.id == sampleMovie.id }.count
            results.append(TestResult(
                domain: "WatchlistRepository",
                name: "test_duplicateAdd_doesNotCreateDuplicates",
                passed: countForMovie == 1,
                message: "Duplicate add properly deduplicated to exactly 1 item"
            ))
        } catch {
            results.append(TestResult(
                domain: "WatchlistRepository",
                name: "test_duplicateAdd_doesNotCreateDuplicates",
                passed: false,
                message: "Failed with error: \(error)"
            ))
        }
        
        // Test 3.3: Remove from watchlist
        do {
            try await repo.removeFromWatchlist(movieId: sampleMovie.id)
            let isInAfterRemoval = try await repo.isInWatchlist(movieId: sampleMovie.id)
            results.append(TestResult(
                domain: "WatchlistRepository",
                name: "test_removeFromWatchlist_removesItem",
                passed: !isInAfterRemoval,
                message: "Movie removed cleanly, isInWatchlist returned false"
            ))
        } catch {
            results.append(TestResult(
                domain: "WatchlistRepository",
                name: "test_removeFromWatchlist_removesItem",
                passed: false,
                message: "Failed with error: \(error)"
            ))
        }
        
        return results
    }
    
    // MARK: - 4. HistoryRepository Tests
    
    private static func runHistoryRepositoryTests() async -> [TestResult] {
        var results: [TestResult] = []
        let testKey = "test_history_\(UUID().uuidString)"
        let repo = UserDefaultsHistoryRepository(
            userDefaults: .standard,
            storageKey: testKey
        )
        defer {
            UserDefaults.standard.removeObject(forKey: testKey)
        }
        
        let sampleMovie = MockData.allMovies[0]
        
        // Test 4.1: Save playback progress
        do {
            try await repo.saveProgress(
                movie: sampleMovie,
                positionSeconds: 1800.0,
                totalDurationSeconds: 7200.0
            )
            let progress = try await repo.getProgress(movieId: sampleMovie.id)
            let passed = progress != nil && progress?.positionSeconds == 1800.0
            results.append(TestResult(
                domain: "HistoryRepository",
                name: "test_savePlaybackProgress_storesPosition",
                passed: passed,
                message: "Saved position 1800s for movie \(sampleMovie.id)"
            ))
        } catch {
            results.append(TestResult(
                domain: "HistoryRepository",
                name: "test_savePlaybackProgress_storesPosition",
                passed: false,
                message: "Failed with error: \(error)"
            ))
        }
        
        // Test 4.2: Clear history
        do {
            try await repo.clearAllHistory()
            let progressAfterClear = try await repo.getProgress(movieId: sampleMovie.id)
            results.append(TestResult(
                domain: "HistoryRepository",
                name: "test_clearHistory_wipesAllRecords",
                passed: progressAfterClear == nil,
                message: "History cleared successfully"
            ))
        } catch {
            results.append(TestResult(
                domain: "HistoryRepository",
                name: "test_clearHistory_wipesAllRecords",
                passed: false,
                message: "Failed with error: \(error)"
            ))
        }
        
        return results
    }
    
    // MARK: - 5. ContinueWatchingUseCase Tests
    
    private static func runContinueWatchingUseCaseTests() async -> [TestResult] {
        var results: [TestResult] = []
        let testKey = "test_history_cw_\(UUID().uuidString)"
        let repo = UserDefaultsHistoryRepository(
            userDefaults: .standard,
            storageKey: testKey
        )
        defer {
            UserDefaults.standard.removeObject(forKey: testKey)
        }
        
        let movie1 = MockData.allMovies[0] // 50% watched
        let movie2 = MockData.allMovies[1] // 98% finished
        
        do {
            // First clear sample seeded data
            try await repo.clearAllHistory()
            
            try await repo.saveProgress(movie: movie1, positionSeconds: 3600, totalDurationSeconds: 7200) // 50%
            try await repo.saveProgress(movie: movie2, positionSeconds: 7000, totalDurationSeconds: 7200) // 97.2% (> 95%)
            
            let useCase = DefaultGetContinueWatchingUseCase(historyRepository: repo)
            let continueWatchingItems = try await useCase.execute()
            
            let containsMovie1 = continueWatchingItems.contains { $0.movieId == movie1.id }
            let excludesMovie2 = !continueWatchingItems.contains { $0.movieId == movie2.id }
            
            results.append(TestResult(
                domain: "ContinueWatchingUseCase",
                name: "test_continueWatching_filtersOutCompletedMoviesOver95Percent",
                passed: containsMovie1 && excludesMovie2,
                message: "Included 50% watched (\(movie1.id)) and correctly excluded >95% completed (\(movie2.id))"
            ))
        } catch {
            results.append(TestResult(
                domain: "ContinueWatchingUseCase",
                name: "test_continueWatching_filtersOutCompletedMoviesOver95Percent",
                passed: false,
                message: "Failed with error: \(error)"
            ))
        }
        
        return results
    }
    
    // MARK: - 6. PlaybackProgress Tests
    
    private static func runPlaybackProgressTests() -> [TestResult] {
        var results: [TestResult] = []
        
        // Test 6.1: Percentage calculation
        let progress = PlaybackProgress(currentTime: 3600, duration: 7200, bufferedTime: 4000)
        let isHalf = abs(progress.progressPercentage - 0.5) < 0.001
        results.append(TestResult(
            domain: "PlaybackProgress",
            name: "test_progressPercentage_calculatesAccurately",
            passed: isHalf,
            message: "Progress percentage calculated as \(progress.progressPercentage)"
        ))
        
        // Test 6.2: Completion detection at 95%
        let almostDone = PlaybackProgress(currentTime: 6900, duration: 7200, bufferedTime: 7200) // 95.8%
        let notDone = PlaybackProgress(currentTime: 3000, duration: 7200, bufferedTime: 4000) // 41.6%
        results.append(TestResult(
            domain: "PlaybackProgress",
            name: "test_isCompleted_triggersAt95Percent",
            passed: almostDone.isCompleted && !notDone.isCompleted,
            message: "almostDone.isCompleted=\(almostDone.isCompleted), notDone.isCompleted=\(notDone.isCompleted)"
        ))
        
        // Test 6.3: Time formatting
        let formattedHours = PlaybackProgress.formatTime(seconds: 3665) // 1:01:05
        let formattedMins = PlaybackProgress.formatTime(seconds: 125) // 02:05
        let timeCorrect = formattedHours == "1:01:05" && formattedMins == "02:05"
        results.append(TestResult(
            domain: "PlaybackProgress",
            name: "test_formatTime_formatsHoursAndMinutesCorrectly",
            passed: timeCorrect,
            message: "Formatted hours: '\(formattedHours)', minutes: '\(formattedMins)'"
        ))
        
        return results
    }
    
    // MARK: - 7. Authentication Tests
    
    private static func runAuthenticationTests() async -> [TestResult] {
        var results: [TestResult] = []
        let repo = LocalUserRepository()
        let loginUseCase = DefaultLoginUseCase(userRepository: repo)
        let registerUseCase = DefaultRegisterUseCase(userRepository: repo)
        let logoutUseCase = DefaultLogoutUseCase(userRepository: repo)
        
        // Test 7.1: Invalid email format
        do {
            _ = try await loginUseCase.execute(email: "notanemail", password: "Password123")
            results.append(TestResult(
                domain: "Authentication",
                name: "test_login_invalidEmailFormat_throwsError",
                passed: false,
                message: "Expected error for invalid email but succeeded"
            ))
        } catch let authError as AuthError {
            results.append(TestResult(
                domain: "Authentication",
                name: "test_login_invalidEmailFormat_throwsError",
                passed: authError == .invalidEmailFormat,
                message: "Correctly caught AuthError.invalidEmailFormat"
            ))
        } catch {
            results.append(TestResult(
                domain: "Authentication",
                name: "test_login_invalidEmailFormat_throwsError",
                passed: false,
                message: "Unexpected error: \(error)"
            ))
        }
        
        // Test 7.2: Weak password
        do {
            _ = try await loginUseCase.execute(email: "valid@flicker.tv", password: "123")
            results.append(TestResult(
                domain: "Authentication",
                name: "test_login_shortPassword_throwsError",
                passed: false,
                message: "Expected error for weak password but succeeded"
            ))
        } catch let authError as AuthError {
            results.append(TestResult(
                domain: "Authentication",
                name: "test_login_shortPassword_throwsError",
                passed: authError == .weakPassword,
                message: "Correctly caught AuthError.weakPassword"
            ))
        } catch {
            results.append(TestResult(
                domain: "Authentication",
                name: "test_login_shortPassword_throwsError",
                passed: false,
                message: "Unexpected error: \(error)"
            ))
        }
        
        // Test 7.3: Registration validation (empty name)
        do {
            _ = try await registerUseCase.execute(name: "   ", email: "new@flicker.tv", password: "SecurePassword123")
            results.append(TestResult(
                domain: "Authentication",
                name: "test_register_emptyName_throwsError",
                passed: false,
                message: "Expected error for empty name but succeeded"
            ))
        } catch let authError as AuthError {
            results.append(TestResult(
                domain: "Authentication",
                name: "test_register_emptyName_throwsError",
                passed: authError == .invalidCredentials,
                message: "Correctly rejected empty name"
            ))
        } catch {
            results.append(TestResult(
                domain: "Authentication",
                name: "test_register_emptyName_throwsError",
                passed: false,
                message: "Unexpected error: \(error)"
            ))
        }
        
        // Test 7.4: Logout clears session
        do {
            try await logoutUseCase.execute()
            let current = try await repo.getCurrentUser()
            results.append(TestResult(
                domain: "Authentication",
                name: "test_logout_clearsSession",
                passed: current == nil,
                message: "Session successfully invalidated after logout"
            ))
        } catch {
            results.append(TestResult(
                domain: "Authentication",
                name: "test_logout_clearsSession",
                passed: false,
                message: "Failed with error: \(error)"
            ))
        }
        
        return results
    }
    
    // MARK: - 8. DataMapping Tests
    
    private static func runDataMappingTests() -> [TestResult] {
        var results: [TestResult] = []
        
        let sampleDTO = MovieDTO(
            id: 9999,
            title: "Interstellar Odyssey",
            overview: "A journey beyond known physics.",
            posterPath: "/poster_path.jpg",
            backdropPath: "/backdrop_path.jpg",
            voteAverage: 8.9,
            voteCount: 15420,
            releaseDate: "2024-11-07",
            genreIds: [878, 18],
            genres: [
                GenreDTO(id: 878, name: "Science Fiction"),
                GenreDTO(id: 18, name: "Drama")
            ],
            runtime: 169,
            credits: CreditsDTO(
                cast: [
                    CastDTO(id: 101, name: "Matthew M", character: "Cooper", profilePath: "/matt.jpg")
                ],
                crew: [
                    CrewDTO(id: 202, name: "Christopher N", job: "Director", profilePath: "/chris.jpg")
                ]
            )
        )
        
        let movie = MovieMapper.toDomain(dto: sampleDTO)
        
        // Test 8.1: Basic mappings
        let basicsPass = movie.id == "9999" &&
            movie.title == "Interstellar Odyssey" &&
            movie.overview == "A journey beyond known physics." &&
            movie.rating == 8.9 &&
            movie.runtimeMinutes == 169
        
        results.append(TestResult(
            domain: "DataMapping",
            name: "test_movieMapper_mapsBasicFieldsCorrectly",
            passed: basicsPass,
            message: "Basic fields mapped accurately"
        ))
        
        // Test 8.2: Year extraction from "YYYY-MM-DD"
        let yearPass = movie.releaseYear == "2024"
        results.append(TestResult(
            domain: "DataMapping",
            name: "test_movieMapper_extractsReleaseYearFromDate",
            passed: yearPass,
            message: "Extracted year '\(movie.releaseYear)' from '2024-11-07'"
        ))
        
        // Test 8.3: Cast and Crew roles
        let castMatch = movie.cast.first?.name == "Matthew M" && movie.cast.first?.characterName == "Cooper"
        let crewMatch = movie.directors.first?.name == "Christopher N" && movie.directors.first?.role == .director
        results.append(TestResult(
            domain: "DataMapping",
            name: "test_movieMapper_mapsCastAndDirectorsCorrectly",
            passed: castMatch && crewMatch,
            message: "Cast and directors mapped correctly"
        ))
        
        return results
    }
    
    // MARK: - 9. ErrorHandling Tests
    
    private static func runErrorHandlingTests() -> [TestResult] {
        var results: [TestResult] = []
        
        // Test 9.1: NetworkError descriptions are user friendly
        let noConn = NetworkError.noInternetConnection
        let timeout = NetworkError.timeout
        let notFound = NetworkError.httpError(statusCode: 404, data: nil)
        let serverErr = NetworkError.httpError(statusCode: 503, data: nil)
        
        let netFriendly = (noConn.errorDescription?.contains("internet") == true) &&
                          (timeout.errorDescription?.contains("timed out") == true) &&
                          (notFound.errorDescription?.contains("not found") == true) &&
                          (serverErr.errorDescription?.contains("unavailable") == true)
        
        results.append(TestResult(
            domain: "ErrorHandling",
            name: "test_networkError_descriptionsAreUserFriendly",
            passed: netFriendly,
            message: "All NetworkError messages provide polite, actionable guidance"
        ))
        
        // Test 9.2: AuthError descriptions
        let weakPass = AuthError.weakPassword
        let invalidEmail = AuthError.invalidEmailFormat
        let authFriendly = (weakPass.errorDescription?.contains("6 characters") == true) &&
                           (invalidEmail.errorDescription?.contains("valid email") == true)
        
        results.append(TestResult(
            domain: "ErrorHandling",
            name: "test_authError_descriptionsAreClear",
            passed: authFriendly,
            message: "AuthError descriptions clearly inform user on constraint requirements"
        ))
        
        return results
    }
}
