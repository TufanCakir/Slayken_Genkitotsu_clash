//
//  RootView.swift
//  Slayken Gekitotsu Clash
//
//  Created by Tufan Cakir on 29.03.26.
//

import SwiftUI

struct RootView: View {
    private struct FooterTab: Identifiable {
        let item: HomeMenuItem
        let systemName: String
        let title: String

        var id: HomeMenuItem { item }
    }

    private enum Layout {
        static let topPlateCornerRadius: CGFloat = 14
        static let topSegmentCornerRadius: CGFloat = 10
        static let footerButtonSize: CGFloat = 54
    }

    @EnvironmentObject var gameState: GameState
    @StateObject private var globalChrome = GlobalChromeState(isEnabled: true)

    private let footerTabs: [FooterTab] = [
        FooterTab(item: .story, systemName: "house.fill", title: "HOME"),
        FooterTab(item: .skin, systemName: "rectangle.stack.fill", title: "CARD"),
        FooterTab(
            item: .summon,
            systemName: "sparkles.rectangle.stack.fill",
            title: "SUMMON"
        ),
        FooterTab(item: .shop, systemName: "cart.fill", title: "SHOP"),
        FooterTab(
            item: .options,
            systemName: "arrow.left.arrow.right.circle.fill",
            title: "EXCHANGE"
        ),
    ]

