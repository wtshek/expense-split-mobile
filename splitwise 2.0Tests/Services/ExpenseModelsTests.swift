import Testing
import Foundation
@testable import splitwise_2_0

struct ExpenseModelsTests {

    @Test func personalExpenseRequestEncodesToCorrectKeys() throws {
        let request = PersonalExpenseRequest(
            p_user_id: "abc-123",
            p_amount: 42.50,
            p_category: "Food & Dining",
            p_description: "Lunch",
            p_date: "2025-01-15",
            p_currency: "USD",
            p_category_id: "cat-uuid-123"
        )
        let data = try JSONEncoder().encode(request)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]

        #expect(json["p_user_id"] as? String == "abc-123")
        #expect(json["p_amount"] as? Double == 42.50)
        #expect(json["p_category"] as? String == "Food & Dining")
        #expect(json["p_description"] as? String == "Lunch")
        #expect(json["p_date"] as? String == "2025-01-15")
        #expect(json["p_currency"] as? String == "USD")
        #expect(json["p_category_id"] as? String == "cat-uuid-123")
    }

    @Test func splitParticipantWithPercentageEncodesCorrectly() throws {
        let participant = SplitParticipant(
            user_id: "user-456",
            percentage: 33.33,
            amount: nil
        )
        let data = try JSONEncoder().encode(participant)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]

        #expect(json["user_id"] as? String == "user-456")
        #expect(json["percentage"] as? Double == 33.33)
    }

    @Test func splitParticipantWithAmountEncodesCorrectly() throws {
        let participant = SplitParticipant(
            user_id: "user-456",
            percentage: nil,
            amount: 50.0
        )
        let data = try JSONEncoder().encode(participant)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]

        #expect(json["user_id"] as? String == "user-456")
        #expect(json["amount"] as? Double == 50.0)
    }

    @Test func splitParticipantOnlyUserIdEncodesCorrectly() throws {
        let participant = SplitParticipant(
            user_id: "user-456",
            percentage: nil,
            amount: nil
        )
        let data = try JSONEncoder().encode(participant)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]

        #expect(json["user_id"] as? String == "user-456")
    }

    @Test func splitExpenseRequestEncodesToCorrectKeys() throws {
        let participants = [
            SplitParticipant(user_id: "user-1", percentage: 50.0, amount: nil),
            SplitParticipant(user_id: "user-2", percentage: 50.0, amount: nil)
        ]
        let request = SplitExpenseRequest(
            p_user_id: "abc-123",
            p_amount: 100.0,
            p_category: "Entertainment",
            p_description: "Movie tickets",
            p_date: "2025-02-20",
            p_currency: "USD",
            p_split_type: "equal",
            p_participants: participants,
            p_group_id: "group-1"
        )
        let data = try JSONEncoder().encode(request)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]

        #expect(json["p_user_id"] as? String == "abc-123")
        #expect(json["p_amount"] as? Double == 100.0)
        #expect(json["p_category"] as? String == "Entertainment")
        #expect(json["p_description"] as? String == "Movie tickets")
        #expect(json["p_date"] as? String == "2025-02-20")
        #expect(json["p_currency"] as? String == "USD")
        #expect(json["p_split_type"] as? String == "equal")
        #expect(json["p_group_id"] as? String == "group-1")

        let encodedParticipants = json["p_participants"] as? [[String: Any]]
        #expect(encodedParticipants?.count == 2)
        #expect(encodedParticipants?[0]["user_id"] as? String == "user-1")
        #expect(encodedParticipants?[0]["percentage"] as? Double == 50.0)
    }

    @Test func personalExpenseRequestKeyCount() throws {
        let request = PersonalExpenseRequest(
            p_user_id: "id",
            p_amount: 1.0,
            p_category: "Other",
            p_description: "test",
            p_date: "2025-01-01",
            p_currency: "USD",
            p_category_id: "cat-id"
        )
        let data = try JSONEncoder().encode(request)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        #expect(json.keys.count == 7)
    }

    @Test func splitExpenseRequestKeyCount() throws {
        let request = SplitExpenseRequest(
            p_user_id: "id",
            p_amount: 1.0,
            p_category: "Other",
            p_description: "test",
            p_date: "2025-01-01",
            p_currency: "USD",
            p_split_type: "equal",
            p_participants: [],
            p_group_id: "group-1"
        )
        let data = try JSONEncoder().encode(request)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        #expect(json.keys.count == 9)
    }

    @Test func batchPersonalExpenseItemEncodesCorrectly() throws {
        let item = BatchPersonalExpenseItem(
            amount: 25.50,
            category: "Food & Dining",
            description: "Lunch",
            date: "2025-03-15",
            currency: "USD",
            category_id: "cat-uuid"
        )
        let data = try JSONEncoder().encode(item)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]

        #expect(json["amount"] as? Double == 25.50)
        #expect(json["category"] as? String == "Food & Dining")
        #expect(json["description"] as? String == "Lunch")
        #expect(json["date"] as? String == "2025-03-15")
        #expect(json["currency"] as? String == "USD")
        #expect(json["category_id"] as? String == "cat-uuid")
        #expect(json.keys.count == 6)
    }

    @Test func batchPersonalExpenseRequestEncodesCorrectly() throws {
        let items = [
            BatchPersonalExpenseItem(amount: 10.0, category: "Food & Dining", description: "Coffee", date: "2025-03-15", currency: "USD", category_id: nil),
            BatchPersonalExpenseItem(amount: 20.0, category: "Transportation", description: "Uber", date: "2025-03-15", currency: "USD", category_id: nil)
        ]
        let request = BatchPersonalExpenseRequest(
            p_user_id: "abc-123",
            p_expenses: items
        )
        let data = try JSONEncoder().encode(request)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]

        #expect(json["p_user_id"] as? String == "abc-123")
        let expenses = json["p_expenses"] as? [[String: Any]]
        #expect(expenses?.count == 2)
        #expect(expenses?[0]["amount"] as? Double == 10.0)
        #expect(expenses?[0]["category"] as? String == "Food & Dining")
        #expect(expenses?[1]["amount"] as? Double == 20.0)
        #expect(json.keys.count == 2)
    }

    @Test func batchSplitExpenseItemEncodesCorrectly() throws {
        let participants = [
            SplitParticipant(user_id: "user-1", percentage: nil, amount: nil),
            SplitParticipant(user_id: "user-2", percentage: nil, amount: nil)
        ]
        let item = BatchSplitExpenseItem(
            amount: 50.0,
            category: "Entertainment",
            description: "Movie",
            split_type: "equal",
            participants: participants,
            category_id: nil
        )
        let data = try JSONEncoder().encode(item)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]

        #expect(json["amount"] as? Double == 50.0)
        #expect(json["category"] as? String == "Entertainment")
        #expect(json["description"] as? String == "Movie")
        #expect(json["split_type"] as? String == "equal")
        let encodedParticipants = json["participants"] as? [[String: Any]]
        #expect(encodedParticipants?.count == 2)
        #expect(json.keys.count == 5)
    }

    @Test func batchSplitExpenseRequestEncodesCorrectly() throws {
        let participants1 = [
            SplitParticipant(user_id: "user-1", percentage: nil, amount: nil),
            SplitParticipant(user_id: "user-2", percentage: nil, amount: nil)
        ]
        let participants2 = [
            SplitParticipant(user_id: "user-1", percentage: 60.0, amount: nil),
            SplitParticipant(user_id: "user-2", percentage: 40.0, amount: nil)
        ]
        let items = [
            BatchSplitExpenseItem(amount: 30.0, category: "Food & Dining", description: "Dinner", split_type: "equal", participants: participants1, category_id: nil),
            BatchSplitExpenseItem(amount: 15.0, category: "Entertainment", description: "Dessert", split_type: "percentage", participants: participants2, category_id: nil)
        ]
        let request = BatchSplitExpenseRequest(
            p_user_id: "abc-123",
            p_date: "2025-03-15",
            p_currency: "USD",
            p_group_id: "group-1",
            p_expenses: items
        )
        let data = try JSONEncoder().encode(request)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]

        #expect(json["p_user_id"] as? String == "abc-123")
        #expect(json["p_date"] as? String == "2025-03-15")
        #expect(json["p_currency"] as? String == "USD")
        #expect(json["p_group_id"] as? String == "group-1")
        let expenses = json["p_expenses"] as? [[String: Any]]
        #expect(expenses?.count == 2)
        #expect(expenses?[0]["amount"] as? Double == 30.0)
        #expect(expenses?[0]["split_type"] as? String == "equal")
        #expect(expenses?[1]["split_type"] as? String == "percentage")
        let item2Participants = expenses?[1]["participants"] as? [[String: Any]]
        #expect(item2Participants?.count == 2)
        #expect(item2Participants?[0]["percentage"] as? Double == 60.0)
        #expect(json.keys.count == 5)
    }
}
