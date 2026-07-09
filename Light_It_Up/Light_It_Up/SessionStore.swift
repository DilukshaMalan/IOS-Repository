//
//  SessionStore.swift
//  TapFrenzy
//
//  Shared singleton that saves & loads game sessions.
//  Each session records: game name, score, date, duration, lat/lng.
//  Persisted as JSON in UserDefaults.
//

import Foundation
import CoreLocation
internal import Combine

// MARK: - Game Session Model
struct GameSession: Codable, Identifiable {
    let id: UUID
    let game: String          // "Tap Frenzy" | "Grid Flash" | "Quiz Brain"
    let score: Int
    let date: Date
    let durationSeconds: Int
    let latitude: Double
    let longitude: Double

    init(game: String, score: Int, durationSeconds: Int, coordinate: CLLocationCoordinate2D) {
        self.id              = UUID()
        self.game            = game
        self.score           = score
        self.date            = Date()
        self.durationSeconds = durationSeconds
        self.latitude        = coordinate.latitude
        self.longitude       = coordinate.longitude
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var formattedDate: String {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f.string(from: date)
    }

    var formattedDuration: String {
        durationSeconds < 60
            ? "\(durationSeconds)s"
            : "\(durationSeconds / 60)m \(durationSeconds % 60)s"
    }
}

// MARK: - Session Store
final class SessionStore: ObservableObject {

    static let shared = SessionStore()

    @Published private(set) var sessions: [GameSession] = []

    private let key = "gameSessionsV1"
    private let locationManager = CLLocationManager()
    private(set) var lastCoordinate: CLLocationCoordinate2D = CLLocationCoordinate2D(latitude: 0, longitude: 0)

    private init() {
        load()
        setupLocation()
    }

    // MARK: - Public API

    /// Call this when a game ends. Saves session with current GPS location.
    func saveSession(game: String, score: Int, durationSeconds: Int) {
        let coord = lastCoordinate
        let session = GameSession(
            game: game,
            score: score,
            durationSeconds: durationSeconds,
            coordinate: coord
        )
        sessions.insert(session, at: 0)   // newest first
        persist()
    }

    /// Delete all sessions
    func resetAll() {
        sessions = []
        persist()
    }

    // MARK: - Stats Helpers

    var recentSessions: [GameSession] { Array(sessions.prefix(10)) }

    func bestScore(for game: String) -> Int {
        sessions.filter { $0.game == game }.map(\.score).max() ?? 0
    }

    func totalPlays(for game: String) -> Int {
        sessions.filter { $0.game == game }.count
    }

    func totalDuration(for game: String) -> Int {
        sessions.filter { $0.game == game }.reduce(0) { $0 + $1.durationSeconds }
    }

    var allGames: [String] { ["Tap Frenzy", "Grid Flash", "Quiz Brain"] }

    // MARK: - Persistence

    private func persist() {
        guard let data = try? JSONEncoder().encode(sessions) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([GameSession].self, from: data)
        else { return }
        sessions = decoded
    }

    // MARK: - Location

    private func setupLocation() {
        locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
        // Poll location via delegate
        LocationDelegate.shared.onUpdate = { [weak self] coord in
            self?.lastCoordinate = coord
        }
        locationManager.delegate = LocationDelegate.shared
    }
}

// MARK: - Location Delegate (small helper class)
final class LocationDelegate: NSObject, CLLocationManagerDelegate {
    static let shared = LocationDelegate()
    var onUpdate: ((CLLocationCoordinate2D) -> Void)?

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let coord = locations.last?.coordinate {
            onUpdate?(coord)
        }
    }
}
