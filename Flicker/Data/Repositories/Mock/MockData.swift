import Foundation

/// High quality cinematic mock data for Flicker development and testing.
public enum MockData {
    // Genres
    public static let sciFi = Genre(id: 878, name: "Sci-Fi")
    public static let action = Genre(id: 28, name: "Action")
    public static let drama = Genre(id: 18, name: "Drama")
    public static let adventure = Genre(id: 12, name: "Adventure")
    public static let thriller = Genre(id: 53, name: "Thriller")
    public static let crime = Genre(id: 80, name: "Crime")
    public static let animation = Genre(id: 16, name: "Animation")
    
    // Directors
    public static let nolan = Person(id: "d1", name: "Christopher Nolan", role: .director)
    public static let villeneuve = Person(id: "d2", name: "Denis Villeneuve", role: .director)
    
    // Cast
    public static let chalamet = Person(id: "c1", name: "Timothée Chalamet", role: .actor, characterName: "Paul Atreides")
    public static let zendaya = Person(id: "c2", name: "Zendaya", role: .actor, characterName: "Chani")
    public static let ferguson = Person(id: "c3", name: "Rebecca Ferguson", role: .actor, characterName: "Lady Jessica")
    
    public static let murphy = Person(id: "c4", name: "Cillian Murphy", role: .actor, characterName: "J. Robert Oppenheimer")
    public static let rdj = Person(id: "c5", name: "Robert Downey Jr.", role: .actor, characterName: "Lewis Strauss")
    public static let blunt = Person(id: "c6", name: "Emily Blunt", role: .actor, characterName: "Katherine Oppenheimer")
    
    public static let mcconaughey = Person(id: "c7", name: "Matthew McConaughey", role: .actor, characterName: "Joseph Cooper")
    public static let hathaway = Person(id: "c8", name: "Anne Hathaway", role: .actor, characterName: "Dr. Amelia Brand")
    
    public static let gosling = Person(id: "c9", name: "Ryan Gosling", role: .actor, characterName: "Officer K")
    public static let ford = Person(id: "c10", name: "Harrison Ford", role: .actor, characterName: "Rick Deckard")
    
    public static let dicaprio = Person(id: "c11", name: "Leonardo DiCaprio", role: .actor, characterName: "Dom Cobb")
    public static let bale = Person(id: "c12", name: "Christian Bale", role: .actor, characterName: "Bruce Wayne / Batman")
    public static let ledger = Person(id: "c13", name: "Heath Ledger", role: .actor, characterName: "Joker")
    
    // Movies
    public static let dunePartTwo = Movie(
        id: "m_dune2",
        title: "Dune: Part Two",
        overview: "Paul Atreides unites with Chani and the Fremen while seeking revenge against the conspirators who destroyed his family. Facing a choice between the love of his life and the fate of the universe, he endeavors to prevent a terrible future only he can foresee.",
        posterURL: URL(string: "https://image.tmdb.org/t/p/w500/1pdfLvkbY9ohJlCjQH2CZjjYVvJ.jpg"),
        backdropURL: URL(string: "https://image.tmdb.org/t/p/w1280/xOMo8BRK7PfcJv9JCnx7s5200SV.jpg"),
        rating: 8.6,
        voteCount: 4820,
        releaseYear: "2024",
        releaseDate: "2024-03-01",
        runtimeMinutes: 166,
        genres: [sciFi, adventure, drama],
        cast: [chalamet, zendaya, ferguson],
        directors: [villeneuve],
        isFeatured: true
    )
    
    public static let oppenheimer = Movie(
        id: "m_oppenheimer",
        title: "Oppenheimer",
        overview: "The story of J. Robert Oppenheimer's role in the development of the atomic bomb during World War II, examining the moral, scientific, and geopolitical ramifications of humanity's greatest weapon.",
        posterURL: URL(string: "https://image.tmdb.org/t/p/w500/8Gxv8gSFCU0XGDykEGv7zR1n2ua.jpg"),
        backdropURL: URL(string: "https://image.tmdb.org/t/p/w1280/fm6KqXpk3M2HVveHwCrBSSBaO0V.jpg"),
        rating: 8.9,
        voteCount: 9240,
        releaseYear: "2023",
        releaseDate: "2023-07-21",
        runtimeMinutes: 180,
        genres: [drama, thriller],
        cast: [murphy, rdj, blunt],
        directors: [nolan],
        isFeatured: false
    )
    
