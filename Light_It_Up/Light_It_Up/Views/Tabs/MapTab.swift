import SwiftUI
import MapKit
import CoreLocation

// MARK: - Custom Annotation for Game Sessions
struct GameSessionAnnotation: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
    let session: GameSession
}

// MARK: - MapTab View
struct MapTab: View {
    @StateObject private var locationService = LocationService()
    @StateObject private var statsVM = StatsVM()
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    @State private var showPermissionAlert = false
    @State private var gameSessions: [GameSession] = []
    @State private var showSessionMarker = false
    @State private var selectedSession: GameSession?
    @State private var showSessionDetail = false
    @State private var annotations: [GameSessionAnnotation] = []
    
    var body: some View {
        NavigationView {
            ZStack {
                // Map with annotations
                Map(coordinateRegion: $region, showsUserLocation: true, annotationItems: annotations) { annotation in
                    MapAnnotation(coordinate: annotation.coordinate) {
                        // Custom annotation view
                        Button(action: {
                            selectedSession = annotation.session
                            showSessionDetail = true
                        }) {
                            VStack(spacing: 2) {
                                Image(systemName: annotation.session.gameMode.iconName)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(8)
                                    .background(annotation.session.gameMode.color)
                                    .clipShape(Circle())
                                    .shadow(radius: 4)
                                
                                Text("\(annotation.session.score)")
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.black.opacity(0.7))
                                    .cornerRadius(4)
                            }
                        }
                    }
                }
                .ignoresSafeArea()
                .onAppear {
                    locationService.requestPermission()
                    loadSessions()
                }
                .onChange(of: locationService.currentLocation) { newLocation in
                    if let location = newLocation {
                        withAnimation {
                            region.center = location.coordinate
                        }
                        // Add session marker at current location
                        addSessionMarker(at: location.coordinate)
                    }
                }
                
                // Error View
                if let error = locationService.errorMessage {
                    VStack(spacing: 16) {
                        Image(systemName: "location.slash.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.red)
                        
                        Text("Location Error")
                            .font(.headline)
                        
                        Text(error)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                        
                        HStack(spacing: 12) {
                            Button("Settings") {
                                if let url = URL(string: UIApplication.openSettingsURLString) {
                                    UIApplication.shared.open(url)
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            
                            Button("Retry") {
                                locationService.requestPermission()
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                    .padding(24)
                    .background(.regularMaterial)
                    .cornerRadius(16)
                    .padding()
                }
                
                // Session Detail Popup
                if let session = selectedSession, showSessionDetail {
                    VStack(spacing: 12) {
                        HStack {
                            Spacer()
                            Button(action: {
                                showSessionDetail = false
                                selectedSession = nil
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.gray)
                                    .font(.title2)
                            }
                        }
                        
                        VStack(spacing: 8) {
                            Image(systemName: session.gameMode.iconName)
                                .font(.system(size: 40))
                                .foregroundColor(session.gameMode.color)
                            
                            Text(session.gameMode.rawValue)
                                .font(.title2)
                                .bold()
                                .foregroundColor(.white)
                            
                            HStack(spacing: 30) {
                                VStack {
                                    Text("Score")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text("\(session.score)")
                                        .font(.title)
                                        .bold()
                                        .foregroundColor(.yellow)
                                }
                                
                                VStack {
                                    Text("Duration")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text("\(Int(session.duration))s")
                                        .font(.title)
                                        .bold()
                                        .foregroundColor(.cyan)
                                }
                                
                                VStack {
                                    Text("Date")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text(session.formattedDate)
                                        .font(.subheadline)
                                        .bold()
                                        .foregroundColor(.white)
                                }
                            }
                            
                            if session.isHighScore {
                                Text("🏆 High Score!")
                                    .font(.headline)
                                    .foregroundColor(.yellow)
                                    .padding(.top, 4)
                            }
                        }
                        .padding()
                    }
                    .padding(20)
                    .background(.ultraThinMaterial)
                    .cornerRadius(20)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    )
                    .padding(.horizontal, 20)
                    .shadow(radius: 20)
                }
                
                // Floating button to show sessions list
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        VStack(spacing: 12) {
                            // Show sessions list button
                            Button(action: {
                                loadSessions()
                                showSessionMarker.toggle()
                            }) {
                                Image(systemName: "list.bullet")
                                    .font(.title2)
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(Color.blue)
                                    .clipShape(Circle())
                                    .shadow(radius: 4)
                            }
                            
                            // Add test session button (for demo purposes)
                            Button(action: {
                                addTestSession()
                            }) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(Color.green)
                                    .clipShape(Circle())
                                    .shadow(radius: 4)
                            }
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 20)
                    }
                }
            }
            .navigationTitle("Map")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        if let location = locationService.currentLocation {
                            withAnimation {
                                region.center = location.coordinate
                                region.span = MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                            }
                        } else {
                            locationService.requestPermission()
                        }
                    } label: {
                        Image(systemName: "location.fill")
                    }
                }
            }
            .sheet(isPresented: $showSessionMarker) {
                SessionListView(sessions: gameSessions)
            }
            // Listen for stats changes using notification or manual refresh
            .onReceive(NotificationCenter.default.publisher(for: Notification.Name("SessionsUpdated"))) { _ in
                loadSessions()
            }
        }
    }
    
    // MARK: - Load Sessions
    private func loadSessions() {
        statsVM.loadAllData()
        gameSessions = statsVM.recentSessions
        updateAnnotations()
    }
    
    // MARK: - Update Annotations
    private func updateAnnotations() {
        // Create annotations for recent sessions
        // In a real app, you'd store coordinates with each session
        // For demo, we'll use the current location if available
        if let location = locationService.currentLocation {
            annotations = gameSessions.prefix(5).enumerated().map { index, session in
                // Offset each annotation slightly so they don't overlap
                let offset = Double(index) * 0.0005
                let coordinate = CLLocationCoordinate2D(
                    latitude: location.coordinate.latitude + offset,
                    longitude: location.coordinate.longitude + offset
                )
                return GameSessionAnnotation(coordinate: coordinate, session: session)
            }
        }
    }
    
    // MARK: - Add Session Marker
    private func addSessionMarker(at coordinate: CLLocationCoordinate2D) {
        // Only add if we have sessions
        guard !gameSessions.isEmpty else { return }
        
        // Update annotations with current location
        annotations = gameSessions.prefix(5).enumerated().map { index, session in
            let offset = Double(index) * 0.0005
            let coord = CLLocationCoordinate2D(
                latitude: coordinate.latitude + offset,
                longitude: coordinate.longitude + offset
            )
            return GameSessionAnnotation(coordinate: coord, session: session)
        }
    }
    
    // MARK: - Add Test Session (for demo)
    private func addTestSession() {
        let randomGame = GameMode.allCases.randomElement() ?? .tapFrenzy
        let randomScore = Int.random(in: 10...50)
        let session = GameSession(
            gameMode: randomGame,
            score: randomScore,
            duration: Double.random(in: 10...30),
            date: Date(),
            isHighScore: randomScore > 30
        )
        statsVM.saveSession(session)
        loadSessions()
        
        // Post notification to refresh
        NotificationCenter.default.post(name: Notification.Name("SessionsUpdated"), object: nil)
        
        // Haptic feedback
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
    }
}

