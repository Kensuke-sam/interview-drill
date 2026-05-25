import SwiftUI

struct PracticeView: View {
    @StateObject private var viewModel: PracticeViewModel
    @State private var isShowingReflection = false

    init(question: InterviewQuestion) {
        _viewModel = StateObject(wrappedValue: PracticeViewModel(question: question))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("質問")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text(viewModel.question.text)
                        .font(.title2.bold())
                        .lineLimit(3)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                ZStack {
                    Circle()
                        .stroke(.gray.opacity(0.2), lineWidth: 18)

                    Circle()
                        .trim(from: 0, to: viewModel.progress)
                        .stroke(.blue, style: StrokeStyle(lineWidth: 18, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut, value: viewModel.progress)

                    VStack(spacing: 4) {
                        Text("\(viewModel.remainingSeconds)")
                            .font(.system(size: 56, weight: .bold, design: .rounded))
                            .accessibilityIdentifier("remainingSeconds")
                        Text("秒")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 220, height: 220)

                HStack(spacing: 12) {
                    Button {
                        viewModel.toggleTimer()
                    } label: {
                        Label(viewModel.isRunning ? "停止" : "開始", systemImage: viewModel.isRunning ? "pause.fill" : "play.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier("timerStartStopButton")

                    Button {
                        viewModel.resetTimer()
                    } label: {
                        Label("リセット", systemImage: "arrow.counterclockwise")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("timerResetButton")
                }

                VStack(spacing: 8) {
                    Button {
                        viewModel.toggleRecording()
                    } label: {
                        Label(
                            viewModel.isRecording ? "録音停止" : "録音開始",
                            systemImage: viewModel.isRecording ? "stop.circle" : "mic.circle"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("recordingButton")

                    if let message = viewModel.recordingErrorMessage {
                        Text(message)
                            .font(.caption)
                            .foregroundStyle(.red)
                    } else {
                        Text("録音は任意です。動かない場合も、メモ保存だけでMVPとして使えます。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding()
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                viewModel.finishPractice()
                isShowingReflection = true
            } label: {
                Label("振り返りへ", systemImage: "square.and.pencil")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("goToReflectionButton")
            .padding()
            .background(.bar)
        }
        .navigationTitle("練習")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $isShowingReflection) {
            ReflectionView(
                question: viewModel.question.text,
                durationSeconds: viewModel.elapsedSeconds,
                audioFileName: viewModel.audioFileName
            )
        }
        .onDisappear {
            if !isShowingReflection {
                viewModel.discardPractice()
            }
        }
    }
}

#Preview {
    NavigationStack {
        PracticeView(question: InterviewQuestion.samples[0])
    }
}
