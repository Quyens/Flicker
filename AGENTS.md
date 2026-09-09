FLICKER — AI DEVELOPMENT RULES
1. PROJECT IDENTITY
Project name: Flicker
Flicker is a modern iOS movie streaming application.

The goal is to build a production-quality application that is:

Fast
Stable
Maintainable
Modular
Scalable
Easy to test
Easy to upgrade
Consistent in UI/UX
Primary platform:
iOS
iPadOS when practical
Primary technologies:
Swift
SwiftUI
Swift Concurrency
AVKit
AVFoundation
URLSession
SwiftData or Core Data
Swift Package Manager when modularization becomes necessary
2. ABSOLUTE RULES
These rules apply to every task.
RULE 1 — DO NOT BUILD EVERYTHING AT ONCE
Never implement the entire application in one task.
Follow ROADMAP.md strictly.

Only work on the current phase.

Do not implement features from future phases unless explicitly requested.

RULE 2 — INSPECT BEFORE MODIFYING
Before writing code:
Inspect the existing project.
Understand the current folder structure.
Search for existing implementations.
Check existing models.
Check existing services.
Check existing components.
Check current navigation.
Check current dependencies.
Never create a duplicate implementation before checking whether one already exists.
RULE 3 — PRESERVE WORKING CODE
Do not rewrite working code unnecessarily.
Before changing an existing file:

Understand why it exists.
Identify its dependencies.
Determine whether the change can be isolated.
Preserve existing behavior.
Prefer small changes over large rewrites.
RULE 4 — ONE FEATURE AT A TIME
Each task must have a clearly defined scope.
Example:

GOOD:

"Implement the Home screen using mock movie data."

BAD:

"Build Home, Search, Player, Authentication, Downloads and AI recommendations."

Complete the smallest useful feature first.

RULE 5 — BUILD AFTER SIGNIFICANT CHANGES
After implementing a meaningful change:
Build the project.
Fix compilation errors.
Run relevant tests.
Check affected screens.
Check for obvious regressions.
Never knowingly leave the project in a broken state.
3. ARCHITECTURE
Use a feature-oriented architecture.
Preferred structure:

Flicker/
├── App/
├── Core/
├── DesignSystem/
├── Domain/
├── Data/
├── Features/
└── Resources/

Feature structure:
Features/
├── Home/
├── Search/
├── MovieDetail/
├── Player/
├── Watchlist/
├── History/
├── Profile/
├── Downloads/
└── Settings/

Do not create a giant global folder such as:
Views/
ViewModels/
Managers/
Utils/

if doing so causes unrelated features to become tightly coupled.
4. ARCHITECTURAL FLOW
Use:
SwiftUI View
    ↓
ViewModel
    ↓
UseCase
    ↓
Repository Protocol
    ↓
Repository Implementation
    ↓
Remote API / Local Storage / Cache

The View must NOT directly call:
URLSession
Database
API endpoints
Authentication services
Video networking
Persistent storage
5. DOMAIN LAYER
Domain models must remain independent from UI and networking implementation.
Example:

Domain/
├── Models/
│   ├── Movie.swift
│   ├── Episode.swift
│   ├── Genre.swift
│   ├── Person.swift
│   └── User.swift
│
├── Repositories/
│   ├── MovieRepository.swift
│   ├── WatchlistRepository.swift
│   ├── HistoryRepository.swift
│   └── UserRepository.swift
│
└── UseCases/

Repositories should normally be protocols.
Example:

protocol MovieRepository {
    func getTrendingMovies() async throws -> [Movie]
    func getMovieDetail(id: String) async throws -> Movie
    func searchMovies(query: String) async throws -> [Movie]
}

6. DATA LAYER
Keep API models separate from domain models.
Required flow:

API Response
    ↓
DTO
    ↓
Mapper
    ↓
Domain Model
    ↓
ViewModel
    ↓
SwiftUI

Never use API DTOs directly throughout the UI.
Preferred structure:

Data/
├── API/
│   ├── APIClient.swift
│   ├── Endpoint.swift
│   └── NetworkError.swift
│
├── DTOs/
├── Mappers/
├── Repositories/
└── Local/

7. NETWORKING
All API requests must go through a centralized networking layer.
Do not scatter raw URLSession calls throughout the project.

Networking must support:

async/await
HTTP error handling
decoding errors
network errors
timeout handling
cancellation
request configuration
reasonable retry behavior where appropriate
Do not duplicate API request logic.
8. DEPENDENCY INJECTION
Dependencies must be injectable.
Avoid:

final class HomeViewModel {
    let repository = MovieRepositoryImpl()
}

Prefer:
final class HomeViewModel {
    private let repository: MovieRepository

    init(repository: MovieRepository) {
        self.repository = repository
    }
}

Dependency injection must allow:
Production implementations
Mock implementations
Unit testing
Future backend replacement
9. STATE MANAGEMENT
Features must explicitly represent:
idle
loading
success
empty
error
Example:
enum HomeState {
    case idle
    case loading
    case loaded(HomeData)
    case empty
    case error(Error)
}

Avoid unnecessary combinations of Boolean states that can create contradictory states.
10. DESIGN SYSTEM
All reusable visual values must be centralized.
Create:

DesignSystem/
├── Colors
├── Typography
├── Spacing
├── Radius
├── Shadows
└── Components

Reusable components may include:
FlickerButton
FlickerPoster
FlickerMovieCard
FlickerBadge
FlickerLoadingView
FlickerErrorView
FlickerEmptyState

Do not duplicate the same component across multiple features.
11. UI STYLE
Flicker should have a premium cinematic identity.
Default direction:

