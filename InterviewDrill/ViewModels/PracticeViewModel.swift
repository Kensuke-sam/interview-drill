import Foundation

final class PracticeViewModel: ObservableObject {
    let question: InterviewQuestion
    let totalSeconds = 60

    @Published var remainingSeconds = 60
    @Published var isRunning = false
    @Published var isRecording = false
    @Published var audioFileName: String?
    @Published var recordingErrorMessage: String?

    private var timer: Timer?
    private let recordingManager = RecordingManager()

    var elapsedSeconds: Int {
        totalSeconds - remainingSeconds
    }

    var progress: Double {
        Double(remainingSeconds) / Double(totalSeconds)
    }

    init(question: InterviewQuestion) {
        self.question = question
    }

    deinit {
        timer?.invalidate()
        if isRecording {
            recordingManager.stopRecording()
        }
    }

    func toggleTimer() {
        isRunning ? stopTimer() : startTimer()
    }

    func startTimer() {
        guard !isRunning else { return }
        isRunning = true

        // 1秒ごとに残り時間を減らすシンプルなタイマーです。
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    func stopTimer() {
        timer?.invalidate()
        timer = nil
        isRunning = false
    }

    func resetTimer() {
        stopTimer()
        remainingSeconds = totalSeconds
    }

    func toggleRecording() {
        isRecording ? stopRecording() : startRecording()
    }

    func startRecording() {
        recordingErrorMessage = nil

        recordingManager.startRecording { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let fileName):
                    self?.audioFileName = fileName
                    self?.isRecording = true
                case .failure(let error):
                    self?.recordingErrorMessage = error.localizedDescription
                    self?.isRecording = false
                }
            }
        }
    }

    func stopRecording() {
        recordingManager.stopRecording()
        isRecording = false
    }

    func finishPractice() {
        stopTimer()
        if isRecording {
            stopRecording()
        }
    }

    func discardPractice() {
        finishPractice()
        RecordingManager.deleteRecording(fileName: audioFileName)
        audioFileName = nil
    }

    private func tick() {
        guard remainingSeconds > 0 else {
            stopTimer()
            return
        }

        remainingSeconds -= 1

        if remainingSeconds == 0 {
            stopTimer()
            if isRecording {
                stopRecording()
            }
        }
    }
}
