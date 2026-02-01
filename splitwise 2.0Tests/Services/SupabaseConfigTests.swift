import Testing
import Foundation
@testable import splitwise_2_0

struct SupabaseConfigTests {

    @Test func supabaseURLReadsFromEnvironment() {
        let value = ProcessInfo.processInfo.environment["SUPABASE_URL"]
        #expect(value != nil, "SUPABASE_URL environment variable must be set")
        #expect(value?.isEmpty == false, "SUPABASE_URL must not be empty")
    }

    @Test func supabaseURLIsValidURL() {
        let value = ProcessInfo.processInfo.environment["SUPABASE_URL"] ?? ""
        let url = URL(string: value)
        #expect(url != nil, "SUPABASE_URL must be a valid URL")
    }

    @Test func supabaseURLUsesHTTPS() {
        let value = ProcessInfo.processInfo.environment["SUPABASE_URL"] ?? ""
        let url = URL(string: value)
        #expect(url?.scheme == "https", "SUPABASE_URL must use HTTPS")
    }

    @Test func supabaseAnonKeyReadsFromEnvironment() {
        let value = ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"]
        #expect(value != nil, "SUPABASE_ANON_KEY environment variable must be set")
        #expect(value?.isEmpty == false, "SUPABASE_ANON_KEY must not be empty")
    }
}
