import SwiftUI

/// Cinematic card representing a movie in the discovery grid.
public struct DiscoveryMovieCard: View {
    let movie: Movie
    let onTap: () -> Void
    
    public init(movie: Movie, onTap: @escaping () -> Void) {
        self.movie = movie
        self.onTap = onTap
    }
    
    public var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 6) {
                // Poster with Overlays
                ZStack(alignment: .topTrailing) {
                    FlickerPoster(
                        imageURL: movie.posterURL,
                        title: movie.title,
                        cornerRadius: FlickerRadius.medium,
                        showGradientOverlay: false
                    )
                    .aspectRatio(2/3, contentMode: .fit)
                    
                    // Top Left Badge: Coming Soon or Rating
                    VStack {
                        HStack {
                            if movie.isComingSoon {
                                Text("SOON")
                                    .font(.system(size: 9, weight: .black))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 3)
                                    .background(FlickerColors.brandPrimary)
                                    .clipShape(Capsule())
                            } else if movie.rating > 0 {
                                HStack(spacing: 3) {
                                    Image(systemName: "star.fill")
                                        .font(.system(size: 8))
                                        .foregroundColor(FlickerColors.brandSecondary)
                                    Text(String(format: "%.1f", movie.rating))
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(.white)
                                }
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2.5)
                                .background(Color.black.opacity(0.75))
                                .clipShape(Capsule())
                            }
                            
                            Spacer()
                            
                            // Country Flag / Code
                            if let country = movie.country, !country.isEmpty {
                                Text(countryCode(for: country))
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 2)
                                    .background(FlickerColors.surfaceCard.opacity(0.9))
                                    .clipShape(RoundedRectangle(cornerRadius: 3))
                            }
                        }
                        .padding(6)
                        
                        Spacer()
                    }
                }
                
                // Title and Meta Info
                VStack(alignment: .leading, spacing: 2) {
                    Text(movie.title)
                        .font(FlickerTypography.caption.weight(.bold))
                        .foregroundColor(FlickerColors.textPrimary)
                        .lineLimit(1)
                    
                    HStack(spacing: 4) {
                        Text(movie.releaseYear)
                            .font(.system(size: 11))
                            .foregroundColor(FlickerColors.textTertiary)
                        
                        if let genre = movie.primaryGenreName {
                            Text("•")
                                .font(.system(size: 8))
                                .foregroundColor(FlickerColors.textTertiary)
                            Text(genre)
                                .font(.system(size: 11))
                                .foregroundColor(FlickerColors.textSecondary)
                                .lineLimit(1)
                        }
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }
    
    private func countryCode(for country: String) -> String {
        switch country.lowercased() {
        case "united states", "usa", "us": return "US"
        case "united kingdom", "uk": return "UK"
        case "south korea", "korea": return "KR"
        case "japan": return "JP"
        case "vietnam": return "VN"
        case "france": return "FR"
        case "germany": return "DE"
        default: return String(country.prefix(2)).uppercased()
        }
    }
}
