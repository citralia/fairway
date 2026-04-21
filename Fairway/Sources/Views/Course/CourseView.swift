import SwiftUI
import SwiftData
import CoreLocation

// MARK: - Course View

struct CourseView: View {
    @StateObject private var viewModel = CourseViewModel()
    @Environment(\.modelContext) private var modelContext
    @State private var showNewRoundSheet = false
    @State private var courseNameInput = ""

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isRoundActive {
                    activeRoundView
                } else {
                    courseStartView
                }
            }
            .navigationTitle("Course")
            .onAppear {
                viewModel.setModelContext(modelContext)
            }
            .sheet(isPresented: $showNewRoundSheet) {
                newRoundSheet
            }
        }
    }

    // MARK: - Course Start View

    private var courseStartView: some View {
        VStack(spacing: 24) {
            VStack(spacing: 12) {
                Image(systemName: "mappin.and.ellipse")
                    .font(.system(size: 48))
                    .foregroundStyle(.secondary)

                Text("Ready to Play?")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Start a round to track your score, fairways, and more.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 60)

            Spacer()

            Button {
                showNewRoundSheet = true
            } label: {
                Label("Start New Round", systemImage: "flag.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }

    // MARK: - Active Round View

    private var activeRoundView: some View {
        VStack(spacing: 0) {
            // Score header
            scoreHeader

            // Hole-by-hole scorecard
            List {
                ForEach(1...18, id: \.self) { hole in
                    HoleScoreRow(
                        hole: hole,
                        score: viewModel.holeScores[hole],
                        par: standardPar(for: hole),
                        onScore: { score, putts, fir, gir, club in
                            viewModel.logHoleScore(
                                hole: hole,
                                par: standardPar(for: hole),
                                score: score,
                                putts: putts,
                                fir: fir,
                                gir: gir,
                                club: club
                            )
                        }
                    )
                }
            }
            .listStyle(.plain)

            // End round button
            Button(role: .destructive) {
                viewModel.endRound()
            } label: {
                Text("End Round")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
    }

    private var scoreHeader: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading) {
                    Text(viewModel.courseName)
                        .font(.headline)
                    Text("Hole \(viewModel.currentHole) of 18")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing) {
                    HStack(spacing: 4) {
                        Text("\(viewModel.totalScore)")
                            .font(.title)
                            .fontWeight(.bold)
                        Text("(\(viewModel.scoreToParTotal >= 0 ? "+" : "")\(viewModel.scoreToParTotal))")
                            .font(.caption)
                            .foregroundStyle(viewModel.scoreToParTotal >= 0 ? .red : .blue)
                    }

                    Text("+\(viewModel.totalScore - (viewModel.currentRound?.coursePar ?? 72))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: 24) {
                statPill(icon: "flag.fill", label: "FIR", value: "\(viewModel.fairwaysHit)/\(min(viewModel.currentHole, 14))")
                statPill(icon: "circle.fill", label: "GIR", value: "\(viewModel.greensInRegulation)/\(viewModel.currentHole)")
                statPill(icon: "pencil", label: "Putts", value: "\(viewModel.totalPutts)")
            }
        }
        .padding()
        .background(Color(.systemGray6))
    }

    private func statPill(icon: String, label: String, value: String) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                Text(value)
                    .fontWeight(.semibold)
            }
            .font(.caption)

            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - New Round Sheet

    private var newRoundSheet: some View {
        NavigationStack {
            Form {
                Section("Course") {
                    TextField("Course name", text: $courseNameInput)
                }

                Section {
                    Button("Start Round") {
                        viewModel.startNewRound(courseName: courseNameInput)
                        showNewRoundSheet = false
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("New Round")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        showNewRoundSheet = false
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }

    // MARK: - Helpers

    private func standardPar(for hole: Int) -> Int {
        switch hole {
        case 1, 10: return 4
        case 2, 9, 11, 18: return 5
        default: return 3
        }
    }
}

// MARK: - Hole Score Row

struct HoleScoreRow: View {
    let hole: Int
    let score: HoleScore?
    let par: Int
    let onScore: (Int, Int, Bool, Bool, String?) -> Void

    @State private var showScoreSheet = false

    var body: some View {
        Button {
            showScoreSheet = true
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Hole \(hole)")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    Text("Par \(par)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if let s = score {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(s.score)")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundStyle(scoreColor(s.score - par))

                        Text(scoreLabel(s.score - par))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text("Tap to score")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showScoreSheet) {
            HoleScoreSheet(
                hole: hole,
                par: par,
                existingScore: score,
                onSave: onScore
            )
        }
    }

    private func scoreColor(_ toPar: Int) -> Color {
        switch toPar {
        case ...(-2): return .purple
        case -1: return .green
        case 0: return .primary
        case 1: return .orange
        default: return .red
        }
    }

    private func scoreLabel(_ toPar: Int) -> String {
        switch toPar {
        case -3: return "Albatross"
        case -2: return "Eagle"
        case -1: return "Birdie"
        case 0: return "Par"
        case 1: return "Bogey"
        case 2: return "Double"
        default: return "+\(toPar)"
        }
    }
}

// MARK: - Hole Score Sheet

struct HoleScoreSheet: View {
    let hole: Int
    let par: Int
    let existingScore: HoleScore?
    let onSave: (Int, Int, Bool, Bool, String?) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var score: Int
    @State private var putts: Int
    @State private var fairwayHit: Bool
    @State private var gir: Bool
    @State private var selectedClub: String = "Driver"

    private let clubs = ["Driver", "3-Wood", "5-Iron", "7-Iron", "Hybrid", "Wedge", "Putter"]

    init(hole: Int, par: Int, existingScore: HoleScore?, onSave: @escaping (Int, Int, Bool, Bool, String?) -> Void) {
        self.hole = hole
        self.par = par
        self.existingScore = existingScore
        self.onSave = onSave
        _score = State(initialValue: existingScore?.score ?? par)
        _putts = State(initialValue: existingScore?.putts ?? 2)
        _fairwayHit = State(initialValue: existingScore?.fairwayHit ?? true)
        _gir = State(initialValue: existingScore?.greenInRegulation ?? true)
        _selectedClub = State(initialValue: existingScore?.clubUsedOffTee ?? "Driver")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Score") {
                    Stepper("Score: \(score)", value: $score, in: 1...15)
                    Text("Par \(par) — \(score - par >= 0 ? "+" : "")\(score - par)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Putts") {
                    Stepper("Putts: \(putts)", value: $putts, in: 0...10)
                }

                Section("Fairway") {
                    Toggle("Hit Fairway", isOn: $fairwayHit)
                        .disabled(par == 3)
                }

                Section("Green in Regulation") {
                    Toggle("Green in Regulation", isOn: $gir)
                }

                if par != 3 {
                    Section("Club Off Tee") {
                        Picker("Club", selection: $selectedClub) {
                            ForEach(clubs, id: \.self) { club in
                                Text(club).tag(club)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Hole \(hole)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(score, putts, fairwayHit, gir, selectedClub)
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview {
    CourseView()
        .modelContainer(for: [Round.self, HoleScore.self], inMemory: true)
}
