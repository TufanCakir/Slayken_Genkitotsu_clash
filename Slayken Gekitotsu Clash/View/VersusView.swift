//
//  VersusView.swift
//  Slayken Gekitotsu Clash
//
//  Created by Tufan Cakir on 29.03.26.
//

import SwiftUI

struct VersusView: View {

    private struct Metrics {
        let size: CGSize

        var compactWidth: Bool {
            size.width < 390
        }

        var horizontalPadding: CGFloat {
            compactWidth ? 12 : 18
        }

        var verticalSpacing: CGFloat {
            compactWidth ? 12 : 16
        }

        var topPadding: CGFloat {
            compactWidth ? 20 : 28
        }

        var bottomPadding: CGFloat {
            compactWidth ? 20 : 28
        }

        var boardHeight: CGFloat {
            compactWidth ? 176 : 204
        }

        var boardPadding: CGFloat {
            compactWidth ? 16 : 22
        }

        var deckScale: CGFloat {
            compactWidth ? 0.78 : 0.9
        }

        var titleSize: CGFloat {
            compactWidth ? 16 : 20
        }

        var laneHeight: CGFloat {
            compactWidth ? 40 : 48
        }
    }

    private enum Layout {
        static let boardCornerRadius: CGFloat = 34
        static let boardSidePadding: CGFloat = 18
    }

    @EnvironmentObject var gameState: GameState
    @State private var transformationFlash = false
    @State private var transformationBurst = false
    @State private var transformationFlip = false

    @ObservedObject var viewModel: VersusViewModel
    let onVictoryContinue: (VictoryRewards) -> Void
    let leftCharacter: Character
    let rightCharacter: Character

    private var playerHealth: CGFloat {
        gameState.playerSide == .left
            ? viewModel.leftHealth : viewModel.rightHealth
    }

    private var enemyHealth: CGFloat {
        gameState.playerSide == .left
            ? viewModel.rightHealth : viewModel.leftHealth
    }

