import Foundation

enum SupabaseConfig {
    static var supabaseURL: String {
        guard let value = ProcessInfo.processInfo.environment["SUPABASE_URL"], !value.isEmpty else {
            fatalError("SUPABASE_URL environment variable is not set")
        }
        return value
    }

    static var supabaseAnonKey: String {
        guard let value = ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"], !value.isEmpty else {
            fatalError("SUPABASE_ANON_KEY environment variable is not set")
        }
        return value
    }
}
