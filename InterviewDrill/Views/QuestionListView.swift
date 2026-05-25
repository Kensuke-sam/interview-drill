import SwiftUI

struct QuestionListView: View {
    var body: some View {
        List(Array(InterviewQuestion.samples.enumerated()), id: \.element.id) { index, question in
            NavigationLink {
                PracticeView(question: question)
            } label: {
                VStack(alignment: .leading, spacing: 6) {
                    Text(question.text)
                        .font(.headline)

                    Text("60秒で回答を練習します")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 6)
            }
            .accessibilityIdentifier("questionCell\(index)")
        }
        .navigationTitle("質問を選ぶ")
    }
}

#Preview {
    NavigationStack {
        QuestionListView()
    }
}
