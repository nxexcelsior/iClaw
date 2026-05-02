import XCTest
@testable import iClawCore

final class AppleScriptSecurityTests: XCTestCase {

    func testAppleScriptEscaping() {
        let testCases = [
            ("normal", "normal"),
            ("with \"quotes\"", "with \\\"quotes\\\""),
            ("with \\backslashes\\", "with \\\\backslashes\\\\"),
            ("with\nnewline", "with\\nnewline"),
            ("with\rreturn", "with\\rreturn"),
            ("complex \" '\\ \n \r", "complex \\\" ' \\\\ \\n \\r")
        ]

        for (input, expected) in testCases {
            XCTAssertEqual(AppleScriptUtilities.escapeString(input), expected)
        }
    }

    func testAutomateToolSafetyValidation() {
        // Safe scripts
        XCTAssertTrue(AutomateTool.validateScriptSafety("tell application \"Finder\" to activate").safe)
        XCTAssertTrue(AutomateTool.validateScriptSafety("tell application \"System Events\"\nactivate\nend tell").safe)
        XCTAssertTrue(AutomateTool.validateScriptSafety("tell app \"Finder\" to activate").safe)
        XCTAssertTrue(AutomateTool.validateScriptSafety("tell  application  \"Finder\" to activate").safe)

        // Unauthorized apps
        XCTAssertFalse(AutomateTool.validateScriptSafety("tell application \"Terminal\" to do script \"ls\"").safe)
        XCTAssertFalse(AutomateTool.validateScriptSafety("tell app \"Activity Monitor\" to quit").safe)

        // Dynamic targeting (blocked)
        XCTAssertFalse(AutomateTool.validateScriptSafety("tell application (\"Find\" & \"er\") to activate").safe)
        XCTAssertFalse(AutomateTool.validateScriptSafety("set appName to \"Finder\"\ntell application appName to activate").safe)
        XCTAssertFalse(AutomateTool.validateScriptSafety("tell application id \"com.apple.finder\" to activate").safe)

        // Dangerous patterns
        XCTAssertFalse(AutomateTool.validateScriptSafety("do shell script \"rm -rf /\"").safe)
        XCTAssertFalse(AutomateTool.validateScriptSafety("tell application \"Finder\"\nrun script \"display dialog 1\"\nend tell").safe)
        XCTAssertFalse(AutomateTool.validateScriptSafety("tell application \"Safari\" to do javascript \"alert(1)\"").safe)
    }
}
