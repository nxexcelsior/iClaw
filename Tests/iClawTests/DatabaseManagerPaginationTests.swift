import XCTest
@testable import iClawCore

@MainActor
final class DatabaseManagerPaginationTests: XCTestCase {

    private func makeDB() throws -> DatabaseManager {
        try DatabaseManager(inMemory: true)
    }

    private func insertPair(db: DatabaseManager, user: String, agent: String) async throws {
        let userMem = Memory(id: nil, role: "user", content: user, embedding: nil, created_at: Date(), is_important: false)
        let agentMem = Memory(id: nil, role: "agent", content: agent, embedding: nil, created_at: Date(), is_important: false)
        _ = try await db.saveMemory(userMem)
        _ = try await db.saveMemory(agentMem)
    }

    func testRecentConversationPairsNormalFetch() async throws {
        let db = try makeDB()
        try await insertPair(db: db, user: "U1", agent: "A1")
        try await insertPair(db: db, user: "U2", agent: "A2")
        try await insertPair(db: db, user: "U3", agent: "A3")

        let page = await db.recentConversationPairs(limit: 2)
        XCTAssertEqual(page.pairs.count, 2)
        XCTAssertEqual(page.scannedCount, 2)
        XCTAssertNotNil(page.cursorID)

        // Results should be chronologically ordered (oldest first within the fetched page)
        // Since we insert U1, U2, U3 in order, the most recent 2 are U2, U3
        // So chronological order of the recent 2 should be U2 then U3
        XCTAssertEqual(page.pairs[0].user.content, "U2")
        XCTAssertEqual(page.pairs[0].agent.content, "A2")
        XCTAssertEqual(page.pairs[1].user.content, "U3")
        XCTAssertEqual(page.pairs[1].agent.content, "A3")
    }

    func testRecentConversationPairsPagination() async throws {
        let db = try makeDB()
        try await insertPair(db: db, user: "U1", agent: "A1")
        try await insertPair(db: db, user: "U2", agent: "A2")
        try await insertPair(db: db, user: "U3", agent: "A3")

        let page1 = await db.recentConversationPairs(limit: 2)
        XCTAssertEqual(page1.pairs.count, 2)
        XCTAssertEqual(page1.scannedCount, 2)

        guard let cursorID = page1.cursorID else {
            XCTFail("Cursor ID should not be nil")
            return
        }

        // Fetch next page
        let page2 = await db.recentConversationPairs(limit: 2, beforeID: cursorID)
        XCTAssertEqual(page2.pairs.count, 1) // Only U1 left
        XCTAssertEqual(page2.scannedCount, 1)
        XCTAssertEqual(page2.pairs[0].user.content, "U1")
        XCTAssertEqual(page2.pairs[0].agent.content, "A1")
    }

    func testRecentConversationPairsUnpairedUserMessages() async throws {
        let db = try makeDB()
        try await insertPair(db: db, user: "U1", agent: "A1")

        // Insert an unpaired user message
        let userMem = Memory(id: nil, role: "user", content: "U2_unpaired", embedding: nil, created_at: Date(), is_important: false)
        _ = try await db.saveMemory(userMem)

        try await insertPair(db: db, user: "U3", agent: "A3")

        let page = await db.recentConversationPairs(limit: 3)
        // We scanned 3 user messages (U3, U2_unpaired, U1)
        XCTAssertEqual(page.scannedCount, 3)

        // But we only have 2 pairs (U1/A1 and U3/A3)
        XCTAssertEqual(page.pairs.count, 2)
        XCTAssertNotNil(page.cursorID)

        // Check order
        XCTAssertEqual(page.pairs[0].user.content, "U1")
        XCTAssertEqual(page.pairs[0].agent.content, "A1")
        XCTAssertEqual(page.pairs[1].user.content, "U3")
        XCTAssertEqual(page.pairs[1].agent.content, "A3")

        // Ensure cursor is correct for the oldest scanned user message (U1)
        // The last element in the scanned query of 3 limit would be U1.
        let oldestUserMessageInPage = try await db.dbQueue.read { dbReader in
            try Memory.filter(iClawCore.Column("content") == "U1").fetchOne(dbReader)
        }
        XCTAssertEqual(page.cursorID, oldestUserMessageInPage?.id)
    }

    func testRecentConversationPairsEmptyDatabase() async throws {
        let db = try makeDB()
        let page = await db.recentConversationPairs(limit: 5)
        XCTAssertEqual(page.pairs.count, 0)
        XCTAssertEqual(page.scannedCount, 0)
        XCTAssertNil(page.cursorID)
    }
}
