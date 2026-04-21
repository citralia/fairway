import SwiftUI
import SwiftData

// MARK: - Practice View

struct PracticeView: View {
    @StateObject private var viewModel = PracticeViewModel()
    @Environment(\.modelContext) private var modelContext
    @State private var selectedDrill: Drill?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Today's plan
                    todaysPlanSection

                    // Category filter
                    categoryFilter

                    // Drill library
                    drillLibrarySection
                }
                .padding()
            }
            .navigationTitle("Practice")
            .onAppear {
                viewModel.setModelContext(modelContext)
            }
            .sheet(item: $selectedDrill) { drill in
                DrillDetailView(drill: drill)
            }
        }
    }

    // MARK: - Today's Plan Section

    private var todaysPlanSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today's Plan")
                    .font(.headline)
                Spacer()
                Text(Date().formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if viewModel.todaysDrills.isEmpty {
                emptyPlanState
            } else {
                ForEach(viewModel.todaysDrills) { drill in
                    DrillCard(drill: drill) {
                        selectedDrill = drill
                    }
                }
            }
        }
    }

    private var emptyPlanState: some View {
        VStack(spacing: 12) {
            Image(systemName: "figure.golf")
                .font(.title)
                .foregroundStyle(.secondary)

            Text("No drills assigned yet")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("Complete a swing analysis and we'll recommend specific drills.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .padding(.horizontal)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Category Filter

    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                categoryChip(nil, label: "All")

                ForEach(Drill.DrillCategory.allCases, id: \.self) { category in
                    categoryChip(category, label: category.rawValue)
                }
            }
        }
    }

    private func categoryChip(_ category: Drill.DrillCategory?, label: String) -> some View {
        Button {
            viewModel.selectedCategory = category
        } label: {
            Text(label)
                .font(.caption)
                .fontWeight(viewModel.selectedCategory == category ? .semibold : .regular)
                .foregroundStyle(viewModel.selectedCategory == category ? .white : .primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    viewModel.selectedCategory == category
                        ? Color.accentColor
                        : Color(.systemGray5)
                )
                .clipShape(Capsule())
        }
    }

    // MARK: - Drill Library

    private var drillLibrarySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Drill Library")
                .font(.headline)

            if viewModel.drillsByCategory.isEmpty {
                Text("No drills available")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(viewModel.drillsByCategory, id: \.0) { category, drills in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(category.rawValue)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.secondary)

                        ForEach(drills) { drill in
                            DrillCard(drill: drill, compact: true) {
                                selectedDrill = drill
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Drill Card

struct DrillCard: View {
    let drill: Drill
    var compact: Bool = false
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(drill.name)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)

                    Spacer()

                    if let club = drill.club {
                        Text(club)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color(.systemGray5))
                            .clipShape(Capsule())
                    }
                }

                Text(drill.coachingCue)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(compact ? 1 : 2)

                if !compact {
                    HStack {
                        Label(drill.category.rawValue, systemImage: "tag")
                            .font(.caption2)
                            .foregroundStyle(.secondary)

                        Spacer()

                        Text(drill.difficulty.rawValue)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Drill Detail View

struct DrillDetailView: View {
    let drill: Drill
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(drill.category.rawValue)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color(.systemGray5))
                                .clipShape(Capsule())

                            Text(drill.difficulty.rawValue)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color(.systemGray5))
                                .clipShape(Capsule())
                        }

                        Text(drill.name)
                            .font(.title2)
                            .fontWeight(.bold)
                    }

                    // Coaching Cue
                    insightBox(
                        icon: "lightbulb.fill",
                        iconColor: .yellow,
                        title: "Coaching Cue",
                        content: drill.coachingCue
                    )

                    // Setup
                    insightBox(
                        icon: "figure.stand",
                        iconColor: .blue,
                        title: "Setup",
                        content: drill.setupInstructions
                    )

                    // Rep Scheme
                    insightBox(
                        icon: "repeat",
                        iconColor: .green,
                        title: "Rep Scheme",
                        content: drill.repScheme
                    )

                    // Success Criteria
                    if !drill.successCriteria.isEmpty {
                        insightBox(
                            icon: "checkmark.circle",
                            iconColor: .green,
                            title: "Success Criteria",
                            content: drill.successCriteria
                        )
                    }

                    // Description
                    if !drill.drillDescription.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Notes")
                                .font(.headline)

                            Text(drill.drillDescription)
                                .font(.body)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Drill")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func insightBox(icon: String, iconColor: Color, title: String, content: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .foregroundStyle(iconColor)
                Text(title)
                    .font(.headline)
            }

            Text(content)
                .font(.body)
                .foregroundStyle(.primary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

#Preview {
    PracticeView()
        .modelContainer(for: [Drill.self, PracticePlan.self], inMemory: true)
}
