import SwiftUI
import SwiftData
import Combine

// MARK: - History View Model

@MainActor
final class HistoryViewModel: ObservableObject {

    @Published var sessions: [SwingSession] = []
    @Published var selectedSession: SwingSession?
    @Published var isLoading = false
    @Published var searchText = ""

    private var modelContext: ModelContext?

    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
        fetchSessions()
    }

    func fetchSessions() {
        guard let context = modelContext else { return }

        isLoading = true

        let descriptor = FetchDescriptor<SwingSession>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )

        do {
            sessions = try context.fetch(descriptor)
        } catch {
            print("Failed to fetch sessions: \(error)")
        }

        isLoading = false
    }

    func deleteSession(_ session: SwingSession) {
        guard let context = modelContext else { return }
        context.delete(session)
        try? context.save()
        fetchSessions()
    }

    var filteredSessions: [SwingSession] {
        if searchText.isEmpty {
            return sessions
        }
        return sessions.filter {
            $0.club.localizedCaseInsensitiveContains(searchText) ||
            $0.sessionType.rawValue.localizedCaseInsensitiveContains(searchText)
        }
    }

    var groupedSessions: [(String, [SwingSession])] {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none

        let grouped = Dictionary(grouping: filteredSessions) { session in
            formatter.string(from: session.date)
        }

        return grouped.sorted { $0.key > $1.key }
    }
}

// MARK: - Practice View Model

@MainActor
final class PracticeViewModel: ObservableObject {

    @Published var todaysDrills: [Drill] = []
    @Published var allDrills: [Drill] = []
    @Published var selectedCategory: Drill.DrillCategory?
    @Published var selectedDrill: Drill?
    @Published var currentPlan: PracticePlan?
    @Published var weeklyProgress: Double = 0
    @Published var isLoading = false

    private var modelContext: ModelContext?

    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
        fetchDrills()
        fetchCurrentPlan()
    }

    func fetchDrills() {
        guard let context = modelContext else { return }

        let descriptor = FetchDescriptor<Drill>(
            sortBy: [SortDescriptor(\.name)]
        )

        do {
            allDrills = try context.fetch(descriptor)

            if allDrills.isEmpty {
                seedDrills()
                allDrills = try context.fetch(descriptor)
            }

            // Select today's drills (first 3)
            todaysDrills = Array(allDrills.prefix(3))
        } catch {
            print("Failed to fetch drills: \(error)")
        }
    }

    func fetchCurrentPlan() {
        guard let context = modelContext else { return }

        let descriptor = FetchDescriptor<PracticePlan>(
            predicate: #Predicate { !$0.isCompleted },
            sortBy: [SortDescriptor(\.weekStartDate, order: .reverse)]
        )

        do {
            let plans = try context.fetch(descriptor)
            currentPlan = plans.first
        } catch {
            print("Failed to fetch plan: \(error)")
        }
    }

    private func seedDrills() {
        guard let context = modelContext else { return }

        let drills = DrillLibrary.coreDrills
        for drill in drills {
            context.insert(drill)
        }
        try? context.save()
    }

    var drillsByCategory: [(Drill.DrillCategory, [Drill])] {
        let filtered = selectedCategory == nil
            ? allDrills
            : allDrills.filter { $0.category == selectedCategory }

        let grouped = Dictionary(grouping: filtered) { $0.category }
        return Drill.DrillCategory.allCases.compactMap { category in
            guard let drills = grouped[category], !drills.isEmpty else { return nil }
            return (category, drills)
        }
    }
}

// MARK: - Course View Model

@MainActor
final class CourseViewModel: ObservableObject {

    @Published var currentRound: Round?
    @Published var holeScores: [Int: HoleScore] = [:]
    @Published var currentHole: Int = 1
    @Published var isRoundActive = false
    @Published var courseName = ""
    @Published var totalScore: Int = 0
    @Published var fairwaysHit: Int = 0
    @Published var greensInRegulation: Int = 0
    @Published var totalPutts: Int = 0

    @Published var userLocation: (lat: Double, lon: Double)?
    @Published var nearbyCourses: [SavedLocation] = []

