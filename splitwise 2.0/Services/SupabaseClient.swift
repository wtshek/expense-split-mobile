import Foundation
import Supabase

let supabase = SupabaseClient(
    supabaseURL: URL(string: SupabaseConfig.supabaseURL)!,
    supabaseKey: SupabaseConfig.supabaseAnonKey,
    options: .init(
        auth: .init(
            storage: KeychainLocalStorage(service: "WT-Shek.splitwise-2-0"),
            redirectToURL: URL(string: "WT-Shek.splitwise-2-0://auth-callback"),
            emitLocalSessionAsInitialSession: true
        )
    )
)
