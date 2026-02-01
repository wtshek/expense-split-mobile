import Foundation
import Supabase

let supabase = SupabaseClient(
    supabaseURL: URL(string: SupabaseConfig.supabaseURL)!,
    supabaseKey: SupabaseConfig.supabaseAnonKey,
    options: .init(
        auth: .init(
            redirectToURL: URL(string: "WT-Shek.splitwise-2-0://auth-callback")
        )
    )
)