    var body: some View {
        GeometryReader { geometry in
            let metrics = Metrics(size: geometry.size)

            ZStack {
                switch viewModel.fightState {
                case .fighting:
                    fightView(metrics: metrics)
                        .transition(.opacity)
                case .ko:
                    if let winner = viewModel.winner {
                        KOView(winnerSide: winner) {
                            gameState.exitVersusAfterKO()
                        }
                        .zIndex(50)
                    }
                case .victory:
                    if let rewards = viewModel.rewards {
                        VictoryView(rewards: rewards) {
                            onVictoryContinue(rewards)
                        }
                        .zIndex(100)
                    }
                case .timeout:
                    fightView(metrics: metrics)
                }
            }
        }
        .animation(.easeInOut(duration: 0.35), value: viewModel.fightState)
        .onChange(of: viewModel.transformationShowcase?.id) { _, _ in
            guard viewModel.transformationShowcase != nil else { return }
            transformationFlash = false
            transformationBurst = false
            transformationFlip = false

            withAnimation(.easeOut(duration: 0.18)) {
                transformationFlash = true
            }
            withAnimation(.spring(response: 0.7, dampingFraction: 0.7)) {
                transformationBurst = true
            }
            withAnimation(.easeInOut(duration: 0.56).delay(0.08)) {
                transformationFlip = true
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.34) {
                withAnimation(.easeOut(duration: 0.5)) {
                    transformationFlash = false
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                withAnimation(.easeOut(duration: 0.35)) {
                    transformationBurst = false
                }
            }
        }
    }

    private func fightView(metrics: Metrics) -> some View {
        ZStack {
            Image(viewModel.currentStage.background)
                .resizable()
                .scaledToFill()
                .frame(width: metrics.size.width, height: metrics.size.height)
                .clipped()

            LinearGradient(
                colors: [
                    Color.black.opacity(0.72),
                    Color.black.opacity(0.46),
                    Color.black.opacity(0.78),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
                .ignoresSafeArea()

            VStack {

                VStack(spacing: metrics.verticalSpacing) {
                    enemyDeck(metrics: metrics)
                    playerDeck(metrics: metrics)
                }

            }
        }
        .overlay(alignment: .center) {
            introOverlay
        }
        .overlay {
            transformationOverlay
        }
        .overlay(alignment: .top) {
            hudOverlay
        }
    }

    private func enemyDeck(metrics: Metrics) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            battleHeader(
                health: enemyHealth,
                energy: viewModel.enemyEnergy,
                tint: .orange,
                direction: .right
            )

            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(viewModel.enemyCards) { card in
                        BattleCardView(
                            card: card,
                            isSelected: false,
                            isHighlighted: viewModel.highlightedEnemyCardID
                                == card.id,
                            isDisabled: true,
                            action: nil
                        )
                        .scaleEffect(metrics.deckScale)
                    }
                }
           
            }
        }
    }

    private func laneGuide(metrics: Metrics) -> some View {
        HStack(spacing: 10) {
            ForEach(0..<3, id: \.self) { index in
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )
                    .overlay {
                        VStack(spacing: 8) {
                            Circle()
                                .fill(
                                    index == 1
                                        ? Color.purple.opacity(0.9)
                                        : Color.white.opacity(0.15)
                                )
                                .frame(width: 16, height: 16)
                        }
                    }
            }
        }
        .frame(height: metrics.laneHeight)
    }

    private func statPanel(title: String, value: String, tint: Color)
        -> some View
    {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 10, weight: .black))
                .tracking(1.2)
                .foregroundStyle(.white)

            Text(value)
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundStyle(.white)

            Capsule()
                .fill(Color.white.opacity(0.12))
                .frame(width: 110, height: 8)
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [
                                    tint.opacity(0.95), tint.opacity(0.45),
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(
                            width: 110
                                * (title == "PLAYER HP"
                                    ? playerHealth : enemyHealth),
                            height: 8
                        )
                }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            Color.black.opacity(0.52),
            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
        )
    }

    private func energyPanel(
        title: String,
        energy: Int,
        deckCount: Int,
        tint: Color
    ) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 10, weight: .black))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.64))

                HStack(spacing: 5) {
                    ForEach(0..<viewModel.maxEnergy, id: \.self) { index in
                        Circle()
                            .fill(
                                index < energy
                                    ? tint : Color.white.opacity(0.12)
                            )
                            .frame(width: 10, height: 10)
                    }
                }
            }

            Spacer()

            Text("DECK \(deckCount)")
                .font(.system(size: 11, weight: .black))
                .tracking(1.1)
                .foregroundStyle(tint)
        }
        .frame(maxWidth: .infinity)
        .padding(14)
        .background(
            Color.black.opacity(0.52),
            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
        )
    }

    private func statusPanel(
        title: String,
        primary: String,
        secondary: String,
        tint: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 10, weight: .black))
                .tracking(1.2)
                .foregroundStyle(.white.opacity(0.64))

            Text(primary)
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(tint)
                .lineLimit(1)

            Text(secondary)
                .font(.system(size: 9, weight: .bold))
                .tracking(0.8)
                .foregroundStyle(.white.opacity(0.68))
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            Color.black.opacity(0.52),
            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
        )
    }

    private func playerDeck(metrics: Metrics) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            battleHeader(
                health: playerHealth,
                energy: viewModel.playerEnergy,
                tint: .cyan,
                direction: .left
            )

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.playerCards) { card in
                        BattleCardView(
                            card: card,
                            isSelected: viewModel.selectedPlayerCardID
                                == card.id,
                            isHighlighted: viewModel.highlightedPlayerCardID
                                == card.id,
                            isDisabled: viewModel.phase != .fighting
                                || viewModel.fightState != .fighting,
                            action: {
                                viewModel.selectPlayerCard(card.id)
                                viewModel.performCardAttack(with: card)
                            }
                        )
                        .scaleEffect(metrics.deckScale)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
            }
        }
        .padding(metrics.compactWidth ? 12 : 14)
    }

    private var sectionPlate: some View {
        RoundedRectangle(cornerRadius: 26, style: .continuous)
            .fill(Color.black.opacity(0.7))
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
            )
    }

    @ViewBuilder
    private var introOverlay: some View {
        if viewModel.phase == .intro {
            VersusIntroView(
                stage: viewModel.currentStage,
                enemyName: rightCharacter.key.uppercased()
            ) {
                viewModel.startFight()
            }
            .zIndex(20)
        }
    }

    @ViewBuilder
    private var hudOverlay: some View {
        EmptyView()
    }

    private func battleHeader(
        health: CGFloat,
        energy: Int,
        tint: Color,
        direction: SlantDirection
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 12) {
                SlantedHealthBar(value: health, direction: direction)

                Capsule()
                    .fill(tint.opacity(0.2))
                    .frame(width: 10, height: 36)
            }

            HStack(spacing: 5) {
                energyDots(energy: energy, tint: tint)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.black.opacity(0.48))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(tint.opacity(0.22), lineWidth: 1)
                )
        )
    }

    private func energyDots(energy: Int, tint: Color) -> some View {
        HStack(spacing: 5) {
            ForEach(0..<viewModel.maxEnergy, id: \.self) { index in
                Circle()
                    .fill(index < energy ? tint : Color.white.opacity(0.12))
                .frame(width: 9, height: 9)
            }
        }
    }

    @ViewBuilder
    private var transformationOverlay: some View {
        if let showcase = viewModel.transformationShowcase {
            ZStack {
                Color.black.opacity(0.34)
                    .ignoresSafeArea()

                transformationFXLayer(for: showcase)

                VStack(spacing: 14) {
                    Text(
                        showcase.side == gameState.playerSide
                            ? "PLAYER AWAKENING" : "ENEMY AWAKENING"
                    )
                    .font(.system(size: 12, weight: .black))
                    .tracking(2)
                    .foregroundStyle(.yellow)

                    ZStack(alignment: .bottomLeading) {
                        transformationCardFace(showcase: showcase)
                            .opacity(transformationFlip ? 0 : 1)
                            .rotation3DEffect(
                                .degrees(transformationFlip ? -90 : 0),
                                axis: (x: 0, y: 1, z: 0),
                                perspective: 0.72
                            )

                        awakenedCardFace(showcase: showcase)
                            .opacity(transformationFlip ? 1 : 0)
                            .rotation3DEffect(
                                .degrees(transformationFlip ? 0 : 90),
                                axis: (x: 0, y: 1, z: 0),
                                perspective: 0.72
                            )
                    }

                    Text("TRANSFORM SHIFT")
                        .font(
                            .system(size: 18, weight: .black, design: .rounded)
                        )
                        .tracking(1.4)
                        .foregroundStyle(.white)
                }
                .padding(26)
                .background(
                    RoundedRectangle(cornerRadius: 34, style: .continuous)
                        .fill(Color.black.opacity(0.62))
                        .overlay(
                            RoundedRectangle(
                                cornerRadius: 34,
                                style: .continuous
                            )
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                        )
                )
                .scaleEffect(1.02)
                .transition(
                    .asymmetric(
                        insertion: .scale(scale: 0.88).combined(with: .opacity),
                        removal: .opacity
                    )
                )
            }
            .zIndex(40)
        }
    }

    private func transformationFXLayer(
        for showcase: VersusViewModel.TransformationShowcase
    ) -> some View {
        ZStack {
            RadialGradient(
                colors: [
                    .white.opacity(transformationFlash ? 0.9 : 0),
                    showcase.accentColor.opacity(
                        transformationFlash ? 0.42 : 0
                    ),
                    .clear,
                ],
                center: .center,
                startRadius: 8,
                endRadius: transformationFlash ? 260 : 120
            )
            .blendMode(.screen)
            .ignoresSafeArea()

            Circle()
                .stroke(
                    LinearGradient(
                        colors: [
                            .white.opacity(0.8), showcase.accentColor, .yellow,
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 5
                )
                .frame(
                    width: transformationBurst ? 360 : 180,
                    height: transformationBurst ? 360 : 180
                )
                .blur(radius: transformationBurst ? 0 : 1.5)
                .opacity(transformationBurst ? 0 : 0.95)

            Circle()
                .stroke(showcase.frameColor.opacity(0.85), lineWidth: 2)
                .frame(
                    width: transformationBurst ? 440 : 220,
                    height: transformationBurst ? 440 : 220
                )
                .opacity(transformationBurst ? 0 : 0.75)

            ForEach(0..<14, id: \.self) { index in
                let angle = Double(index) / 14.0 * .pi * 2
                let startRadius: CGFloat = 36
                let endRadius: CGFloat = transformationBurst ? 210 : 74
                let x = cos(angle) * endRadius
                let y = sin(angle) * endRadius

                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(
                        index.isMultiple(of: 2) ? showcase.accentColor : .yellow
                    )
                    .frame(width: 8, height: 28)
                    .rotationEffect(.radians(angle))
                    .offset(
                        x: transformationBurst ? x : cos(angle) * startRadius,
                        y: transformationBurst ? y : sin(angle) * startRadius
                    )
                    .opacity(transformationBurst ? 0 : 0.95)
                    .blur(radius: transformationBurst ? 1 : 0)
            }
        }
        .allowsHitTesting(false)
    }

    private func transformationCardFace(
        showcase: VersusViewModel.TransformationShowcase
    ) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            showcase.frameColor.opacity(0.82),
                            showcase.accentColor.opacity(0.38),
                            Color.black.opacity(0.96),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 248, height: 320)
                .overlay(
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    .white.opacity(0.7), showcase.frameColor,
                                    .yellow.opacity(0.7),
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 3
                        )
                )
                .shadow(color: showcase.frameColor.opacity(0.4), radius: 22)

            Circle()
                .fill(showcase.accentColor.opacity(0.22))
                .frame(width: 132, height: 132)
                .blur(radius: 10)

            Circle()
                .stroke(Color.white.opacity(0.8), lineWidth: 2)
                .frame(width: 114, height: 114)

            Circle()
                .stroke(showcase.accentColor.opacity(0.9), lineWidth: 5)
                .frame(width: 92, height: 92)

            VStack(spacing: 8) {
                Text("SYNC CORE")
                    .font(.system(size: 14, weight: .black))
                    .tracking(2.1)
                    .foregroundStyle(.white)
                Text("AWAKENING")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .tracking(1.4)
                    .foregroundStyle(.yellow)
            }
        }
    }

    private func awakenedCardFace(
        showcase: VersusViewModel.TransformationShowcase
    ) -> some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            showcase.accentColor.opacity(0.25),
                            showcase.frameColor.opacity(0.55),
                            Color.black.opacity(0.92),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 248, height: 320)
                .overlay(
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    .yellow, showcase.accentColor,
                                    .white.opacity(0.4),
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 3
                        )
                )
                .shadow(color: showcase.accentColor.opacity(0.45), radius: 26)

            Circle()
                .fill(showcase.accentColor.opacity(0.24))
                .frame(width: 180, height: 180)
                .blur(radius: 14)
                .offset(x: 18, y: -12)

            Image(showcase.artworkName)
                .resizable()
                .scaledToFit()
                .frame(width: 214, height: 250)
                .offset(y: -10)

            VStack(alignment: .leading, spacing: 4) {
                Text(showcase.title.uppercased())
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                Text(showcase.subtitle.uppercased())
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.72))
                Text("AWAKENED \(showcase.rarity.displayTitle)")
                    .font(.system(size: 9, weight: .black))
                    .tracking(1.4)
                    .foregroundStyle(.yellow)
            }
            .padding(18)
        }
    }
}

