import XCTest
@testable import iClawCore

final class PreFetchSchedulerTests: XCTestCase {

    override func tearDown() async throws {
        // Stop the shared scheduler just in case, though we instantiate our own locally.
        await PreFetchScheduler.shared.stop()
    }

    func testInitialization() async throws {
        let scheduler = PreFetchScheduler()
        let count = await scheduler.registrationCount
        XCTAssertEqual(count, 0)
    }

    func testStartAndStop() async throws {
        let scheduler = PreFetchScheduler()

        let fetchCount = AtomicCounter() // This class exists in E2ETestHelpers.swift

        // TTL must be 0 so that it is always stale and runs on every tick
        let entry = PreFetchEntry(
            cacheKey: "Test:Stop",
            label: "TestStop",
            ttl: 0,
            toolName: "testTool"
        ) {
            fetchCount.increment()
            return ToolIO(text: "done", status: .ok)
        }

        await scheduler.register(entry)

        // Start the scheduler with a short but robust interval
        await scheduler.start(interval: 0.1)

        // Wait long enough for the initial run and potentially a timer fire
        try await Task.sleep(nanoseconds: 300_000_000) // 300ms

        // Stop the scheduler
        await scheduler.stop()

        // Record the count immediately after stopping
        let countAtStop = fetchCount.value

        // Ensure it ran at least once
        XCTAssertGreaterThan(countAtStop, 0)

        // Wait significantly longer to ensure it actually stopped
        try await Task.sleep(nanoseconds: 500_000_000) // 500ms

        // Count should not have incremented since stopped
        XCTAssertEqual(fetchCount.value, countAtStop)
    }
}
