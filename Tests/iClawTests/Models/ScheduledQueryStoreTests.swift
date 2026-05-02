import Foundation
import Testing
@testable import iClawCore

@Suite("ScheduledQueryStore Tests")
struct ScheduledQueryStoreTests {

    // Clear out the database before each test
    init() async throws {
        try await DatabaseManager.shared.dbQueue.write { db in
            _ = try ScheduledQuery.deleteAll(db)
        }
    }

    @Test("Successful creation of automation")
    func successfulCreation() async throws {
        let query = ScheduledQuery(
            query: "check AAPL",
            intervalSeconds: 3600,
            nextRunDate: Date(),
            label: "AAPL Hourly"
        )

        let created = try await ScheduledQueryStore.shared.create(query)

        #expect(created.id != nil)
        #expect(created.query == "check AAPL")
        #expect(created.intervalSeconds == 3600)
        #expect(created.label == "AAPL Hourly")
        #expect(created.isActive == true)

        let activeCount = await ScheduledQueryStore.shared.activeCount()
        #expect(activeCount == 1)
    }

    @Test("Creation fails when max automations limit is reached")
    func creationFailsWhenLimitReached() async throws {
        let maxAutomations = AppConfig.maxActiveAutomations

        // Fill up to the limit
        for i in 0..<maxAutomations {
            let query = ScheduledQuery(
                query: "query \(i)",
                intervalSeconds: 3600,
                nextRunDate: Date(),
                label: "Automation \(i)"
            )
            _ = try await ScheduledQueryStore.shared.create(query)
        }

        // Ensure we hit the active count
        let activeCount = await ScheduledQueryStore.shared.activeCount()
        #expect(activeCount == maxAutomations)

        // Attempting to create one more should throw
        let extraQuery = ScheduledQuery(
            query: "one more",
            intervalSeconds: 3600,
            nextRunDate: Date(),
            label: "Extra Automation"
        )

        await #expect(throws: AutomationError.limitReached) {
            _ = try await ScheduledQueryStore.shared.create(extraQuery)
        }
    }
}
