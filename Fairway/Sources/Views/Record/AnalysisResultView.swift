import SwiftUI
import AVKit

// MARK: - Analysis Result View

struct AnalysisResultView: View {
    let result: RecordViewModel.AnalysisState
    let club: String
    let onDismiss: () -> Void

    @State private var selectedTab = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Video playback
                    if let url = result.videoURL {
                        videoPlayer(url: url)
                    }

                    // Quality indicator
                    qualityBadge

                    // Coaching insight
                    coachingInsight

                    // Metrics grid
                    metricsGrid

                    // Ball tracking results
                    if let ballResult = result.ballTrackingResult {
                        ballTrackingSection(ballResult)
                    }

                    // Issues if any
                    if !result.issues.isEmpty {
                        issuesSection
                    }
                }
                .padding()
            }
            .navigationTitle("Analysis")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        onDismiss()
                    }
                }
            }
        }
    }

    // MARK: - Video Player

    private func videoPlayer(url: URL) -> some View {
        VideoPlayer(player: AVPlayer(url: url))
            .frame(height: 220)
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Quality Badge

    private var qualityBadge: some View {
        HStack {
            Image(systemName: qualityIcon)
                .foregroundStyle(qualityColor)

            Text("Analysis quality: \(result.quality.rawValue)")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Spacer()

            Text("\(club)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var qualityIcon: String {
        switch result.quality {
        case .excellent: return "checkmark.seal.fill"
        case .good: return "checkmark.seal"
        case .fair: return "exclamationmark.triangle"
        case .poor: return "xmark.seal"
        }
    }

    private var qualityColor: Color {
        switch result.quality {
        case .excellent: return .green
        case .good: return .blue
        case .fair: return .orange
        case .poor: return .red
        }
    }

    // MARK: - Coaching Insight

    private var coachingInsight: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundStyle(.yellow")
                Text("Coaching Insight")
                    .font(.headline)
                Spacer()
            }

            Text(result.insight.finding)
                .font(.body)
                .fontWeight(.medium)

            if result.insight.severity != .none {
                Text(result.insight.rootCause)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 2)

                Divider()

                if let drillName = result.insight.drillName {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Drill: \(drillName)")
                            .font(.subheadline)
                            .fontWeight(.semibold)

                        if let instruction = result.insight.drillInstruction {
                            Text(instruction)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        if let metric = result.insight.successMetric {
                            HStack(spacing: 4) {
                                Image(systemName: "target")
                                Text("Success metric: \(metric)")
                            }
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }
                    }
                    .padding()
                    .background(Color.accentColor.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Metrics Grid

    private var metricsGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Swing Metrics")
                .font(.headline)

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                MetricCard(title: "Club Speed", value: "\(Int(result.metrics.clubHeadSpeed))", unit: "mph", icon: "speedometer")
                MetricCard(title: "Tempo", value: String(format: "%.2f", result.metrics.tempoRatio), unit: ":1", icon: "metronome")
                MetricCard(title: "Hip Rotation", value: "\(Int(result.metrics.hipRotationTop))", unit: "°", icon: "figure.walk")
                MetricCard(title: "X-Factor", value: "\(Int(result.metrics.xFactor))", unit: "°", icon: "arrow.up.left.and.arrow.down.right")
                MetricCard(title: "Swing Plane", value: "\(Int(result.metrics.swingPlaneAngle))", unit: "°", icon: "angle")
                MetricCard(title: "Weight Transfer", value: "\(Int(result.metrics.weightTransferImpact))", unit: "%", icon: "scalemass")
            }
        }
    }

    // MARK: - Ball Tracking Section

    private func ballTrackingSection(_ ballResult: BallTrackingService.TrackingResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ball Tracking")
                .font(.headline)

            HStack(spacing: 16) {
                MetricCard(title: "Carry", value: "\(Int(ballResult.estimatedCarry))", unit: "yds", icon: "circle")
                MetricCard(title: "Total", value: "\(Int(ballResult.estimatedTotal))", unit: "yds", icon: "circle.fill")
            }

            HStack {
                Text("Flight shape:")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("—")
                    .font(.caption)
                Spacer()
                Text("Trajectory quality: \(ballResult.trajectoryQuality.rawValue)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Issues Section

    private var issuesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                Text("Notes")
                    .font(.headline)
            }

            ForEach(result.issues, id: \.self) { issue in
                Text("• \(issue)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Metric Card

struct MetricCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                Text(unit)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

#Preview {
    AnalysisResultView(
        result: RecordViewModel.AnalysisState(
            metrics: SwingMetrics(
                clubHeadSpeed: 102,
                tempoRatio: 1.35,
                hipRotationTop: 42,
                xFactor: 32,
                swingPlaneAngle: 48
            ),
            insight: CoachingInsight(
                priority: 1,
                severity: .medium,
                finding: "Your hip rotation at the top of your backswing is 15° below tour average.",
                rootCause: "Less hip rotation means less X-factor stretch, costing you distance.",
                drillName: "Hip Turn to the Wall",
                drillInstruction: "Stand 6 inches from a wall. Turn your right hip toward it without touching. Hold 2 seconds. 10 reps.",
                successMetric: "Hip rotation reaching 45°+"
            ),
            quality: .good,
            issues: [],
            videoURL: nil,
            ballTrackingResult: nil
        ),
        club: "Driver",
        onDismiss: {}
    )
}
