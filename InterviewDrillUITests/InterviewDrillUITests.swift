import XCTest

final class InterviewDrillUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-resetDataForUITests"]
        app.launch()
    }

    func testRecordedPracticeCanBeSaved() throws {
        // MVPの重要導線を、実際の画面タップで最後まで確認します。
        let startButton = app.buttons["startPracticeButton"]
        XCTAssertTrue(startButton.waitForExistence(timeout: 8))
        startButton.tap()

        let questionCell = app.buttons["questionCell1"]
        XCTAssertTrue(questionCell.waitForExistence(timeout: 5))
        questionCell.tap()

        XCTAssertTrue(app.staticTexts["なぜiOSインターンに応募しましたか"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["remainingSeconds"].exists)

        app.buttons["timerStartStopButton"].tap()
        sleep(1)
        app.buttons["timerStartStopButton"].tap()

        let recordingButton = app.buttons["recordingButton"]
        XCTAssertTrue(recordingButton.waitForExistence(timeout: 5))
        recordingButton.tap()
        XCTAssertTrue(app.buttons["録音停止"].waitForExistence(timeout: 8))
        sleep(1)
        app.buttons["recordingButton"].tap()

        app.buttons["goToReflectionButton"].tap()

        let goodPointField = app.textFields["goodPointField"]
        XCTAssertTrue(goodPointField.waitForExistence(timeout: 5))
        goodPointField.tap()
        goodPointField.typeText("Spoke with a clear structure.")

        let improvementField = app.textFields["improvementField"]
        improvementField.tap()
        improvementField.typeText("Add one concrete episode.")

        let nextActionField = app.textFields["nextActionField"]
        nextActionField.tap()
        nextActionField.typeText("Start with conclusion first.")

        let saveButton = app.buttons["saveReflectionButton"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5))
        saveButton.tap()

        let savedAlert = app.alerts["保存しました"]
        XCTAssertTrue(savedAlert.waitForExistence(timeout: 5))
        savedAlert.buttons["OK"].tap()

        XCTAssertTrue(app.buttons["保存済み"].waitForExistence(timeout: 5))

        app.terminate()
        app.launchArguments = []
        app.launch()

        let latestHistory = app.buttons["historyRow0"]
        XCTAssertTrue(latestHistory.waitForExistence(timeout: 8))
        latestHistory.tap()

        let playbackButton = app.buttons["playbackButton"]
        if !playbackButton.waitForExistence(timeout: 2) {
            app.swipeUp()
        }
        XCTAssertTrue(playbackButton.waitForExistence(timeout: 5))
        playbackButton.tap()
        XCTAssertTrue(app.buttons["停止"].waitForExistence(timeout: 5))
        playbackButton.tap()
    }
}
