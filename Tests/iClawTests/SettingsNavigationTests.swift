import XCTest
import Foundation
@testable import iClawCore

@MainActor
final class SettingsNavigationTests: XCTestCase {

    func testImportSkill() {
        // Arrange
        let settingsNav = SettingsNavigation.shared
        let testURL = URL(fileURLWithPath: "/tmp/test-skill.json")

        // Ensure clean state before testing (since it's a singleton)
        settingsNav.pendingSkillImport = nil
        settingsNav.requestedTab = nil

        // Act
        settingsNav.importSkill(from: testURL)

        // Assert
        XCTAssertEqual(settingsNav.pendingSkillImport, testURL, "importSkill should set the pendingSkillImport URL")
        XCTAssertEqual(settingsNav.requestedTab, .skills, "importSkill should request opening the skills tab")
    }
}
