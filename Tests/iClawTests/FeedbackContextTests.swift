import XCTest
@testable import iClawCore

@MainActor
final class FeedbackContextTests: XCTestCase {

    // MARK: - FeedbackContext Tests

    func testFeedbackContextInitialization() {
        let context = FeedbackContext(
            messageChain: [("Hello", "Hi there")],
            originalFeedback: "Great response",
            clarifications: ["Needs more detail"],
            suggestedQuestions: ["What else?"]
        )

        XCTAssertEqual(context.messageChain.count, 1)
        XCTAssertEqual(context.messageChain[0].user, "Hello")
        XCTAssertEqual(context.messageChain[0].agent, "Hi there")
        XCTAssertEqual(context.originalFeedback, "Great response")
        XCTAssertEqual(context.clarifications, ["Needs more detail"])
        XCTAssertEqual(context.suggestedQuestions, ["What else?"])
    }

    func testFeedbackContextSerializedPrefix() {
        let context = FeedbackContext(
            messageChain: [
                ("Hello", "Hi there"),
                ("How are you?", "I am good")
            ]
        )

        let prefix = context.serializedPrefix()
        XCTAssertEqual(prefix, "[Feedback on: \"Hello\"→\"Hi there\" | \"How are you?\"→\"I am good\"]")
    }

    // MARK: - FeedbackWidgetData Tests

    func testFeedbackWidgetDataInitialization() {
        let data = FeedbackWidgetData(
            phase: .review,
            summary: "Summary text",
            suggestedQuestions: ["Q1", "Q2"],
            feedbackID: "test-id"
        )

        XCTAssertEqual(data.phase, .review)
        XCTAssertEqual(data.summary, "Summary text")
        XCTAssertEqual(data.suggestedQuestions, ["Q1", "Q2"])
        XCTAssertEqual(data.feedbackID, "test-id")
    }

    // MARK: - FeedbackActionBus Tests

    func testFeedbackActionBusPostClarify() {
        let bus = FeedbackActionBus()
        bus.post(action: .clarify, feedbackID: "clarify-123")

        XCTAssertEqual(bus.lastAction, .clarify)
        XCTAssertEqual(bus.feedbackID, "clarify-123")
    }

    func testFeedbackActionBusPostCancel() {
        let bus = FeedbackActionBus()
        bus.post(action: .cancel, feedbackID: "cancel-456")

        XCTAssertEqual(bus.lastAction, .cancel)
        XCTAssertEqual(bus.feedbackID, "cancel-456")
    }

    func testFeedbackActionBusPostSend() {
        let bus = FeedbackActionBus()
        bus.post(action: .send, feedbackID: "send-789")

        XCTAssertEqual(bus.lastAction, .send)
        XCTAssertEqual(bus.feedbackID, "send-789")
    }

    func testFeedbackActionBusSequentialPosts() {
        let bus = FeedbackActionBus()

        bus.post(action: .clarify, feedbackID: "id-1")
        XCTAssertEqual(bus.lastAction, .clarify)
        XCTAssertEqual(bus.feedbackID, "id-1")

        bus.post(action: .send, feedbackID: "id-2")
        XCTAssertEqual(bus.lastAction, .send)
        XCTAssertEqual(bus.feedbackID, "id-2")
    }
}
