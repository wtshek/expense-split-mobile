import Testing
import Foundation
@testable import splitwise_2_0

struct GroupWithBalanceTests {

    private static let sampleJSON = """
    {
        "id": "550e8400-e29b-41d4-a716-446655440000",
        "name": "Roommates",
        "description": "Shared apartment expenses",
        "member_count": 3,
        "net_balance": 45.50,
        "currency": "USD"
    }
    """.data(using: .utf8)!

    @Test func testDecodeFromValidJSON() throws {
        let decoder = JSONDecoder()
        let group = try decoder.decode(GroupWithBalance.self, from: Self.sampleJSON)
        #expect(group.id == UUID(uuidString: "550e8400-e29b-41d4-a716-446655440000")!)
        #expect(group.name == "Roommates")
        #expect(group.description == "Shared apartment expenses")
        #expect(group.memberCount == 3)
        #expect(group.netBalance == Decimal(string: "45.50")!)
        #expect(group.currency == "USD")
    }

    @Test func testBalanceStatusReturnsYouAreOwedForPositive() {
        let group = makeGroup(netBalance: Decimal(string: "25.00")!)
        #expect(group.balanceStatus == .youAreOwed)
    }

    @Test func testBalanceStatusReturnsYouOweForNegative() {
        let group = makeGroup(netBalance: Decimal(string: "-10.00")!)
        #expect(group.balanceStatus == .youOwe)
    }

    @Test func testBalanceStatusReturnsSettledForZero() {
        let group = makeGroup(netBalance: Decimal.zero)
        #expect(group.balanceStatus == .settled)
    }

    @Test func testEquatableConformance() {
        let id = UUID()
        let group1 = GroupWithBalance(id: id, name: "Test", description: nil, memberCount: 2, netBalance: 10, currency: "USD")
        let group2 = GroupWithBalance(id: id, name: "Test", description: nil, memberCount: 2, netBalance: 10, currency: "USD")
        #expect(group1 == group2)
    }

    @Test func testDecodeWithNullDescription() throws {
        let json = """
        {
            "id": "550e8400-e29b-41d4-a716-446655440000",
            "name": "Trip",
            "description": null,
            "member_count": 2,
            "net_balance": 0,
            "currency": "CAD"
        }
        """.data(using: .utf8)!
        let decoder = JSONDecoder()
        let group = try decoder.decode(GroupWithBalance.self, from: json)
        #expect(group.description == nil)
    }

    private func makeGroup(netBalance: Decimal) -> GroupWithBalance {
        GroupWithBalance(
            id: UUID(),
            name: "Test Group",
            description: nil,
            memberCount: 2,
            netBalance: netBalance,
            currency: "USD"
        )
    }
}
