import SwiftData
import SwiftUI

@main
struct InterviewDrillApp: App {
    var body: some Scene {
        WindowGroup {
            HomeView()
        }
        // SwiftDataでPracticeSessionをローカル保存できるようにします。
        .modelContainer(for: PracticeSession.self)
    }
}
