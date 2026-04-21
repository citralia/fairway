import SwiftUI
import SwiftData

// MARK: - History View

struct HistoryView: View {
    @StateObject private var viewModel = HistoryViewModel()
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.sessions.isEmpty {
                    emptyState
                } else {
                    sessionsList
                }
            }
            .navigationTitle("History")
            .searchable(text: $viewModel.searchText, prompt: "Search sessions")
            .onAppear {
                viewModel.setModelContext(modelContext)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "clock")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)

            Text("No Sessions Yet")
                .font(.headline)

            Text("Record your first swing to see your history here.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }

    private var sessionsList: some View {
        List {
            ForEach(viewModel.groupedSessions, id: \.0) { dateString, sessions in
                Section(dateString) {
                    ForEach(sessions) { session in
                        NavigationLink {
                            SessionDetailView(session: session)
                        } label: {
                            SessionRowView(session: session)
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            viewModel.deleteSession(sessions[index])
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

// MARK: - Session Row

struct SessionRowView: View {
    let session: SwingSession

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(session.sessionType.rawValue)
                    .font(.headline)

                Spacer()

                Text(session.club)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color(.systemGray5))
                    .clipShape(Capsule())
            }

            HStack(spacing: 12) {
                if !session.swings.isEmpty {
                    Label("\(session.swings.count) swings", systemImage: "figure.golf")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if let notes = session.coachingSummary.nilIfEmpty {
                    Text(notes)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Session Detail

struct SessionDetailView: View {
    let session: SwingSession

    var body: some View {
        List {
            Section("Session Info") {
                LabeledContent("Date", value: session.date.formatted(date: .abbreviated, time: .shortened))
                LabeledContent("Type", value: session.sessionType.rawValue)
                LabeledContent("Club", value: session.club)
            }

            if !session.swings.isEmpty {
                Section("Swings (\(session.swings.count))") {
                    ForEach(session.swings) { swing in
                        SwingRowView(swing: swing)
                    }
                }
            }

            if let summary = session.coachingSummary.nilIfEmpty {
                Section("Coaching Summary") {
                    Text(summary)
                        .font(.body)
                }
            }
        }
        .navigationTitle(session.sessionType.rawValue)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Swing Row

struct SwingRowView: View {
    let swing: Swing

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                if let metrics = swing.metrics {
                    HStack(spacing: 12) {
                        if metrics.clubHeadSpeed > 0 {
                            Label("\(Int(metrics.clubHeadSpeed)) mph", systemImage: "speedometer")
                        }
                        if metrics.tempoRatio > 0 {
                            Label(String(format: "%.2f:1", metrics.tempoRatio), systemImage: "metronome")
                        }
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                Spacer()

                if let insight = swing.coachingInsight.nilIfEmpty {
                    Image(systemName: "lightbulb.fill")
                        .foregroundStyle(.yellow)
                        .font(.caption)
                }
            }

            if let insight = swing.coachingInsight.nilIfEmpty {
                Text(insight)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            if let drill = swing.drillRecommended.nilIfEmpty {
                Text("Drill: \(drill)")
                    .font(.caption)
                    .foregroundStyle(.accentColor)
            }
        }
    }
}

// MARK: - String Extension

extension String {
    var nilIfEmpty: String? {
        isEmpty ? nil : self
    }
}

#Preview {
    HistoryView()
        .modelContainer(for: [SwingSession.self, Swing.self], inMemory: true)
}
