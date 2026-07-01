import XCTest

final class LineupUITests: XCTestCase {
    func testAddTaskAndBuildSchedule() {
        let app = XCUIApplication()
        app.launchEnvironment["LINEUP_NO_SK"] = "1"
        app.launch()

        app.buttons["add-task-button"].tap()
        let titleField = app.textFields["task-title-field"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 5))
        titleField.tap()
        titleField.typeText("Write report")
        app.buttons["confirm-add-task"].tap()

        XCTAssertTrue(app.staticTexts["Write report"].waitForExistence(timeout: 5))
    }
}
