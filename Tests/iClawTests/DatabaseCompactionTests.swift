import XCTest
import GRDB
@testable import iClawCore

@MainActor
final class DatabaseCompactionTests: XCTestCase {

    private func makeDB() throws -> DatabaseManager {
        try DatabaseManager(inMemory: true)
    }

    private func insertMemories(db: DatabaseManager, count: Int, role: String = "user", isImportant: Bool = false, contentGenerator: (Int) -> String = { "Content \($0)" }) async throws {
        for i in 0..<count {
            // Using different dates to ensure deterministic sorting by created_at
            let date = Date().addingTimeInterval(TimeInterval(i - count))
            let memory = Memory(id: nil, role: role, content: contentGenerator(i), embedding: nil, created_at: date, is_important: isImportant)
            _ = try await db.saveMemory(memory)
        }
    }

    func testNoCompactionUnderThreshold() async throws {
        let db = try makeDB()
        // Insert a few small memories (well under 3500 tokens)
        try await insertMemories(db: db, count: 5)

        let summarizerCalled = AtomicCounter()
        try await db.compactMemoriesIfNeeded(summarizer: { _ in
            summarizerCalled.increment()
            return "summary"
        })

        XCTAssertEqual(summarizerCalled.value, 0, "Summarizer should not be called when under threshold")

        let count = try await db.dbQueue.read { db in
            try Memory.fetchCount(db)
        }
        XCTAssertEqual(count, 5, "No memories should be deleted")
    }

    func testCompactionTriggeredOverThreshold() async throws {
        let db = try makeDB()

        // 3500 tokens is roughly 2500 words with TokenEstimator (~1.4 tokens per word)
        // Each memory here will have ~300 words, so 12 memories ≈ 3600 words ≈ 5000 tokens
        let largeContent = String(repeating: "word ", count: 300)
        try await insertMemories(db: db, count: 12, contentGenerator: { _ in largeContent })

        let capturedText = CapturedPrompt()
        try await db.compactMemoriesIfNeeded(summarizer: { text in
            capturedText.set(text)
            return "This is a summary."
        })

        XCTAssertFalse(capturedText.value.isEmpty, "Summarizer should be called when over threshold")

        let allMemories = try await db.dbQueue.read { db in
            try Memory.fetchAll(db)
        }

        // 12 initial - 10 summarized + 1 summary = 3 memories total
        XCTAssertEqual(allMemories.count, 3)

        let summaryMemory = allMemories.first { $0.role == "system" && $0.content.contains("Summary of past interactions") }
        XCTAssertNotNil(summaryMemory)
        XCTAssertTrue(summaryMemory?.is_important ?? false)
        XCTAssertEqual(summaryMemory?.content, "Summary of past interactions: This is a summary.")
    }

    func testCompactionSelectsOldestNonImportant() async throws {
        let db = try makeDB()

        // Insert 5 "important" memories (should be preserved)
        try await insertMemories(db: db, count: 5, isImportant: true, contentGenerator: { "Important \($0)" })

        // Insert 15 non-important memories (oldest 10 should be summarized)
        // We make them large enough to trigger compaction
        let largeContent = String(repeating: "word ", count: 300)
        try await insertMemories(db: db, count: 15, isImportant: false, contentGenerator: { "Normal \($0) " + largeContent })

        let capturedText = CapturedPrompt()
        try await db.compactMemoriesIfNeeded(summarizer: { text in
            capturedText.set(text)
            return "summary"
        })

        XCTAssertFalse(capturedText.value.isEmpty)

        // Check captured text contains oldest normal memories (Normal 0 to Normal 9)
        for i in 0..<10 {
            XCTAssertTrue(capturedText.value.contains("Normal \(i)"), "Should contain Normal \(i)")
        }
        for i in 10..<15 {
            XCTAssertFalse(capturedText.value.contains("Normal \(i)"), "Should NOT contain Normal \(i)")
        }

        let allMemories = try await db.dbQueue.read { db in
            try Memory.fetchAll(db)
        }

        // 5 important + (15 - 10) normal + 1 summary = 11 memories
        XCTAssertEqual(allMemories.count, 11)

        // Verify all important memories are still there
        for i in 0..<5 {
            XCTAssertTrue(allMemories.contains { $0.content == "Important \(i)" })
        }

        // Verify remaining normal memories
        for i in 10..<15 {
            XCTAssertTrue(allMemories.contains { $0.content.contains("Normal \(i)") })
        }
    }

    func testCompactionWhenNothingToSummarize() async throws {
        let db = try makeDB()

        // All memories are important, so none can be summarized
        let largeContent = String(repeating: "word ", count: 500)
        try await insertMemories(db: db, count: 10, isImportant: true, contentGenerator: { _ in largeContent })

        let summarizerCalled = AtomicCounter()
        try await db.compactMemoriesIfNeeded(summarizer: { _ in
            summarizerCalled.increment()
            return "summary"
        })

        XCTAssertEqual(summarizerCalled.value, 0, "Summarizer should not be called if no non-important memories exist")

        let count = try await db.dbQueue.read { db in
            try Memory.fetchCount(db)
        }
        XCTAssertEqual(count, 10, "No memories should be deleted")
    }
}
