//
//  MapSessionView.swift
//  TapFrenzy
//
//  Shows a MapKit map with a pin for every saved game session.
//  Tap a pin to see the game name, score, date and duration.
//
//  Requires: MapKit + CoreLocation (add to Info.plist:
//    NSLocationWhenInUseUsageDescription)
//

import SwiftUI
import MapKit

// MARK: - Map Session View
struct MapSessionView: View {

    @ObservedObject private var store = SessionStore.shared
    @State private var selectedSession: GameSession? = nil
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 20.0, longitude: 0.0),
        span: MKCoordinateSpan(latitudeDelta: 60, longitudeDelta: 60)
    )
    @State private var mapAppeared = false

    private let games = ["Tap Frenzy", "Grid Flash", "Quiz Brain"]
    private let accentColors: [Color] = [
        Color(red: 0.1, green: 0.55, blue: 1.0),
        Color(red: 0.0, green: 0.75, blue: 0.85),
        Color(red: 0.6, green: 0.2,  blue: 1.0)
    ]

    var body: some View {
        ZStack(alignment: .bottom) {

            // ── Map ───────────────────────────────────────────────────
            Map(coordinateRegion: $region, annotationItems: store.sessions) { session in
                MapAnnotation(coordinate: session.coordinate) {
                    SessionPin(
                        session: session,
                        accentColor: pinColor(for: session.game),
                        isSelected: selectedSession?.id == session.id
                    ) {
                        withAnimation(.spring(response: 0.3)) {
                            if selectedSession?.id == session.id {
                                selectedSession = nil
                            } else {
                                selectedSession = session
                                region = MKCoordinateRegion(
                                    center: session.coordinate,
                                    span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                                )
                            }
                        }
                    }
                }
            }
            .ignoresSafeArea()
            .onTapGesture {
                withAnimation { selectedSession = nil }
            }

            // ── Overlay: empty state ──────────────────────────────────
            if store.sessions.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "mappin.slash")
                        .font(.system(size: 36))
                        .foregroundColor(.white.opacity(0.45))
                    Text("No sessions recorded yet")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(.white.opacity(0.6))
                    Text("Play a game to drop your first pin!")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.35))
                }
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(.ultraThinMaterial)
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.1), lineWidth: 1))
                )
                .padding(.bottom, 60)
            }

            // ── Session detail card (appears on pin tap) ──────────────
            if let session = selectedSession {
                SessionDetailCard(
                    session: session,
                    accentColor: pinColor(for: session.game),
                    onClose: { withAnimation { selectedSession = nil } }
                )
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            // ── Legend ────────────────────────────────────────────────
            if selectedSession == nil {
                legendBar
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                    .transition(.opacity)
            }
        }
        .onAppear {
            guard !mapAppeared else { return }
            mapAppeared = true
            zoomToLatestPin()
        }
        .onChange(of: store.sessions.count) { _, _ in
            // Auto-zoom whenever a new session is saved
            withAnimation(.easeInOut(duration: 0.6)) {
                zoomToLatestPin()
            }
        }
    }

    // MARK: - Legend bar
    var legendBar: some View {
        HStack(spacing: 16) {
            ForEach(Array(games.enumerated()), id: \.offset) { i, game in
                HStack(spacing: 5) {
                    Circle()
                        .fill(accentColors[i])
                        .frame(width: 8, height: 8)
                    Text(game)
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            Spacer()
            Text("\(store.sessions.count) pins")
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundColor(.white.opacity(0.35))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.1), lineWidth: 1))
        )
    }

    // Zoom tightly to the most recent session pin
    func zoomToLatestPin() {
        guard let latest = store.sessions.first else { return }
        withAnimation(.easeInOut(duration: 0.7)) {
            region = MKCoordinateRegion(
                center: latest.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.012, longitudeDelta: 0.012)
            )
        }
        // Briefly highlight the latest pin
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            withAnimation(.spring(response: 0.4)) {
                selectedSession = store.sessions.first
            }
        }
    }

    func pinColor(for game: String) -> Color {
        let i = games.firstIndex(of: game) ?? 0
        return accentColors[min(i, accentColors.count - 1)]
    }
}

// MARK: - Session Pin
struct SessionPin: View {
    let session: GameSession
    let accentColor: Color
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(accentColor)
                        .frame(width: isSelected ? 40 : 30, height: isSelected ? 40 : 30)
                        .shadow(color: accentColor.opacity(0.6), radius: isSelected ? 10 : 5)

                    Text("\(session.score)")
                        .font(.system(size: isSelected ? 12 : 9, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .padding(.horizontal, 2)
                }

                // Pin tail
                Triangle()
                    .fill(accentColor)
                    .frame(width: 10, height: 7)
            }
        }
        .animation(.spring(response: 0.25), value: isSelected)
    }
}

// MARK: - Triangle Shape (pin tail)
struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.closeSubpath()
        return p
    }
}

// MARK: - Session Detail Card
struct SessionDetailCard: View {
    let session: GameSession
    let accentColor: Color
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            // Top row
            HStack {
                HStack(spacing: 8) {
                    Circle()
                        .fill(accentColor)
                        .frame(width: 10, height: 10)
                    Text(session.game)
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                }
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white.opacity(0.35))
                }
            }
            .padding(.bottom, 14)

            // Stats
            HStack(spacing: 0) {
                detailStat(label: "Score", value: "\(session.score)", color: accentColor)
                Divider().background(Color.white.opacity(0.1)).padding(.vertical, 4)
                detailStat(label: "Duration", value: session.formattedDuration, color: .cyan)
                Divider().background(Color.white.opacity(0.1)).padding(.vertical, 4)
                detailStat(label: "Date", value: shortDate(session.date), color: .white.opacity(0.6))
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(accentColor.opacity(0.35), lineWidth: 1.2)
                )
                .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
        )
    }

    func detailStat(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 17, weight: .black, design: .rounded))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundColor(.white.opacity(0.32))
        }
        .frame(maxWidth: .infinity)
    }

    func shortDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f.string(from: date)
    }
}

#Preview {
    MapSessionView()
}
