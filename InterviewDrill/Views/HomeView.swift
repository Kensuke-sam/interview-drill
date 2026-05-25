import SwiftData
import SwiftUI

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PracticeSession.createdAt, order: .reverse) private var sessions: [PracticeSession]

    private var todayCount: Int {
        sessions.filter { Calendar.current.isDateInToday($0.createdAt) }.count
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("今日の練習回数")
                            .font(.headline)

                        Text("\(todayCount)回")
                            .font(.system(size: 44, weight: .bold))
                            .foregroundStyle(.blue)
                            .accessibilityIdentifier("todayPracticeCount")

                        NavigationLink {
                            QuestionListView()
                        } label: {
                            Label("練習を始める", systemImage: "play.circle.fill")
                                .font(.headline)
                        }
                        .buttonStyle(.borderedProminent)
                        .accessibilityIdentifier("startPracticeButton")
                    }
                    .padding(.vertical, 8)
                }

                Section("練習履歴") {
                    if sessions.isEmpty {
                        ContentUnavailableView(
                            "最初の練習を残しましょう",
                            systemImage: "text.bubble",
                            description: Text("質問を選んで、60秒の回答練習から始められます。")
                        )
                    } else {
                        ForEach(Array(sessions.enumerated()), id: \.element.id) { index, session in
                            NavigationLink {
                                HistoryDetailView(session: session)
                            } label: {
                                HistoryRowView(session: session)
                            }
                            .accessibilityIdentifier("historyRow\(index)")
                        }
                        .onDelete(perform: deleteSessions)
                    }
                }
            }
            .navigationTitle("Interview Drill")
            .onAppear(perform: runLaunchMaintenance)
        }
    }

    private func deleteSessions(at offsets: IndexSet) {
        for offset in offsets {
            let session = sessions[offset]
            RecordingManager.deleteRecording(fileName: session.audioFileName)
            modelContext.delete(session)
        }

        try? modelContext.save()
    }

    private func cleanupUnusedRecordings() {
        let savedFileNames = Set(sessions.compactMap(\.audioFileName))
        RecordingManager.deleteUnreferencedRecordings(keeping: savedFileNames)
    }

    private func runLaunchMaintenance() {
        if CommandLine.arguments.contains("-resetDataForUITests") {
            resetDataForUITests()
        } else {
            cleanupUnusedRecordings()
        }
    }

    private func resetDataForUITests() {
        // UIテストだけは毎回同じ状態から始めるため、保存済みデータを消します。
        for session in sessions {
            modelContext.delete(session)
        }

        try? modelContext.save()
        RecordingManager.deleteAllRecordings()
    }
}

private struct HistoryRowView: View {
    let session: PracticeSession

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(session.question)
                .font(.headline)
                .lineLimit(2)

            HStack {
                Text(session.createdAt.formatted(date: .numeric, time: .shortened))
                Spacer()
                RatingStarsView(rating: session.rating)

                if session.audioFileName != nil {
                    Image(systemName: "waveform")
                        .accessibilityLabel("録音あり")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct RatingStarsView: View {
    let rating: Int

    var body: some View {
        HStack(spacing: 1) {
            ForEach(1...5, id: \.self) { value in
                Image(systemName: value <= rating ? "star.fill" : "star")
                    .imageScale(.small)
            }
        }
        .foregroundStyle(.yellow)
        .accessibilityLabel("評価 \(rating)/5")
    }
}

#Preview {
    HomeView()
        .modelContainer(for: PracticeSession.self, inMemory: true)
}