#Preview("Versus Intro") {
    VersusPreviewContainer(startFight: false)
        .environmentObject(GlobalChromeState(isEnabled: false))
}

#Preview("Versus Fight") {
    VersusPreviewContainer(startFight: true)
        .environmentObject(GlobalChromeState(isEnabled: false))
}

private struct VersusPreviewContainer: View {
    @StateObject private var gameState: GameState
    @StateObject private var viewModel: VersusViewModel

    private let leftCharacter: Character
    private let rightCharacter: Character
    private let startFight: Bool

    init(startFight: Bool) {
        let gameState = makeVersusPreviewGameState()
        let stages = makeVersusPreviewStages()
        let enemyKey = stages.first?.waves.first?.enemies.first ?? "c_riven"
        let leftCharacter = Character.player(
            key: gameState.selectedCharacterKey,
            skinId: gameState.activeSkin
        )
        let rightCharacter = Character.enemy(key: enemyKey, skinId: "base")

        gameState.leftCharacter = leftCharacter
        gameState.rightCharacter = rightCharacter
        gameState.currentStage = stages.first

        let viewModel = VersusViewModel(stages: stages, gameState: gameState)

        _gameState = StateObject(wrappedValue: gameState)
        _viewModel = StateObject(wrappedValue: viewModel)
        self.leftCharacter = leftCharacter
        self.rightCharacter = rightCharacter
        self.startFight = startFight
    }