// MARK: - Session List View
struct SessionListView: View {
    let sessions: [GameSession]
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    colors: [
                        Color(red: 0.03, green: 0.03, blue: 0.15),
                        Color(red: 0.06, green: 0.02, blue: 0.20)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack {
                    if sessions.isEmpty {
                        VStack(spacing: 20) {
                            Image(systemName: "gamecontroller.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.gray)
                            Text("No Game Sessions")
                                .font(.headline)
                                .foregroundColor(.white)
                            Text("Play some games to see your sessions here!")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    } else {
                        List {
                            ForEach(sessions) { session in
                                SessionRow(session: session)
                                    .listRowBackground(Color.clear)
                            }
                        }
                        .listStyle(.plain)
                        .background(Color.clear)
                    }
                }
                .padding(.top, 20)
            }
            .navigationTitle("Game Sessions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Session Row
struct SessionRow: View {
    let session: GameSession
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(session.gameMode.color.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: session.gameMode.iconName)
                    .font(.system(size: 22))
                    .foregroundColor(session.gameMode.color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(session.gameMode.rawValue)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    if session.isHighScore {
                        Text("🏆")
                            .font(.caption)
                    }
                }
                
                Text(session.formattedDate)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(session.score)")
                    .font(.title2)
                    .bold()
                    .foregroundColor(.yellow)
                
                Text("\(Int(session.duration))s")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.05), lineWidth: 1)
                )
        )
    }
}
