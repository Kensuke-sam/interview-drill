import SwiftData
import SwiftUI

struct ReflectionView: View {
    @Environment(\.modelContext) private var modelContext

    let question: String
    let durationSeconds: Int
    let audioFileName: String?

    @State private var rating = 3
    @State private var goodPoint = ""
    @State private var improvement = ""
    @State private var nextAction = ""
    @State private var isSaved = false
    @State private var isShowingSavedAlert = false

    var body: some View {
        Form {
            Section("質問") {
                Text(question)
                LabeledContent("練習時間", value: "\(durationSeconds)秒")
            }

            Section("自己評価") {
                Picker("評価", selection: $rating) {
                    ForEach(1...5, id: \.self) { value in
                        Text("\(value)").tag(value)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("メモ") {
                TextField("よかった点", text: $goodPoint, axis: .vertical)
                    .lineLimit(2...4)
                    .accessibilityIdentifier("goodPointField")

                TextField("改善点", text: $improvement, axis: .vertical)
                    .lineLimit(2...4)
                    .accessibilityIdentifier("improvementField")

                TextField("次に意識すること", text: $nextAction, axis: .vertical)
                    .lineLimit(2...4)
                    .accessibilityIdentifier("nextActionField")
            }
        }
        .navigationTitle("振り返り")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Button {
                saveSession()
            } label: {
                Label(isSaved ? "保存済み" : "保存する", systemImage: isSaved ? "checkmark.circle.fill" : "square.and.arrow.down")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(isSaved)
            .padding()
            .background(.bar)
            .accessibilityIdentifier("saveReflectionButton")
        }
        .alert("保存しました", isPresented: $isShowingSavedAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("ホーム画面の履歴から確認できます。")
        }
        .onDisappear {
            if !isSaved {
                RecordingManager.deleteRecording(fileName: audioFileName)
            }
        }
    }

    private func saveSession() {
        // 入力した振り返りをSwiftDataの履歴として保存します。
        let session = PracticeSession(
            question: question,
            rating: rating,
            goodPoint: goodPoint,
            improvement: improvement,
            nextAction: nextAction,
            durationSeconds: durationSeconds,
            audioFileName: audioFileName
        )

        modelContext.insert(session)
        try? modelContext.save()

        isSaved = true
        isShowingSavedAlert = true
    }
}

#Preview {
    NavigationStack {
        ReflectionView(
            question: InterviewQuestion.samples[0].text,
            durationSeconds: 42,
            audioFileName: nil
        )
    }
    .modelContainer(for: PracticeSession.self, inMemory: true)
}
