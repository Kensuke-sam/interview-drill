import Foundation

struct InterviewQuestion: Identifiable, Hashable {
    let id = UUID()
    let text: String

    static let samples: [InterviewQuestion] = [
        InterviewQuestion(text: "自己紹介をしてください"),
        InterviewQuestion(text: "なぜiOSインターンに応募しましたか"),
        InterviewQuestion(text: "作ったプロダクトについて教えてください"),
        InterviewQuestion(text: "技術的に苦労した点は？"),
        InterviewQuestion(text: "チーム開発で意識していることは？"),
        InterviewQuestion(text: "AIをどう開発に使っていますか？")
    ]
}
