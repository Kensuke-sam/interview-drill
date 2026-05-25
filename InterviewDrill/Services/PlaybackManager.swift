import AVFoundation
import Foundation

final class PlaybackManager: NSObject, ObservableObject, AVAudioPlayerDelegate {
    @Published var isPlaying = false
    @Published var errorMessage: String?

    private var player: AVAudioPlayer?

    func togglePlayback(fileName: String) {
        isPlaying ? stop() : play(fileName: fileName)
    }

    func stop() {
        player?.stop()
        player = nil
        isPlaying = false
    }

    private func play(fileName: String) {
        errorMessage = nil

        do {
            let url = RecordingManager.fileURL(for: fileName)
            let player = try AVAudioPlayer(contentsOf: url)
            player.delegate = self
            player.prepareToPlay()
            player.play()

            self.player = player
            isPlaying = true
        } catch {
            errorMessage = "録音を再生できませんでした。"
            isPlaying = false
        }
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        isPlaying = false
        self.player = nil
    }
}
