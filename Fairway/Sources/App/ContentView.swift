import SwiftUI

struct ContentView: View {
    @State private var selectedTab: Tab = .record

    enum Tab: String, CaseIterable {
        case record = "Record"
        case history = "History"
        case practice = "Practice"
        case course = "Course"
        case progress = "Progress"

        var icon: String {
            switch self {
            case .record: return "video.fill"
            case .history: return "clock.fill"
            case .practice: return "figure.golf"
            case .course: return "mappin.and.ellipse"
            case .progress: return "chart.line.uptrend.xyaxis"
            }
        }
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            RecordView()
                .tabItem {
                    Label(Tab.record.rawValue, systemImage: Tab.record.icon)
                }
                .tag(Tab.record)

            HistoryView()
                .tabItem {
                    Label(Tab.history.rawValue, systemImage: Tab.history.icon)
                }
                .tag(Tab.history)

            PracticeView()
                .tabItem {
                    Label(Tab.practice.rawValue, systemImage: Tab.practice.icon)
                }
                .tag(Tab.practice)

            CourseView()
                .tabItem {
                    Label(Tab.course.rawValue, systemImage: Tab.course.icon)
                }
                .tag(Tab.course)

            ProgressView()
                .tabItem {
                    Label(Tab.progress.rawValue, systemImage: Tab.progress.icon)
                }
                .tag(Tab.progress)
        }
        .tint(Color("AccentColor"))
        .onAppear {
            configureTabBarAppearance()
        }
    }

    private func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [SwingSession.self, Swing.self, Drill.self], inMemory: true)
}
