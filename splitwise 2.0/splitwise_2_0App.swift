//
//  splitwise_2_0App.swift
//  splitwise 2.0
//
//  Created by Shek Wing Tung on 2026-01-26.
//

import SwiftUI
import Supabase

@main
struct splitwise_2_0App: App {
    var body: some Scene {
        WindowGroup {
            AuthRootView()
                .onOpenURL { url in
                    Task {
                        try? await supabase.auth.session(from: url)
                    }
                }
        }
    }
}
