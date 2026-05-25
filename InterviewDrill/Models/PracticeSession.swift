import Foundation
import SwiftData

@Model
final class PracticeSession: Identifiable {
    // 1回分の練習履歴として保存するデータです。
    var id: UUID
    var question: String
    var createdAt: Date
    var rating: Int
    var goodPoint: String
    var improvement: String
    var nextAction: String
    var durationSeconds: Int
    var audioFileName: String?

    init(
        id: UUID = UUID(),
        question: String,
        createdAt: Date = Date(),
        rating: Int,
        goodPoint: String,
        improvement: String,
        nextAction: String,
        durationSeconds: Int,
        audioFileName: String? = nil
    ) {
        self.id = id
        self.question = question
        self.createdAt = createdAt
        self.rating = rating
        self.goodPoint = goodPoint
        self.improvement = improvement
        self.nextAction = nextAction
        self.durationSeconds = durationSeconds
        self.audioFileName = audioFileName
    }
}