Dark-first design
Cinematic artwork
Large backdrops
Rounded cards
Clean typography
Smooth transitions
Subtle animations
Clear hierarchy
Minimal visual clutter
Do not copy another streaming application's UI exactly.
The interface should have its own Flicker identity.

12. IMAGE LOADING
Movie applications use many images.
Image loading must be asynchronous and cache-aware.

Preferred flow:

Memory Cache
    ↓
Disk Cache
    ↓
Network

Requirements:
Avoid unnecessary downloads.
Use appropriate image sizes.
Support cancellation.
Avoid loading full-resolution images for small thumbnails.
Prevent excessive memory usage.
Keep scrolling smooth.
13. VIDEO PLAYER
Video playback must be isolated from normal feature UI.
Preferred structure:

Core/
└── VideoPlayer/
    ├── PlayerManager.swift
    ├── PlayerState.swift
    ├── PlayerConfiguration.swift
    ├── SubtitleManager.swift
    └── PlaybackProgress.swift

The architecture should be capable of supporting:
HLS
Multiple qualities
Subtitles
Multiple audio tracks
Fullscreen
Resume playback
Auto-next episode
Picture-in-Picture
Playback errors
Future DRM integration
Do not implement advanced player features before the roadmap reaches them.
Only use media sources that Flicker is authorized to distribute.

14. LOCAL STORAGE
Local storage may be used for:
Watchlist
Viewing history
Continue Watching
User preferences
Cached metadata
Offline downloads when implemented
The UI must not directly depend on database implementation details.
15. NAVIGATION
Navigation should be predictable and centralized where practical.
Prefer typed routes such as:

enum AppRoute {
    case home
    case search
    case movieDetail(id: String)
    case player(id: String)
    case profile
}

Avoid uncontrolled navigation logic scattered across many Views.
16. ERROR HANDLING
Every network-dependent feature must support:
Loading
Success
Empty
Error
Retry

Errors shown to users must be understandable.
Never expose raw technical errors unless appropriate.

Never silently ignore important failures.

17. ACCESSIBILITY
Support:
VoiceOver
Dynamic Type
Reduce Motion
Accessibility labels
Appropriate touch target sizes
Sufficient color contrast
Do not rely only on color to communicate meaning.
18. PERFORMANCE
Performance priorities:
Fast launch
Smooth scrolling
Efficient image loading
Efficient API usage
Efficient video playback
Controlled memory usage
Minimal unnecessary UI recomputation
Do not perform premature optimization.
Measure or identify the actual bottleneck before making complex optimizations.

19. SECURITY
Never hard-code:
API secrets
Private keys
Passwords
Production tokens
Authentication credentials
Never commit secrets to source control.
Never log sensitive user information.

20. LOGGING
Use structured Apple logging instead of random production print statements.
Suggested categories:

network
player
database
authentication
ui
analytics

Never log:
passwords
access tokens
private user data
sensitive credentials
21. TESTING
Business logic should be testable without launching the UI.
Prioritize tests for:

UseCases
Repositories
ViewModels
Data mapping
Search
Watchlist
Viewing history
Playback progress
Error handling
Use mock dependencies where appropriate.
22. DEPENDENCIES
Prefer Apple's native frameworks when they are sufficient.
Do not add a third-party dependency simply because it is convenient.

Before adding a dependency:

Check whether Apple provides a suitable native solution.
Explain why the dependency is needed.
Check maintenance status.
Check licensing.
Consider its impact on build size and complexity.
23. FILE CREATION RULE
Before creating a new file:
Search for an existing equivalent.
Reuse it if possible.
If a new file is required, place it in the correct feature/module.
Give it a specific responsibility.
Avoid files named:
Utils.swift
Helpers.swift
Manager.swift
Common.swift
Misc.swift

unless their responsibility is clearly defined.
24. REFACTORING RULE
Refactor only when there is a clear reason.
Good reasons:

duplicated code
excessive coupling
poor testability
performance problem
unclear responsibility
architecture violation
Do not refactor the entire project simply because a different architecture looks cleaner.
25. AI WORKFLOW
For every task follow this process:
STEP 1 — UNDERSTAND
Inspect the project.
STEP 2 — PLAN
Identify:
files to modify
files to create
dependencies
possible risks
STEP 3 — IMPLEMENT
Make the smallest complete implementation.
STEP 4 — BUILD
Compile the project.
STEP 5 — TEST
Run relevant tests.
STEP 6 — REVIEW
Check:
duplication
architecture
performance
accessibility
error handling
STEP 7 — REPORT
Summarize:
What changed
Files created
Files modified
Tests performed
Remaining issues
Do not silently make unrelated changes.
26. ROADMAP ENFORCEMENT
ROADMAP.md defines the implementation order.
The AI must not skip ahead.

If a requested feature belongs to a future phase:

Explain that it belongs to a later phase.
Do not implement it automatically.
Ask for explicit permission if implementation is still desired.
27. DEFINITION OF DONE
A feature is complete only when:
It compiles.
The UI works.
Loading state works.
Empty state works.
Error state works where applicable.
Retry works where applicable.
Existing features remain functional.
No obvious duplication was introduced.
Architecture remains consistent.
Relevant tests pass.
28. MOST IMPORTANT PRINCIPLE
Build Flicker as a long-term product.
Prefer:

Simple
↓
Modular
↓
Testable
↓
Extensible

Avoid:
Quick Hack
↓
Duplicated Code
↓
Technical Debt
↓
Rewrite

When uncertain, inspect the existing project first and choose the smallest change that solves the current problem without damaging future extensibility.