    private var modelContext: ModelContext?

    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }

    func startNewRound(courseName: String) {
        guard let context = modelContext else { return }

        let round = Round(
            courseName: courseName,
            coursePar: 72,
            holeScores: []
        )

        context.insert(round)
        currentRound = round
        isRoundActive = true
        courseName = courseName
        currentHole = 1
        holeScores = [:]
        totalScore = 0
    }

    func logHoleScore(hole: Int, par: Int, score: Int, putts: Int, fir: Bool, gir: Bool, club: String?) {
        let holeScore = HoleScore(
            holeNumber: hole,
            par: par,
            score: score,
            putts: putts,
            fairwayHit: fir,
            greenInRegulation: gir,
            clubUsedOffTee: club
        )

        holeScores[hole] = holeScore

        // Recalculate totals
        totalScore = holeScores.values.reduce(0) { $0 + $1.score }
        fairwaysHit = holeScores.values.filter(\.fairwayHit).count
        greensInRegulation = holeScores.values.filter(\.greenInRegulation).count
        totalPutts = holeScores.values.reduce(0) { $0 + $1.putts }

        if let round = currentRound {
            round.holeScores = Array(holeScores.values)
            round.totalScore = totalScore
            round.fairwaysHit = fairwaysHit
            round.greensInRegulation = greensInRegulation
            round.totalPutts = totalPutts
            try? modelContext?.save()
        }
    }

    func endRound() {
        isRoundActive = false
        currentRound = nil
    }

    func scoreToPar(for hole: Int) -> Int? {
        holeScores[hole]?.scoreToPar
    }

    var scoreToParTotal: Int {
        totalScore - (currentRound?.coursePar ?? 72)
    }
}

// MARK: - Progress View Model

@MainActor
final class ProgressViewModel: ObservableObject {

    @Published var averageSpeed: Double = 0
    @Published var speedTrend: [Double] = []
    @Published var recentSessions: [SwingSession] = []
    @Published var handicapEstimate: Double = 0
    @Published var fairwaysHitPercent: Double = 0
    @Published var girPercent: Double = 0
    @Published var puttsPerHole: Double = 0
    @Published var isLoading = false

    private var modelContext: ModelContext?

    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
        refresh()
    }

    func refresh() {
        fetchRecentData()
        calculateStats()
    }

    private func fetchRecentData() {
        guard let context = modelContext else { return }

        let descriptor = FetchDescriptor<SwingSession>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )

        do {
            let sessions = try context.fetch(descriptor)
            recentSessions = Array(sessions.prefix(30))
        } catch {
            print("Failed to fetch sessions: \(error)")
        }
    }

    private func calculateStats() {
        // Calculate average club head speed
        var speeds: [Double] = []
        for session in recentSessions {
            for swing in session.swings {
                if let metrics = swing.metrics, metrics.clubHeadSpeed > 0 {
                    speeds.append(metrics.clubHeadSpeed)
                }
            }
        }

        if !speeds.isEmpty {
            averageSpeed = speeds.reduce(0, +) / Double(speeds.count)
            speedTrend = speeds
        }

        // Calculate handicap estimate (simplified)
        // Based on: driving accuracy, GIR, putts per hole
        if let context = modelContext {
            let roundDescriptor = FetchDescriptor<Round>(
                sortBy: [SortDescriptor(\.date, order: .reverse)]
            )

            if let rounds = try? context.fetch(roundDescriptor), !rounds.isEmpty {
                let avgFir = Double(rounds.reduce(0) { $0 + $1.fairwaysHit }) / Double(max(1, rounds.reduce(0) { $0 + $1.fairwaysTotal }))
                let avgGir = Double(rounds.reduce(0) { $0 + $1.greensInRegulation }) / Double(max(1, rounds.count * 18))
                let avgPutts = Double(rounds.reduce(0) { $0 + $1.totalPutts }) / Double(max(1, rounds.count * 18))

                fairwaysHitPercent = avgFir * 100
                girPercent = avgGir * 100
                puttsPerHole = avgPutts

                // Simplified handicap formula
                // Not official, but gives a rough estimate
                handicapEstimate = max(0, 100 - (avgFir * 100) - (avgGir * 80) + (avgPutts * 5))
                handicapEstimate = min(54, handicapEstimate)
            }
        }
    }
}
