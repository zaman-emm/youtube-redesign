import XCTest

@MainActor
final class TabsUITests: XCTestCase {
    private let home = CGPoint(x: 69, y: 822), subs = CGPoint(x: 164, y: 822), shorts = CGPoint(x: 259, y: 822), plus = CGPoint(x: 349, y: 822)

    private func launch() -> XCUIApplication {
        continueAfterFailure = true
        let app = XCUIApplication()
        app.launchArguments = ["-layout", "redesign"]
        app.launch()
        return app
    }

    private func at(_ app: XCUIApplication, _ p: CGPoint) -> XCUICoordinate {
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: p.x, dy: p.y))
    }

    private func page(_ app: XCUIApplication) -> String {
        if app.staticTexts["@ChefBoyardeezzzz"].exists { return "shorts" }
        if app.staticTexts["xQc"].exists { return "subs" }
        if app.buttons["Live"].exists { return "home" }
        return "none"
    }

    private func expect(_ app: XCUIApplication, _ wanted: String, _ note: String) {
        let end = Date().addingTimeInterval(1.5)
        while page(app) != wanted, Date() < end { usleep(50_000) }
        XCTAssertEqual(page(app), wanted, note)
    }

    private func keep(_ app: XCUIApplication, _ name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    func testFirstTapAfterLaunch() {
        for run in 1...8 {
            let app = launch()
            at(app, subs).tap()
            expect(app, "subs", "fresh launch \(run)")
            app.terminate()
        }
    }

    func testSwitching() {
        let app = launch()
        for run in 1...8 {
            at(app, subs).tap(); expect(app, "subs", "round \(run)")
            at(app, shorts).tap(); expect(app, "shorts", "round \(run)")
            at(app, home).tap(); expect(app, "home", "round \(run)")
        }
    }

    func testFastSwitching() {
        let app = launch()
        for _ in 1...6 { at(app, shorts).tap(); at(app, subs).tap() }
        expect(app, "subs", "last tap wins")
    }

    func testDragLens() {
        let app = launch()
        at(app, home).press(forDuration: 0.25, thenDragTo: at(app, shorts), withVelocity: 160, thenHoldForDuration: 0.2)
        expect(app, "shorts", "drag home to shorts")
        at(app, shorts).press(forDuration: 0.25, thenDragTo: at(app, subs), withVelocity: 160, thenHoldForDuration: 0.2)
        expect(app, "subs", "drag shorts to subs")
    }

    func testHoldMenu() {
        let app = launch()
        at(app, subs).press(forDuration: 1.2)
        XCTAssertTrue(app.buttons["All channels"].waitForExistence(timeout: 1), "menu opens")
        usleep(600_000)
        keep(app, "menu")
        app.buttons["All channels"].tap()
        XCTAssertTrue(app.staticTexts["Modern MBA"].waitForExistence(timeout: 2), "row opens the channel list")
    }

    func testCreateMenuAndPills() {
        let app = launch()
        app.buttons["Create"].tap()
        let upload = app.buttons["Upload Video…"]
        XCTAssertTrue(upload.waitForExistence(timeout: 2), "the menu opens on tap")
        for row in ["Create Short…", "Go Live…", "Create Post…"] { XCTAssertTrue(app.buttons[row].exists, row) }
        usleep(700_000)
        keep(app, "createmenu")
        upload.tap()
        XCTAssertTrue(upload.waitForNonExistence(timeout: 2), "choosing a row closes it")
        expect(app, "home", "stays on the tab")
        XCTAssertFalse(app.buttons["More"].exists)
        app.buttons["Music"].tap()
        XCTAssertTrue(app.staticTexts["New to you"].waitForExistence(timeout: 2))
    }

    /// Press, slide to a row and let go, all in one touch, as system menus allow.
    func testCreateMenuInOneTouch() {
        let app = launch()
        at(app, plus).press(forDuration: 0.8, thenDragTo: at(app, CGPoint(x: 280, y: 725)), withVelocity: 250, thenHoldForDuration: 0.4)
        usleep(800_000)
        XCTAssertFalse(app.buttons["Upload Video…"].exists, "letting go on a row picks it and closes the menu")
        expect(app, "home", "stays on the tab")
    }

    /// The system's metrics, so nothing drifts apart again.
    func testConsistentMetrics() {
        let app = launch()
        var last: CGRect?
        for name in ["Notifications, more than 9", "Search", "You"] {
            let frame = app.buttons[name].frame
            XCTAssertTrue(app.buttons[name].isHittable, name)
            XCTAssertEqual(frame.width, 44, accuracy: 0.4, name)
            XCTAssertEqual(frame.height, 44, accuracy: 0.4, name)
            if let last { XCTAssertEqual(frame.minX - last.maxX, 12, accuracy: 0.4, "gap before \(name)") }
            last = frame
        }
        XCTAssertEqual(402 - last!.maxX, 16, accuracy: 0.4, "edge margin")
        let create = app.buttons["Create"].frame
        XCTAssertEqual(create.width, 62, accuracy: 0.4)
        XCTAssertEqual(create.height, 62, accuracy: 0.4)
        XCTAssertEqual(874 - create.maxY, 21, accuracy: 0.6, "bottom margin")
        XCTAssertEqual(402 - create.maxX, 21, accuracy: 1, "side margin")
    }

    /// The gap between the tabs and the + must not leave a dead or accidental target.
    func testGapDoesNothing() {
        let app = launch()
        at(app, CGPoint(x: 312, y: 822)).tap()
        expect(app, "home", "gap tap")
        XCTAssertFalse(app.buttons["Upload Video…"].exists)
    }

    func testLogoSwitchesLayoutBothWays() {
        let app = launch()
        let logo = at(app, CGPoint(x: 70, y: 84))
        for run in 1...3 {
            logo.press(forDuration: 1)
            XCTAssertTrue(app.staticTexts["xQc"].waitForExistence(timeout: 2), "to current, round \(run)")
            logo.press(forDuration: 1)
            XCTAssertTrue(app.buttons["You"].waitForExistence(timeout: 2), "to redesign, round \(run)")
            XCTAssertFalse(app.staticTexts["xQc"].exists, "redesign opens on Home, round \(run)")
        }
    }

    func testPillsStayReachableWhileScrolled() {
        let app = launch()
        app.swipeUp(velocity: .slow)
        keep(app, "pills")
        app.buttons["Live"].tap()
        XCTAssertTrue(app.staticTexts["Nothing in Live yet"].waitForExistence(timeout: 1), "tappable over scrolled content")
        XCTAssertTrue(app.buttons["Live"].isSelected)
        app.buttons["All"].tap()
        XCTAssertTrue(app.staticTexts["MrBeast"].firstMatch.waitForExistence(timeout: 1))
    }

    func testShortsControlsStillWork() {
        let app = launch()
        at(app, shorts).tap()
        expect(app, "shorts", "opens")
        app.buttons["Subscribe"].tap()
        XCTAssertTrue(app.buttons["Subscribed"].waitForExistence(timeout: 1), "the blur layers don't take touches")
        at(app, plus).tap()
        XCTAssertTrue(app.buttons["Upload Video…"].waitForExistence(timeout: 2))
    }

    func testPullingCreateDoesNotOpenIt() {
        let app = launch()
        at(app, plus).press(forDuration: 0.05, thenDragTo: at(app, CGPoint(x: 354, y: 660)), withVelocity: 900, thenHoldForDuration: 0.1)
        XCTAssertFalse(app.buttons["Upload Video…"].waitForExistence(timeout: 1), "a quick pull only stretches it")
        app.buttons["Create"].tap()
        XCTAssertTrue(app.buttons["Upload Video…"].waitForExistence(timeout: 2), "still opens afterwards")
    }

    /// Scrolls bright and dark content behind the bar, for checking the icons stay readable.
    func testLegibilityShots() {
        let app = launch()
        for step in 0..<6 {
            keep(app, "leg\(step)")
            at(app, CGPoint(x: 200, y: 600)).press(forDuration: 0.05, thenDragTo: at(app, CGPoint(x: 200, y: 535)), withVelocity: 200, thenHoldForDuration: 0.3)
            usleep(400_000)
        }
        at(app, subs).tap(); usleep(900_000); keep(app, "legsubs")
        at(app, shorts).tap(); usleep(900_000); keep(app, "legshorts")
    }

    func testFeedsAndCategories() {
        let app = launch()
        for name in ["All", "Music", "Live", "Gaming", "News", "Podcasts"] { XCTAssertTrue(app.buttons[name].exists, name) }
        XCTAssertFalse(app.buttons["More"].exists)
        let home = ["Drive Around Earth In Lamborghini, Keep It!", "They're Actually Insane", "Chronicle Has the PERFECT Villain Origin"]
        XCTAssertEqual(home.map { app.staticTexts[$0].frame.minY }, home.map { app.staticTexts[$0].frame.minY }.sorted())
        for title in home { XCTAssertEqual(app.staticTexts.matching(identifier: title).count, 1, title) }
        XCTAssertFalse(app.staticTexts["Polly Polly Possum EXPLAINED!"].exists)
        at(app, subs).tap()
        expect(app, "subs", "opens")
        let feed = ["They're Actually Insane", "Drive Around Earth In Lamborghini, Keep It!", "Polly Polly Possum EXPLAINED!"]
        for title in feed { XCTAssertEqual(app.staticTexts.matching(identifier: title).count, 1, title) }
        XCTAssertEqual(feed.map { app.staticTexts[$0].frame.minY }, feed.map { app.staticTexts[$0].frame.minY }.sorted())
    }

    /// The whole bar is one interactive glass: pulling anywhere on it stretches it, and it settles back.
    func testPullingTheBar() {
        let app = launch()
        sleep(1)
        for (from, to) in [(home, CGPoint(x: 69, y: 700)), (home, CGPoint(x: 0, y: 822)), (home, CGPoint(x: 69, y: 870))] {
            at(app, from).press(forDuration: 0.1, thenDragTo: at(app, to), withVelocity: 300, thenHoldForDuration: 0.5)
            usleep(900_000)
            expect(app, "home", "a pull on Home stays on Home")
        }
        at(app, shorts).tap(); expect(app, "shorts", "still switches")
        at(app, home).tap(); expect(app, "home", "and back")
    }

    /// The raised tab and its menu reach above the glass, so one touch has to carry on out there.
    func testHoldMenuInOneTouch() {
        let app = launch()
        at(app, subs).press(forDuration: 1, thenDragTo: at(app, CGPoint(x: 180, y: 705)), withVelocity: 250, thenHoldForDuration: 0.4)
        XCTAssertTrue(app.staticTexts["Modern MBA"].waitForExistence(timeout: 2), "letting go on All channels opens it")
    }

    func testRaisedTabClosesMenu() {
        let app = launch()
        at(app, subs).press(forDuration: 1.2)
        XCTAssertTrue(app.buttons["All channels"].waitForExistence(timeout: 1))
        usleep(600_000)
        at(app, CGPoint(x: 164, y: 775)).tap()
        usleep(800_000)
        XCTAssertFalse(app.buttons["All channels"].isHittable, "tapping the raised tab, above the bar, lowers it")
        expect(app, "subs", "and stays on Subs")
    }
}
