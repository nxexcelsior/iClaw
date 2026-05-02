import XCTest
@testable import iClawCore

@MainActor
final class SettingsNavigationTests: XCTestCase {
    func testSharedInstance() {
        let instance1 = SettingsNavigation.shared
        let instance2 = SettingsNavigation.shared
        XCTAssertTrue(instance1 === instance2)
    }

    func testOpenTabSetsRequestedTab() {
        let nav = SettingsNavigation()
        nav.openTab(.models)
        XCTAssertEqual(nav.requestedTab, .models)
    }

    func testImportSkillSetsPendingURLAndOpensSkillsTab() {
        let nav = SettingsNavigation()
        let url = URL(string: "file:///test/skill.json")!
        nav.importSkill(from: url)
        XCTAssertEqual(nav.pendingSkillImport, url)
        XCTAssertEqual(nav.requestedTab, .skills)
    }
}
