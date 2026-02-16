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
    @StateObject private var authViewModel = AuthViewModel()

    init() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .white
        appearance.shadowColor = .clear

        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
    }

    var body: some Scene {
        WindowGroup {
            AuthRootView(viewModel: authViewModel)
                .preferredColorScheme(.light)
                .onOpenURL { url in
                    Task {
                        do {
                            try await supabase.auth.session(from: url)
                        } catch {
                            // session failed
                        }
                    }
                }
                .task {
                    for await (event, _) in supabase.auth.authStateChanges {
                        if event == .passwordRecovery {
                            await MainActor.run {
                                authViewModel.handlePasswordRecovery()
                            }
                        }
                    }
                }
        }
    }
}