    var body: some View {
        VersusView(
            viewModel: viewModel,
            onVictoryContinue: { _ in },
            leftCharacter: leftCharacter,
            rightCharacter: rightCharacter
        )
        .environmentObject(gameState)
        .task {
            guard startFight, viewModel.phase != .fighting else { return }
            viewModel.startFight()
        }
    }
}

@MainActor
private func makeVersusPreviewGameState() -> GameState {
    let gameState = GameState()
    gameState.characterDisplays = gameState.loadCharacterDisplays()
    gameState.selectedCharacterKey =
        gameState.characterDisplays.first?.key ?? "riven"
    gameState.wallet = PlayerWallet(
        coins: 4_800,
        crystals: 600,
        unlockedCharacters: gameState.characterDisplays.map(\.key)
    )
    gameState.playerSide = .left
    gameState.screen = .versus
    return gameState
}

private func makeVersusPreviewStages() -> [VersusStage] {
    let loadedStages = VersusLoader.load().stages
    if !loadedStages.isEmpty {
        return loadedStages
    }

    return [
        VersusStage(
            id: "preview_stage",
            name: "Preview Stage",
            background: "dojo_night",
            music: "battle",
            waves: [
                VersusWave(
                    wave: 1,
                    enemies: ["c_riven"],
                    timeLimit: 60
                )
            ]
        )
    ]
}
