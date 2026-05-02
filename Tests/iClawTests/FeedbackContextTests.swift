import XCTest
@testable import iClawCore

final class FeedbackContextTests: XCTestCase {

    func testSerializedPrefix_EmptyChain() {
        let context = FeedbackContext(messageChain: [])
        XCTAssertEqual(context.serializedPrefix(), "[Feedback on: ]")
    }

    func testSerializedPrefix_SinglePair() {
        let context = FeedbackContext(messageChain: [
            (user: "Hello", agent: "Hi there!")
        ])
        XCTAssertEqual(context.serializedPrefix(), "[Feedback on: \"Hello\"→\"Hi there!\"]")
    }

    func testSerializedPrefix_MultiplePairs() {
        let context = FeedbackContext(messageChain: [
            (user: "Who are you?", agent: "I'm an AI."),
            (user: "Cool", agent: "Thanks!")
        ])
        XCTAssertEqual(context.serializedPrefix(), "[Feedback on: \"Who are you?\"→\"I'm an AI.\" | \"Cool\"→\"Thanks!\"]")
    }
}
