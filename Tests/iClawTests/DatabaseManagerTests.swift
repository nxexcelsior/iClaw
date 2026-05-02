import XCTest
import GRDB
@testable import iClawCore

final class DatabaseManagerTests: XCTestCase {
    var dbManager: DatabaseManager!

    override func setUp() async throws {
        try await super.setUp()
        // Use an in-memory database for testing
        dbManager = try DatabaseManager(inMemory: true)
    }

    override func tearDown() async throws {
        dbManager = nil
        try await super.tearDown()
    }

    // MARK: - CRUD Tests

    func testSaveAndDeleteMemory() async throws {
        let content = "Test memory content"
        let memory = Memory(role: "user", content: content, created_at: Date(), is_important: false)

        // Save
        let saved = try await dbManager.saveMemory(memory)
        XCTAssertNotNil(saved.id)
        XCTAssertEqual(saved.content, content)

        // Verify existence
        let count = try await dbManager.dbQueue.read { db in
            try Memory.fetchCount(db)
        }
        XCTAssertEqual(count, 1)

        // Delete
        try await dbManager.deleteMemory(id: saved.id!)

        // Verify deletion
        let countAfterDelete = try await dbManager.dbQueue.read { db in
            try Memory.fetchCount(db)
        }
        XCTAssertEqual(countAfterDelete, 0)
    }

    func testClearFactMemories() async throws {
        _ = try await dbManager.saveMemory(Memory(role: "fact", content: "Fact 1", created_at: Date(), is_important: false))
        _ = try await dbManager.saveMemory(Memory(role: "user", content: "User 1", created_at: Date(), is_important: false))

        try await dbManager.clearFactMemories()

        let memories = try await dbManager.dbQueue.read { db in
            try Memory.fetchAll(db)
        }
        XCTAssertEqual(memories.count, 1)
        XCTAssertEqual(memories.first?.role, "user")
    }

    // MARK: - Search Tests

    func testRecentUserInputs() async throws {
        let inputs = ["Hello", "How are you?", "What is the weather?"]
        for input in inputs {
            _ = try await dbManager.saveMemory(Memory(role: "user", content: input, created_at: Date(), is_important: false))
            // Small delay to ensure different created_at
            try await Task.sleep(nanoseconds: 10_000_000)
        }
        _ = try await dbManager.saveMemory(Memory(role: "agent", content: "I am fine", created_at: Date(), is_important: false))

        let recent = await dbManager.recentUserInputs(limit: 2)
        XCTAssertEqual(recent.count, 2)
        XCTAssertEqual(recent[0], "What is the weather?")
        XCTAssertEqual(recent[1], "How are you?")
    }

    func testSearchMemoriesTextFTS() async throws {
        _ = try await dbManager.saveMemory(Memory(role: "user", content: "The quick brown fox", created_at: Date(), is_important: false))
        _ = try await dbManager.saveMemory(Memory(role: "agent", content: "Jumps over the lazy dog", created_at: Date(), is_important: false))

        // Search for "fox"
        let results = try await dbManager.searchMemoriesText(query: "fox")
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.memory.content, "The quick brown fox")
        XCTAssertTrue(results.first?.snippet?.contains("[[fox]]") ?? false)

        // Search for "lazy"
        let results2 = try await dbManager.searchMemoriesText(query: "lazy")
        XCTAssertEqual(results2.count, 1)
        XCTAssertEqual(results2.first?.memory.content, "Jumps over the lazy dog")
    }

    // MARK: - Conversation Pairing Tests

    func testFetchMemoryPair() async throws {
        let userMsg = try await dbManager.saveMemory(Memory(role: "user", content: "User question", created_at: Date(), is_important: false))
        let agentMsg = try await dbManager.saveMemory(Memory(role: "agent", content: "Agent answer", created_at: Date(), is_important: false))

        // Fetch pair for user message
        let pairForUser = try await dbManager.fetchMemoryPair(for: userMsg)
        XCTAssertEqual(pairForUser?.id, agentMsg.id)

        // Fetch pair for agent message
        let pairForAgent = try await dbManager.fetchMemoryPair(for: agentMsg)
        XCTAssertEqual(pairForAgent?.id, userMsg.id)
    }

    func testRecentConversationPairs() async throws {
        for i in 1...5 {
            _ = try await dbManager.saveMemory(Memory(role: "user", content: "U\(i)", created_at: Date(), is_important: false))
            try await Task.sleep(nanoseconds: 10_000_000)
            _ = try await dbManager.saveMemory(Memory(role: "agent", content: "A\(i)", created_at: Date(), is_important: false))
            try await Task.sleep(nanoseconds: 10_000_000)
        }

        let page = await dbManager.recentConversationPairs(limit: 3)
        XCTAssertEqual(page.pairs.count, 3)
        XCTAssertEqual(page.pairs[0].user.content, "U3")
        XCTAssertEqual(page.pairs[1].user.content, "U4")
        XCTAssertEqual(page.pairs[2].user.content, "U5")

        // Pagination
        let nextPage = await dbManager.recentConversationPairs(limit: 3, beforeID: page.cursorID)
        XCTAssertEqual(nextPage.pairs.count, 2)
        XCTAssertEqual(nextPage.pairs[0].user.content, "U1")
        XCTAssertEqual(nextPage.pairs[1].user.content, "U2")
    }

    // MARK: - Compaction Tests

    func testCompactMemoriesIfNeeded() async throws {
        // Add many memories to exceed token limit (~3500 tokens)
        // TokenEstimator.estimate uses word-aware counting.
        // 5 memories * 1000 words each = 5000 words -> > 3500 tokens.
        let longContent = Array(repeating: "word", count: 1000).joined(separator: " ")

        for i in 1...5 {
            _ = try await dbManager.saveMemory(Memory(role: "user", content: "Memory \(i): \(longContent)", created_at: Date().addingTimeInterval(TimeInterval(i)), is_important: false))
        }

        let initialCount = try await dbManager.dbQueue.read { db in
            try Memory.fetchCount(db)
        }
        XCTAssertEqual(initialCount, 5)

        let expectation = XCTestExpectation(description: "Summarizer called")
        let mockSummarizer: @Sendable (String) async -> String = { text in
            expectation.fulfill()
            return "Mock Summary"
        }

        try await dbManager.compactMemoriesIfNeeded(summarizer: mockSummarizer)

        await fulfillment(of: [expectation], timeout: 5.0)

        let finalMemories = try await dbManager.dbQueue.read { db in
            try Memory.fetchAll(db)
        }

        // Should have deleted some and added one summary
        XCTAssertTrue(finalMemories.count < initialCount + 1)
        XCTAssertTrue(finalMemories.contains { $0.role == "system" && $0.content.contains("Mock Summary") })
    }
}
