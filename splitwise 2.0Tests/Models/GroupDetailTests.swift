import Testing
import Foundation
@testable import splitwise_2_0

struct GroupDetailTests {

    private static let sampleJSON = """
    {
        "group": {
            "id": "550e8400-e29b-41d4-a716-446655440000",
            "name": "Roommates",
            "description": "Shared apartment",
            "created_at": "2026-01-15T10:30:00+00:00"
        },
        "members": [
            {
                "user_id": "660e8400-e29b-41d4-a716-446655440000",
                "display_name": "Alice",
                "avatar_url": "https://example.com/alice.jpg",
                "balance_with_user": 25.50
            },
            {
                "user_id": "770e8400-e29b-41d4-a716-446655440000",
                "display_name": "Bob",
                "avatar_url": null,
                "balance_with_user": -10.00
            }
        ],
        "recent_transactions": [
            {
                "id": "880e8400-e29b-41d4-a716-446655440000",
                "paid_by": "660e8400-e29b-41d4-a716-446655440000",
                "paid_by_name": "Alice",
                "paid_by_avatar": null,
                "amount": 50.00,
                "description": "Groceries",
                "date": "2026-02-01",
                "category": "food",
                "split_type": "equal",
                "your_share": 25.00,
                "is_payer": true
            }
        ],
        "total_balance": 15.50
    }
    """.data(using: .utf8)!

    @Test func testDecodeGroupDetailFromValidJSON() throws {
        let decoder = JSONDecoder()
        let detail = try decoder.decode(GroupDetail.self, from: Self.sampleJSON)
        #expect(detail.group.name == "Roommates")
        #expect(detail.members.count == 2)
        #expect(detail.recentTransactions.count == 1)
        #expect(detail.totalBalance == Decimal(string: "15.50")!)
    }

    @Test func testMemberBalanceIdentifiableUsesUserId() throws {
        let decoder = JSONDecoder()
        let detail = try decoder.decode(GroupDetail.self, from: Self.sampleJSON)
        let alice = detail.members[0]
        #expect(alice.id == UUID(uuidString: "660e8400-e29b-41d4-a716-446655440000")!)
    }

    @Test func testMemberWithPositiveBalanceOwesYou() throws {
        let decoder = JSONDecoder()
        let detail = try decoder.decode(GroupDetail.self, from: Self.sampleJSON)
        let alice = detail.members[0]
        #expect(alice.balanceWithUser > 0)
    }

    @Test func testMemberWithNegativeBalanceYouOwe() throws {
        let decoder = JSONDecoder()
        let detail = try decoder.decode(GroupDetail.self, from: Self.sampleJSON)
        let bob = detail.members[1]
        #expect(bob.balanceWithUser < 0)
    }

    @Test func testGroupInfoDateDecoding() throws {
        let decoder = JSONDecoder()
        let detail = try decoder.decode(GroupDetail.self, from: Self.sampleJSON)
        #expect(detail.group.createdAt != nil)
    }

    @Test func testGroupInfoDescription() throws {
        let decoder = JSONDecoder()
        let detail = try decoder.decode(GroupDetail.self, from: Self.sampleJSON)
        #expect(detail.group.description == "Shared apartment")
    }
}
