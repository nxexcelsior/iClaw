import XCTest
@testable import iClawCore

final class PreFetchSchedulerTests: XCTestCase {

    override func setUp() async throws {
        await ScratchpadCache.shared.reset()
        await PreFetchScheduler.shared.clear()
    }

    override func tearDown() async throws {
        await PreFetchScheduler.shared.stop()
        await PreFetchScheduler.shared.clear()
    }

    // Test PreFetchable mock
    struct MockPreFetchTool: PreFetchable {
        func preFetchEntries() async -> [PreFetchEntry] {
            return [
                PreFetchEntry(
                    cacheKey: "TestTool:default",
                    label: "Test Default",
                    ttl: 3600,
                    toolName: "TestTool",
                    fetch: {
                        return ToolIO(text: "Mock pre-fetch success")
                    }
                )
            ]
        }
    }

    func testRefreshNowPopulatesCache() async throws {
        // Arrange
        let entry = PreFetchEntry(
            cacheKey: "TestKey",
            label: "TestLabel",
            ttl: 3600,
            toolName: "TestTool",
            fetch: {
                return ToolIO(text: "Successful refresh")
            }
        )
        await PreFetchScheduler.shared.register(entry)

        // Assert cache is empty
        let initialCache = await ScratchpadCache.shared.lookup(key: "TestKey")
        XCTAssertNil(initialCache)

        // Act
        await PreFetchScheduler.shared.refreshNow()

        // Assert cache is populated
        let cacheResult = await ScratchpadCache.shared.lookup(key: "TestKey")
        XCTAssertNotNil(cacheResult)
        XCTAssertEqual(cacheResult?.textSummary, "Successful refresh")
    }

    func testRefreshNowSkipsUnexpiredEntries() async throws {
        // Arrange
        var fetchCount = 0
        let entry = PreFetchEntry(
            cacheKey: "TestKeySkipped",
            label: "TestLabelSkipped",
            ttl: 3600,
            toolName: "TestTool",
            fetch: {
                fetchCount += 1
                return ToolIO(text: "First refresh")
            }
        )
        await PreFetchScheduler.shared.register(entry)

        // Populate cache manually to simulate existing unexpired entry
        let existingEntry = ScratchpadCache.Entry(
            toolName: "TestTool",
            textSummary: "Existing data",
            isVerifiedData: false,
            ttl: 3600
        )
        await ScratchpadCache.shared.store(key: "TestKeySkipped", entry: existingEntry)

        // Act
        await PreFetchScheduler.shared.refreshNow()

        // Assert fetch was skipped because cache hit occurred
        XCTAssertEqual(fetchCount, 0, "Fetch should not be called for unexpired entries")

        let cacheResult = await ScratchpadCache.shared.lookup(key: "TestKeySkipped")
        XCTAssertEqual(cacheResult?.textSummary, "Existing data")
    }

    func testRefreshNowHandlesErrors() async throws {
        // Arrange
        let entry = PreFetchEntry(
            cacheKey: "TestKeyError",
            label: "TestLabelError",
            ttl: 3600,
            toolName: "TestTool",
            fetch: {
                return ToolIO(text: "Error text", status: .error)
            }
        )
        await PreFetchScheduler.shared.register(entry)

        // Act
        await PreFetchScheduler.shared.refreshNow()

        // Assert cache remains empty due to error status
        let cacheResult = await ScratchpadCache.shared.lookup(key: "TestKeyError")
        XCTAssertNil(cacheResult, "Cache should not store errored results")
    }

    func testRefreshNowHandlesThrownErrors() async throws {
        // Arrange
        let entry = PreFetchEntry(
            cacheKey: "TestKeyThrow",
            label: "TestLabelThrow",
            ttl: 3600,
            toolName: "TestTool",
            fetch: {
                throw ToolError.resourceNotFound(what: "Test Resource")
            }
        )
        await PreFetchScheduler.shared.register(entry)

        // Act
        await PreFetchScheduler.shared.refreshNow()

        // Assert cache remains empty due to thrown error
        let cacheResult = await ScratchpadCache.shared.lookup(key: "TestKeyThrow")
        XCTAssertNil(cacheResult, "Cache should not store thrown errors")
    }
}
