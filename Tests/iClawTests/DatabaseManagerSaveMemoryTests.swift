import XCTest
import GRDB
@testable import iClawCore
import Foundation

final class DatabaseManagerSaveMemoryTests: XCTestCase {
    var dbManager: DatabaseManager!

    override func setUpWithError() throws {
        // Run tests in an in-memory database to avoid touching real data
        dbManager = try DatabaseManager(inMemory: true)
    }

    override func tearDownWithError() throws {
        dbManager = nil
    }

    func testSaveMemory_InsertsNewRecordAndAssignsID() async throws {
        let memory = Memory(role: "user", content: "Hello world", created_at: Date(), is_important: false)

        let savedMemory = try await dbManager.saveMemory(memory)

        // Assert ID was assigned
        XCTAssertNotNil(savedMemory.id)
        XCTAssertEqual(savedMemory.role, "user")
        XCTAssertEqual(savedMemory.content, "Hello world")
        XCTAssertEqual(savedMemory.is_important, false)

        // Fetch to confirm it was persisted
        let allMemories = try await dbManager.dbQueue.read { db in
            try Memory.fetchAll(db)
        }

        XCTAssertEqual(allMemories.count, 1)
        XCTAssertEqual(allMemories.first?.id, savedMemory.id)
        XCTAssertEqual(allMemories.first?.content, "Hello world")
    }

    func testSaveMemory_UpdatesExistingRecord() async throws {
        let memory = Memory(role: "user", content: "Original content", created_at: Date(), is_important: false)
        let savedMemory = try await dbManager.saveMemory(memory)

        guard let assignedID = savedMemory.id else {
            XCTFail("Expected ID to be assigned after save")
            return
        }

        // Update the content
        var updatedMemory = savedMemory
        updatedMemory.content = "Updated content"
        updatedMemory.is_important = true

        let savedUpdatedMemory = try await dbManager.saveMemory(updatedMemory)

        // Verify it was updated, not duplicated
        XCTAssertEqual(savedUpdatedMemory.id, assignedID)
        XCTAssertEqual(savedUpdatedMemory.content, "Updated content")
        XCTAssertEqual(savedUpdatedMemory.is_important, true)

        let allMemories = try await dbManager.dbQueue.read { db in
            try Memory.fetchAll(db)
        }

        XCTAssertEqual(allMemories.count, 1)
        XCTAssertEqual(allMemories.first?.id, assignedID)
        XCTAssertEqual(allMemories.first?.content, "Updated content")
        XCTAssertEqual(allMemories.first?.is_important, true)
    }
}