    public static let interstellar = Movie(
        id: "m_interstellar",
        title: "Interstellar",
        overview: "When Earth becomes uninhabitable in the future, a farmer and ex-NASA pilot, Joseph Cooper, is tasked to pilot a spacecraft, along with a team of researchers, to find a new planet for humans.",
        posterURL: URL(string: "https://image.tmdb.org/t/p/w500/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg"),
        backdropURL: URL(string: "https://image.tmdb.org/t/p/w1280/xJHokMbljvjADYdit5fK5VQsXEG.jpg"),
        rating: 8.7,
        voteCount: 34100,
        releaseYear: "2014",
        releaseDate: "2014-11-07",
        runtimeMinutes: 169,
        genres: [adventure, drama, sciFi],
        cast: [mcconaughey, hathaway],
        directors: [nolan],
        isFeatured: false
    )
    
    public static let bladeRunner2049 = Movie(
        id: "m_br2049",
        title: "Blade Runner 2049",
        overview: "Thirty years after the events of the first film, a new blade runner, LAPD Officer K, unearths a long-buried secret that has the potential to plunge what's left of society into chaos.",
        posterURL: URL(string: "https://image.tmdb.org/t/p/w500/gajva2L0rPYkEWjzgFlBXCAVBE5.jpg"),
        backdropURL: URL(string: "https://image.tmdb.org/t/p/w1280/sAtoMqDVhNDQBc3QJL3RF6hlxGq.jpg"),
        rating: 8.0,
        voteCount: 13500,
        releaseYear: "2017",
        releaseDate: "2017-10-06",
        runtimeMinutes: 164,
        genres: [sciFi, drama, thriller],
        cast: [gosling, ford],
        directors: [villeneuve],
        isFeatured: false
    )
    
    public static let inception = Movie(
        id: "m_inception",
        title: "Inception",
        overview: "Cobb, a skilled thief who commits corporate espionage by infiltrating the subconscious of his targets is offered a chance to regain his old life as payment for a task considered to be impossible: \"inception\".",
        posterURL: URL(string: "https://image.tmdb.org/t/p/w500/oYuLEt3zVCKq57qu2F8dT7NIa6f.jpg"),
        backdropURL: URL(string: "https://image.tmdb.org/t/p/w1280/8ZTVqvKDQ8emSGUEMjsS4yHAwrp.jpg"),
        rating: 8.8,
        voteCount: 36200,
        releaseYear: "2010",
        releaseDate: "2010-07-16",
        runtimeMinutes: 148,
        genres: [action, sciFi, adventure],
        cast: [dicaprio],
        directors: [nolan],
        isFeatured: false
    )
    
    public static let theDarkKnight = Movie(
        id: "m_dark_knight",
        title: "The Dark Knight",
        overview: "Batman raises the stakes in his war on crime. With the help of Lt. Jim Gordon and District Attorney Harvey Dent, Batman sets out to dismantle the remaining criminal organizations that plague the streets. The partnership proves to be effective, but they soon find themselves prey to a reign of chaos unleashed by a rising criminal mastermind known as the Joker.",
        posterURL: URL(string: "https://image.tmdb.org/t/p/w500/qJ2tW6WMUDux911r6m7haRef0WH.jpg"),
        backdropURL: URL(string: "https://image.tmdb.org/t/p/w1280/nMKdUUepR0i5zn0y1T4CsSB5chy.jpg"),
        rating: 9.0,
        voteCount: 32000,
        releaseYear: "2008",
        releaseDate: "2008-07-18",
        runtimeMinutes: 152,
        genres: [action, crime, drama],
        cast: [bale, ledger],
        directors: [nolan],
        isFeatured: false
    )
    
    public static let allMovies: [Movie] = [
        dunePartTwo,
        oppenheimer,
        interstellar,
        bladeRunner2049,
        inception,
        theDarkKnight
    ]
    
    public static let sampleHistory: [WatchHistoryItem] = [
        WatchHistoryItem(
            movieId: dunePartTwo.id,
            movie: dunePartTwo,
            positionSeconds: 5120, // ~1h 25m
            totalDurationSeconds: Double(166 * 60)
        ),
        WatchHistoryItem(
            movieId: interstellar.id,
            movie: interstellar,
            positionSeconds: 2800, // ~46m
            totalDurationSeconds: Double(169 * 60)
        )
    ]
}
