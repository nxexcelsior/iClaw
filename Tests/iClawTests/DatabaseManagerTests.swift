import XCTest
import GRDB
@testable import iClawCore

final class DatabaseManagerTests: XCTestCase {

    var dbManager: DatabaseManager!

    override func setUp() async throws {
        TestLocationSetup.install()
        dbManager = try DatabaseManager(inMemory: true)
    }

    override func tearDown() async throws {
        try await dbManager.dbQueue.write { db in
            try Memory.deleteAll(db)
        }
    }

    func testSaveMemory() async throws {
        // Arrange
        let memory = Memory(role: "user", content: "Test memory content", created_at: Date(), is_important: false)

        // Act
        let savedMemory = try await dbManager.saveMemory(memory)

        // Assert
        XCTAssertNotNil(savedMemory.id, "Saved memory should have an ID")
        XCTAssertEqual(savedMemory.role, "user")
        XCTAssertEqual(savedMemory.content, "Test memory content")
        XCTAssertEqual(savedMemory.is_important, false)

        // Verify it was actually saved in the database
        let fetchedMemory = try await dbManager.dbQueue.read { db in
            try Memory.fetchOne(db, key: savedMemory.id)
        }
        XCTAssertNotNil(fetchedMemory)
        XCTAssertEqual(fetchedMemory?.content, "Test memory content")
    }
}
