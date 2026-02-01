import Testing
import Foundation
@testable import splitwise_2_0

struct SplitMethodTests {

    @Test func equalDisplayName() {
        #expect(SplitMethod.equal.displayName == "Equal")
    }

    @Test func exactDisplayName() {
        #expect(SplitMethod.exact.displayName == "Exact Amounts")
    }

    @Test func percentageDisplayName() {
        #expect(SplitMethod.percentage.displayName == "Percentage")
    }

    @Test func allCasesExist() {
        let allCases: [SplitMethod] = [.equal, .exact, .percentage]
        #expect(allCases.count == 3)
    }

    @Test func splitMethodIsCaseIterable() {
        #expect(SplitMethod.allCases.count == 3)
    }

    @Test func splitMethodIsIdentifiable() {
        let method = SplitMethod.equal
        #expect(method.id == method)
    }

    @Test func equalApiName() {
        #expect(SplitMethod.equal.apiName == "equal")
    }

    @Test func exactApiName() {
        #expect(SplitMethod.exact.apiName == "exact")
    }

    @Test func percentageApiName() {
        #expect(SplitMethod.percentage.apiName == "percentage")
    }
}
