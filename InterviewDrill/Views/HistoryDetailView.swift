import SwiftUI

struct HistoryDetailView: View {
    let session: PracticeSession

    @StateObject private var playbackManager = PlaybackManager()

    var body: some View {
        Form {
            Section("質問") {
                Text(session.question)
            }

            Section("結果") {
                LabeledContent("日時", value: session.createdAt.formatted(date: .numeric, time: .shortened))
                LabeledContent("評価") {
                    RatingStarsView(rating: session.rating)
                }
                LabeledContent("練習時間", value: "\(session.durationSeconds)秒")
            }

            Section("メモ") {
                MemoRow(title: "よかった点", text: session.goodPoint)
                MemoRow(title: "改善点", text: session.improvement)
                MemoRow(title: "次に意識すること", text: session.nextAction)
            }

            if let fileName = session.audioFileName {
                Section("録音") {
                    Button {
                        playbackManager.togglePlayback(fileName: fileName)
                    } label: {
                        Label(playbackManager.isPlaying ? "停止" : "再生", systemImage: playbackManager.isPlaying ? "stop.fill" : "play.fill")
                    }
                    .accessibilityIdentifier("playbackButton")

                    if let message = playbackManager.errorMessage {
                        Text(message)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
            }
        }
        .navigationTitle("履歴詳細")
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear {
            playbackManager.stop()
        }
    }
}

private struct MemoRow: View {
    let title: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(text.isEmpty ? "未入力" : text)
        }
        .padding(.vertical, 4)
    }
}
