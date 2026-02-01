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
            p_currency: "USD"
        )
        let data = try JSONEncoder().encode(request)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]

        #expect(json["p_user_id"] as? String == "abc-123")
        #expect(json["p_amount"] as? Double == 42.50)
        #expect(json["p_category"] as? String == "Food & Dining")
        #expect(json["p_description"] as? String == "Lunch")
        #expect(json["p_date"] as? String == "2025-01-15")
        #expect(json["p_currency"] as? String == "USD")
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
            p_participants: participants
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
            p_currency: "USD"
        )
        let data = try JSONEncoder().encode(request)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        #expect(json.keys.count == 6)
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
            p_participants: []
        )
        let data = try JSONEncoder().encode(request)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        #expect(json.keys.count == 8)
    }
}
