//
//  Slayken_Gekitotsu_ClashApp.swift
//  Slayken Gekitotsu Clash
//
//  Created by Tufan Cakir on 29.03.26.
//

import SwiftData
import SwiftUI

@main
struct Slayken_Gekitotsu_ClashApp: App {

    @StateObject private var gameState = GameState()
    @StateObject private var network = NetworkMonitor.shared

    @State private var showSplash = true

    private let splashDuration: Double = 1.6
    private let transitionDuration: Double = 0.6

    init() {
        if AudioManager.shared.musicEnabled {
            AudioManager.shared.playMenuMusic()
        }
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                Color.black.ignoresSafeArea()

                if !network.isConnected {

                    ConnectionRequiredView(
                        message:
                            "SLAYKEN GENKITOTSU CLASH requires an internet connection."
                    )
                    .transition(.opacity)

                } else if showSplash {

                    SplashView()
                        .transition(.opacity)
                        .zIndex(10)

                } else {

                    RootView()
                        .environmentObject(gameState)
                        .transition(.opacity)
                        .zIndex(0)
                }
            }
            .onAppear(perform: startSplashTimer)
            .animation(
                .easeInOut(duration: transitionDuration),
                value: showSplash
            )
        }
        .modelContainer(for: PlayerWallet.self)
    }

    // MARK: - Splash Control
    private func startSplashTimer() {
        guard showSplash else { return }

        DispatchQueue.main.asyncAfter(deadline: .now() + splashDuration) {
            withAnimation {
                showSplash = false
            }
        }
    }
}
