import SwiftUI
import SwiftData
import Charts

// MARK: - Progress View

struct ProgressView: View {
    @StateObject private var viewModel = ProgressViewModel()
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Speed section
                    speedSection

                    // Skill breakdown
                    skillBreakdownSection

                    // Recent sessions
                    recentSessionsSection
                }
                .padding()
            }
            .navigationTitle("Progress")
            .onAppear {
                viewModel.setModelContext(modelContext)
            }
            .refreshable {
                viewModel.refresh()
            }
        }
    }

    // MARK: - Speed Section

    private var speedSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Club Head Speed")
                .font(.headline)

            if viewModel.speedTrend.isEmpty {
                emptyStateCard(icon: "speedometer", message: "No speed data yet. Record swings to track your progress.")
            } else {
                VStack(spacing: 16) {
                    HStack(alignment: .lastTextBaseline) {
                        Text("\(Int(viewModel.averageSpeed))")
                            .font(.system(size: 56, weight: .bold, design: .rounded))
                        Text("mph")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }

                    if viewModel.speedTrend.count > 1 {
                        Chart {
                            ForEach(Array(viewModel.speedTrend.enumerated()), id: \.offset) { index, speed in
                                LineMark(
                                    x: .value("Session", index),
                                    y: .value("Speed", speed)
                                )
                                .foregroundStyle(Color.accentColor)

                                AreaMark(
                                    x: .value("Session", index),
                                    y: .value("Speed", speed)
                                )
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [Color.accentColor.opacity(0.3), .clear],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                            }
                        }
                        .chartYScale(domain: .automatic(includesZero: false))
                        .frame(height: 120)
                        .chartXAxis(.hidden)

                        HStack {
                            Text("\(viewModel.speedTrend.count) sessions tracked")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Spacer()

                            if viewModel.speedTrend.count >= 2 {
                                let change = viewModel.speedTrend.last! - viewModel.speedTrend.first!
                                HStack(spacing: 2) {
                                    Image(systemName: change >= 0 ? "arrow.up" : "arrow.down")
                                    Text("\(Int(abs(change))) mph")
                                }
                                .font(.caption)
                                .foregroundStyle(change >= 0 ? .green : .red)
                            }
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    // MARK: - Skill Breakdown

    private var skillBreakdownSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Skill Breakdown")
                .font(.headline)

            if viewModel.recentSessions.isEmpty && viewModel.girPercent == 0 {
                emptyStateCard(icon: "chart.pie", message: "Play rounds and record swings to see your skill breakdown.")
            } else {
                VStack(spacing: 16) {
                    // Radar chart placeholder
                    skillRadarChart

                    // Stat bars
                    VStack(spacing: 12) {
                        statBar(label: "Fairways Hit", value: viewModel.fairwaysHitPercent, icon: "flag.fill")
                        statBar(label: "Greens in Reg", value: viewModel.girPercent, icon: "circle.fill")
                        statBar(label: "Avg Putts/Hole", value: viewModel.puttsPerHole * 10, icon: "pencil", showLowerBetter: true)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private var skillRadarChart: some View {
        VStack(spacing: 8) {
            if #available(iOS 17.0, *) {
                Chart {
                    let categories = ["Distance", "Accuracy", "Short Game", "Putting", "Consistency"]
                    let values = [
                        min(100, (viewModel.averageSpeed / 113) * 100),
                        viewModel.fairwaysHitPercent,
                        max(0, 100 - (viewModel.puttsPerHole * 20)),
                        max(0, 100 - (viewModel.puttsPerHole * 15)),
                        75 // Placeholder
                    ]

                    ForEach(Array(categories.enumerated()), id: \.offset) { index, category in
                        SectorMark(
                            angle: .value("Category", values[index]),
                            innerRadius: .ratio(0.5),
                            angularInset: 2
                        )
                        .foregroundStyle(by: .value("Category", category))
                        .cornerRadius(4)
                    }
                }
                .chartLegend(.hidden)
                .frame(height: 180)
            } else {
                // Fallback for iOS 16
                Text("Upgrade to iOS 17 for radar chart")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func statBar(label: String, value: Double, icon: String, showLowerBetter: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: icon)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(label)
                    .font(.caption)
                Spacer()
                Text(showLowerBetter ? String(format: "%.1f", value / 10) : String(format: "%.0f%%", value))
                    .font(.caption)
                    .fontWeight(.medium)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(.systemGray4))
                        .frame(height: 4)

                    RoundedRectangle(cornerRadius: 2)
                        .fill(showLowerBetter ? Color.green : Color.accentColor)
                        .frame(width: geo.size.width * min(1, value / 100), height: 4)
                }
            }
            .frame(height: 4)
        }
    }

    // MARK: - Recent Sessions

    private var recentSessionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Sessions")
                    .font(.headline)
                Spacer()
                NavigationLink("See All") {
                    HistoryView()
                }
                .font(.caption)
            }

            if viewModel.recentSessions.isEmpty {
                emptyStateCard(icon: "clock", message: "No sessions recorded yet.")
            } else {
                VStack(spacing: 8) {
                    ForEach(Array(viewModel.recentSessions.prefix(5))) { session in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(session.sessionType.rawValue)
                                    .font(.subheadline)
                                    .fontWeight(.medium)

                                Text(session.date.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            if !session.swings.isEmpty {
                                Text("\(session.swings.count) swings")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    // MARK: - Empty State

    private func emptyStateCard(icon: String, message: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.secondary)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    ProgressView()
        .modelContainer(for: [SwingSession.self, Swing.self, Round.self], inMemory: true)
}