    var body: some View {
        let baseContent = ZStack {
            AppBackgroundView(theme: activeTheme)
                .ignoresSafeArea()

            GameView()
                .environmentObject(globalChrome)
        }

        baseContent
            .safeAreaInset(edge: .top, spacing: 0) {
                if showsGlobalChrome {
                    globalHeader
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if showsGlobalChrome {
                    globalFooter
                }
            }
    }

    private var activeTheme: BackgroundTheme {
        BackgroundThemeService.theme(
            for: gameState.wallet?.selectedBackgroundThemeID
        )
    }

    private var showsGlobalChrome: Bool {
        gameState.screen != .versus
    }

    private var globalHeader: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.10, green: 0.11, blue: 0.16).opacity(0.98),
                    Color(red: 0.04, green: 0.05, blue: 0.08).opacity(0.98),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Color.white.opacity(0.08))
                    .frame(height: 1)
            }

            HStack(spacing: 8) {
                compactCurrencyPlate(
                    icon: "icon_coin",
                    value: gameState.wallet?.coins ?? 0,
                    accent: Color(red: 0.99, green: 0.81, blue: 0.2)
                )

                metallicMemberPlate

                compactCurrencyPlate(
                    icon: "icon_crystal",
                    value: gameState.wallet?.crystals ?? 0,
                    accent: .cyan
                )

                compactCurrencyPlate(
                    icon: "icon_shard",
                    value: gameState.wallet?.shards ?? 0,
                    accent: .orange
                )
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
            .padding(.bottom, 8)

            if gameState.showsBackButton {
                HStack {
                    rootBackButton
                    Spacer()
                }
                .padding(.horizontal, 14)
                .padding(.top, 6)
            }
        }
    }

    private func compactCurrencyPlate(
        icon: String,
        value: Int,
        accent: Color
    ) -> some View {
        HStack(spacing: 8) {
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(width: 14, height: 14)
                .shadow(color: accent.opacity(0.5), radius: 5)

            Text("\(value)")
                .font(.system(size: 12, weight: .black, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: Layout.topSegmentCornerRadius)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.16),
                            Color.black.opacity(0.28),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(
                        cornerRadius: Layout.topSegmentCornerRadius
                    )
                    .stroke(accent.opacity(0.4), lineWidth: 1)
                )
        )
    }

    private var metallicMemberPlate: some View {
        VStack(spacing: 2) {
            Text("Member457v")
                .font(.system(size: 10, weight: .black, design: .rounded))
                .tracking(0.6)
                .foregroundStyle(.white)

            Text(screenTitle)
                .font(.system(size: 7, weight: .bold, design: .rounded))
                .tracking(1.6)
                .foregroundStyle(.white.opacity(0.58))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: Layout.topPlateCornerRadius)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.24),
                            Color(red: 0.32, green: 0.35, blue: 0.43).opacity(
                                0.9
                            ),
                            Color.black.opacity(0.18),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: Layout.topPlateCornerRadius)
                        .stroke(Color.white.opacity(0.18), lineWidth: 1)
                )
        )
        .shadow(color: .white.opacity(0.08), radius: 6, y: 2)
    }

    private var rootBackButton: some View {
        Button {
            gameState.goBack()
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 14, weight: .black))
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(
                    Circle()
                        .fill(Color.black.opacity(0.58))
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.14), lineWidth: 1)
                        )
                )
        }
        .buttonStyle(.plain)
        .shadow(color: .white.opacity(0.12), radius: 6)
    }

    private var globalFooter: some View {
        return VStack {
            footerBackground

            HStack(alignment: .bottom, spacing: 10) {
                ForEach(footerTabs) { tab in
                    footerTabButton(tab)
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 8)
            .padding(.bottom, 6)
        }
    }

    private var footerBackground: some View {
        VStack {
            Circle()
                .fill(Color.yellow.opacity(0.08))
                .frame(width: 240, height: 140)
                .blur(radius: 18)
                .offset(y: -10)

            Circle()
                .fill(Color.white.opacity(0.04))
                .frame(width: 180, height: 90)
                .blur(radius: 14)
                .offset(y: -6)
        }
    }

    private func footerTabButton(_ tab: FooterTab) -> some View {
        let isLocked = isLocked(tab.item)
        let isSelected = isTabSelected(tab.item)

        return Button {
            guard !isLocked else { return }
            navigate(using: tab.item)
        } label: {
            footerIconButton(
                title: tab.title,
                systemName: tab.systemName,
                accent: isLocked
                    ? .white.opacity(0.45)
                    : (isSelected ? .yellow : .white.opacity(0.82)),
                isSelected: isSelected
            )
        }
        .disabled(isLocked)
        .opacity(isLocked ? 0.5 : 1)
        .buttonStyle(.plain)
    }

    private func footerIconButton(
        title: String,
        systemName: String,
        accent: Color,
        isSelected: Bool
    ) -> some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: isSelected
                                ? [accent.opacity(0.95), accent.opacity(0.55)]
                                : [
                                    Color.white.opacity(0.18),
                                    Color.white.opacity(0.05),
                                ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(
                                isSelected
                                    ? Color.white.opacity(0.32)
                                    : Color.white.opacity(0.12),
                                lineWidth: 1
                            )
                    )

                Image(systemName: systemName)
                    .font(.system(size: 16, weight: .black))
                    .foregroundStyle(isSelected ? Color.black : .white)
            }
            .frame(
                width: Layout.footerButtonSize,
                height: 42
            )

            Text(title)
                .font(.system(size: 9, weight: .black, design: .rounded))
                .tracking(1.1)
                .foregroundStyle(isSelected ? accent : .white.opacity(0.72))
        }
        .frame(maxWidth: .infinity)
    }

    private var isHomeSelected: Bool {
        gameState.screen == .home || gameState.screen == .start
    }

    private var screenTitle: String {
        switch gameState.screen {
        case .start: "START"
        case .home: "HOME"
        case .characterSelect: "SELECT"
        case .versus: "VERSUS"
        case .arcade: "ARCADE"
        case .story: "STORY"
        case .survival: "SURVIVAL"
        case .training: "TRAINING"
        case .events: "EVENTS"
        case .summon: "SUMMON"
        case .season: "SEASON"
        case .missiona: "MISSIONS"
        case .exchange: "EXCHANGE"
        case .gift: "GIFT"
        case .daily: "DAILY"
        case .options: "SETTINGS"
        case .shop: "SHOP"
        case .backgrounds: "BACKGROUNDS"
        case .skin: "SKINS"
        case .cards: "CARDS"
        }
    }

    private func navigateHome() {
        gameState.pendingMode = nil
        gameState.screen = .home
    }

    private func navigate(using item: HomeMenuItem) {
        gameState.pendingMode = nil

        switch item {
        case .story:
            navigateHome()
        case .skin:
            gameState.screen = .cards
        case .summon:
            gameState.screen = .summon
        case .shop:
            gameState.screen = .shop
        case .options:
            gameState.screen = .exchange
        default:
            gameState.screen = item.screen
        }
    }

    private func isLocked(_ item: HomeMenuItem) -> Bool {
        guard let requiredScreen = requiredUnlockScreen(for: item) else {
            return false
        }
        return !gameState.unlockedModes.contains(requiredScreen)
    }

    private func requiredUnlockScreen(for item: HomeMenuItem) -> GameScreen? {
        switch item {
        case .training:
            return .training
        case .arcade:
            return .arcade
        case .events:
            return .events
        case .survival:
            return .survival
        case .versus:
            return .versus
        default:
            return nil
        }
    }

    private func isTabSelected(_ item: HomeMenuItem) -> Bool {
        switch gameState.screen {
        case .story:
            return gameState.screen == .home || gameState.screen == .start
        case .skin:
            return gameState.screen == .cards
        case .summon:
            return gameState.screen == .summon
                || gameState.screen == .season
                || gameState.screen == .missiona
                || gameState.screen == .gift
                || gameState.screen == .daily
        case .shop:
            return gameState.screen == .shop
                || gameState.screen == .backgrounds
                || gameState.screen == .skin
        case .options:
            return gameState.screen == .exchange
        default:
            return gameState.screen == item.screen
        }
    }
}
