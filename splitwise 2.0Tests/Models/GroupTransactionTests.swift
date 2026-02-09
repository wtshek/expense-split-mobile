import Testing
import Foundation
@testable import splitwise_2_0

struct GroupTransactionTests {

    private static let sampleTransactionJSON = """
    {
        "id": "880e8400-e29b-41d4-a716-446655440000",
        "paid_by": "660e8400-e29b-41d4-a716-446655440000",
        "paid_by_name": "Alice",
        "paid_by_avatar": "https://example.com/alice.jpg",
        "amount": 50.00,
        "description": "Groceries",
        "date": "2026-02-01",
        "category": "food",
        "split_type": "equal",
        "your_share": 25.00,
        "is_payer": false
    }
    """.data(using: .utf8)!

    private static let sampleResponseJSON = """
    {
        "transactions": [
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
                "is_payer": false
            },
            {
                "id": "990e8400-e29b-41d4-a716-446655440000",
                "paid_by": "550e8400-e29b-41d4-a716-446655440000",
                "paid_by_name": "You",
                "paid_by_avatar": null,
                "amount": 30.00,
                "description": "Movie tickets",
                "date": "2026-01-28",
                "category": "entertainment",
                "split_type": "equal",
                "your_share": 10.00,
                "is_payer": true
            }
        ],
        "has_more": true,
        "total_count": 47
    }
    """.data(using: .utf8)!

    @Test func testDecodeTransactionFromJSON() throws {
        let decoder = JSONDecoder()
        let transaction = try decoder.decode(GroupTransaction.self, from: Self.sampleTransactionJSON)
        #expect(transaction.id == UUID(uuidString: "880e8400-e29b-41d4-a716-446655440000")!)
        #expect(transaction.paidByName == "Alice")
        #expect(transaction.amount == Decimal(string: "50.00")!)
        #expect(transaction.description == "Groceries")
        #expect(transaction.category == "food")
    }

    @Test func testDecodePaginatedResponse() throws {
        let decoder = JSONDecoder()
        let response = try decoder.decode(GroupTransactionsResponse.self, from: Self.sampleResponseJSON)
        #expect(response.transactions.count == 2)
        #expect(response.hasMore == true)
        #expect(response.totalCount == 47)
    }

    @Test func testIsPayerFlag() throws {
        let decoder = JSONDecoder()
        let response = try decoder.decode(GroupTransactionsResponse.self, from: Self.sampleResponseJSON)
        #expect(response.transactions[0].isPayer == false)
        #expect(response.transactions[1].isPayer == true)
    }

    @Test func testHasMorePagination() throws {
        let decoder = JSONDecoder()
        let response = try decoder.decode(GroupTransactionsResponse.self, from: Self.sampleResponseJSON)
        #expect(response.hasMore == true)
    }

    @Test func testTotalCountIsOptional() throws {
        let json = """
        {
            "transactions": [],
            "has_more": false,
            "total_count": null
        }
        """.data(using: .utf8)!
        let decoder = JSONDecoder()
        let response = try decoder.decode(GroupTransactionsResponse.self, from: json)
        #expect(response.totalCount == nil)
    }

    @Test func testTransactionEquatable() {
        let id = UUID()
        let t1 = GroupTransaction(
            id: id, paidBy: UUID(), paidByName: "Alice", paidByAvatar: nil,
            amount: 50, description: "Test", date: "2026-01-01", category: "food",
            splitType: "equal", yourShare: 25, isPayer: false
        )
        let t2 = GroupTransaction(
            id: id, paidBy: t1.paidBy, paidByName: "Alice", paidByAvatar: nil,
            amount: 50, description: "Test", date: "2026-01-01", category: "food",
            splitType: "equal", yourShare: 25, isPayer: false
        )
        #expect(t1 == t2)
    }
}
