//
//  SummonView.swift
//  Slayken Gekitotsu Clash
//
//  Created by Tufan Cakir on 29.03.26.
//

import SwiftUI

struct SummonView: View {
    private struct Metrics {
        let size: CGSize

        var horizontalPadding: CGFloat {
            size.width < 390 ? 12 : 16
        }

        var heroHeight: CGFloat {
            size.height < 780 ? 160 : 182
        }

        var cardCornerRadius: CGFloat {
            size.height < 780 ? 20 : 24
        }

        var actionColumns: [GridItem] {
            [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12),
            ]
        }
    }

    private struct AwardResult {
        let item: SummonResultView.Item
        let isFeatured: Bool
        let accentHex: String
    }

    private struct FeaturedRewardCard: Identifiable {
        let id: String
        let title: String
        let subtitle: String
        let badge: String
        let preview: String
        let accentHex: String

        var accentColor: Color { Color(hex: accentHex) }
    }

    @EnvironmentObject private var gameState: GameState

    @State private var selectedCategoryID: String
    @State private var isPerformingSummon = false
    @State private var resultModel: SummonResultView.Model?
    @State private var feedbackMessage: String?

    private let summonCatalog = SummonLoader.load()
    private let shopData = ShopLoader.load()
    private let battleCardCatalog = BattleCardLoader.load()
    private let backgroundCatalog = BackgroundThemeLoader.load()
    private let seasonCatalog = SeasonPassLoader.load()

    init() {
        _selectedCategoryID = State(
            initialValue: SummonLoader.load().categories.first?.id ?? ""
        )
    }

    private var wallet: PlayerWallet? {
        gameState.wallet
    }

    private var selectedCategory: SummonCategory? {
        summonCatalog.categories.first(where: { $0.id == selectedCategoryID })
            ?? summonCatalog.categories.first
    }

    private var battleCardTemplateMap: [String: BattleCardTemplate] {
        BattleDeckService.templateMap(from: battleCardCatalog)
    }

    private var currentSeason: SeasonPass? {
        if let wallet,
            let matching = seasonCatalog.seasons.first(where: {
                $0.id == wallet.currentSeasonID
            })
        {
            return matching
        }

        return seasonCatalog.currentSeason
    }

    private func featuredRewards(for category: SummonCategory) -> [FeaturedRewardCard] {
        let rewards = category.dropTable
            .filter(\.isFeatured)
            .compactMap(resolveFeaturedReward)

        return rewards.isEmpty
            ? category.dropTable.prefix(2).compactMap(resolveFeaturedReward) : rewards
    }

    var body: some View {
        GeometryReader { geometry in
            let metrics = Metrics(size: geometry.size)

            ZStack(alignment: .topLeading) {
                backgroundLayer

                GameBackButton {
                    gameState.goBack()
                }
                .padding(.leading, 16)
                .padding(.top, 12)
                .zIndex(10)

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 16) {
                        categoryTabs
                        shortcutTabs

                        if let selectedCategory {
                            heroCard(selectedCategory, metrics: metrics)

                            if let stepUpBanner = selectedCategory.stepUpBanner {
                                stepUpCard(stepUpBanner, metrics: metrics)
                            }

                            actionGrid(selectedCategory, metrics: metrics)
                            featuredSection(selectedCategory, metrics: metrics)
                            rateSection(selectedCategory, metrics: metrics)
                        }
                    }
                    .padding(.horizontal, metrics.horizontalPadding)
                    .padding(.top, 56)
                    .padding(.bottom, 32)
                }
            }
        }
        .fullScreenCover(item: $resultModel) { model in
            SummonResultView(model: model) {
                resultModel = nil
            }
        }
        .onAppear {
            gameState.loadCharactersIfNeeded()
            if let wallet {
                MissionResetService.syncResets(
                    for: wallet,
                    catalog: MissionLoader.load()
                )
            }
            if selectedCategoryID.isEmpty {
                selectedCategoryID = summonCatalog.categories.first?.id ?? ""
            }
        }
    }

    private var backgroundLayer: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.03, green: 0.01, blue: 0.08),
                    Color(red: 0.09, green: 0.03, blue: 0.18),
                    Color.black,
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color.cyan.opacity(0.14))
                .frame(width: 340, height: 340)
                .blur(radius: 44)
                .offset(x: -140, y: -220)

            Circle()
                .fill(Color.pink.opacity(0.14))
                .frame(width: 420, height: 420)
                .blur(radius: 56)
                .offset(x: 170, y: 120)
        }
    }

    private var categoryTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(summonCatalog.categories) { category in
                    Button {
                        selectedCategoryID = category.id
                        feedbackMessage = nil
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(category.badge)
                                .font(.system(size: 10, weight: .black, design: .rounded))
                                .tracking(1.2)
                                .foregroundStyle(
                                    selectedCategoryID == category.id
                                        ? .black : Color(hex: category.accentHex)
                                )

                            Text(category.title)
                                .font(.system(size: 13, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(
                                    selectedCategoryID == category.id
                                        ? category.accentColor : Color.white.opacity(0.06)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                    .contentShape(RoundedRectangle(cornerRadius: 18))
                }
            }
        }
    }

    private var shortcutTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(summonCatalog.utilityTabs) { shortcut in
                    Button {
                        gameState.screen = shortcut.target
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: shortcut.systemName)
                                .font(.system(size: 15, weight: .black))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(shortcut.title)
                                    .font(.system(size: 11, weight: .black, design: .rounded))
                                Text(shortcut.subtitle.uppercased())
                                    .font(.system(size: 8, weight: .bold, design: .rounded))
                                    .tracking(1)
                                    .opacity(0.7)
                            }
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(Color.black.opacity(0.34))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .stroke(
                                            shortcut.accentColor.opacity(0.28),
                                            lineWidth: 1
                                        )
                                )
                        )
                    }
                    .contentShape(RoundedRectangle(cornerRadius: 18))
                }
            }
        }
    }

    private func heroCard(_ category: SummonCategory, metrics: Metrics) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    heroChip(category.badge, color: category.accentColor)
                    Spacer()
                    heroChip("SUMMON", color: .white)
                }

                Text(category.title)
                    .font(.system(size: 22, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Text(category.description)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.76))
                    .lineLimit(3)

                if let feedbackMessage {
                    Text(feedbackMessage)
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .foregroundStyle(category.accentColor)
                        .lineLimit(2)
                }

                HStack(spacing: 8) {
                    statChip(
                        icon: "icon_crystal",
                        title: "CRYSTALS",
                        value: wallet?.crystals ?? 0,
                        color: .cyan
                    )
                    statChip(
                        icon: "icon_shard",
                        title: "SHARDS",
                        value: wallet?.shards ?? 0,
                        color: .orange
                    )
                    statChip(
                        icon: "icon_coin",
                        title: "PITY",
                        value: wallet?.summonPity ?? 0,
                        color: .yellow
                    )
                }
            }

            ZStack {
                Circle()
                    .fill(category.accentColor.opacity(0.16))
                    .frame(width: 94, height: 94)
                    .blur(radius: 12)

                Image(category.heroPreview)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 78, height: 78)
            }
            .frame(width: 88)
        }
        .padding(14)
        .background(sectionBackground(metrics: metrics, accent: category.accentColor))
    }

    private func stepUpCard(
        _ banner: SummonStepUpBanner,
        metrics: Metrics
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("STEP UP")
                .font(.system(size: 9, weight: .black, design: .rounded))
                .tracking(1.5)
                .foregroundStyle(.black)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(Capsule().fill(banner.accentColor))

            Text(banner.title)
                .font(.system(size: 17, weight: .black, design: .rounded))
                .foregroundStyle(.white)

            Text(banner.subtitle)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.84))

            Text(banner.detail)
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.62))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(sectionBackground(metrics: metrics, accent: banner.accentColor))
    }

    private func actionGrid(
        _ category: SummonCategory,
        metrics: Metrics
    ) -> some View {
        LazyVGrid(columns: metrics.actionColumns, spacing: 10) {
            ForEach(category.actions) { action in
                Button {
                    performSummon(action, in: category)
                } label: {
                    VStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [
                                            Color.white.opacity(
                                                canPerform(action) ? 0.95 : 0.32
                                            ),
                                            action.accentColor.opacity(
                                                canPerform(action) ? 0.9 : 0.22
                                            ),
                                            action.accentColor.opacity(0.08),
                                        ],
                                        center: .center,
                                        startRadius: 4,
                                        endRadius: 44
                                    )
                                )
                                .frame(width: 68, height: 68)

                            if isPerformingSummon {
                                ProgressView()
                                    .tint(.black)
                            } else {
                                Image(systemName: action.systemName)
                                    .font(.system(size: 20, weight: .black))
                                    .foregroundStyle(.black.opacity(0.82))
                            }
                        }

                        Text(action.title)
                            .font(.system(size: 12, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .lineLimit(2)
                            .multilineTextAlignment(.center)

                        Text(action.subtitle)
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .tracking(1.2)
                            .foregroundStyle(action.accentColor)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(Color.black.opacity(0.42))
                            .overlay(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .stroke(
                                        action.accentColor.opacity(0.28),
                                        lineWidth: 1
                                    )
                            )
                    )
                    .opacity(canPerform(action) ? 1 : 0.46)
                }
                .buttonStyle(.plain)
                .contentShape(RoundedRectangle(cornerRadius: 20))
                .disabled(!canPerform(action))
            }
        }
    }

    private func featuredSection(
        _ category: SummonCategory,
        metrics: Metrics
    ) -> some View {
        let rewards = featuredRewards(for: category)

        return VStack(alignment: .leading, spacing: 10) {
            sectionLabel("FEATURED DROPS")

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 10) {
                    ForEach(rewards) { drop in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(drop.badge)
                                    .font(.system(size: 8, weight: .black, design: .rounded))
                                    .tracking(1.2)
                                    .foregroundStyle(.black)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Capsule().fill(drop.accentColor))
                                Spacer()
                            }

                            Image(drop.preview)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 42)
                                .frame(maxWidth: .infinity)

                            Text(drop.title)
                                .font(.system(size: 11, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .lineLimit(2)

                            Text(drop.subtitle)
                                .font(.system(size: 9, weight: .bold, design: .rounded))
                                .foregroundStyle(.white.opacity(0.62))
                                .lineLimit(2)
                        }
                        .frame(width: 132)
                        .padding(12)
                        .background(sectionBackground(metrics: metrics, accent: drop.accentColor))
                    }
                }
            }
        }
    }

    private func rateSection(_ category: SummonCategory, metrics: Metrics) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel("DROP TABLE")

            ForEach(category.rateRows) { row in
                HStack {
                    Text(row.label)
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .foregroundStyle(row.color)

                    Spacer()

                    Text(row.value)
                        .font(.system(size: 12, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.black.opacity(0.36))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(row.color.opacity(0.22), lineWidth: 1)
                        )
                )
            }
        }
        .padding()
        .background(sectionBackground(metrics: metrics, accent: selectedCategory?.accentColor ?? .white))
    }

    private func performSummon(
        _ action: SummonBannerAction,
        in category: SummonCategory
    ) {
        guard let wallet, wallet.crystals >= action.cost, !isPerformingSummon else {
            return
        }

        isPerformingSummon = true
        wallet.crystals -= action.cost
        wallet.summonPullCount += action.pulls
        wallet.dailySummonPullCount += action.pulls
        wallet.weeklySummonPullCount += action.pulls
        wallet.seasonPassXP += action.pulls * (currentSeason?.summonPullXP ?? 10)

        var heading = "SUMMON RESULTS"
        var accentHex = category.accentHex
        var items: [SummonResultView.Item] = []

        for _ in 0..<action.pulls {
            let entry = rollEntry(for: category, wallet: wallet)
            let awarded = award(entry: entry, wallet: wallet)
            items.append(awarded.item)

            if awarded.isFeatured {
                heading = "FEATURED HIT"
                accentHex = awarded.accentHex
                wallet.summonPity = 0
            } else {
                wallet.summonPity += 1
            }
        }

        resultModel = SummonResultView.Model(
            heading: heading,
            subheading: action.title,
            accentHex: accentHex,
            items: items
        )
        feedbackMessage = "\(action.pulls) pull\(action.pulls > 1 ? "s" : "") completed in \(category.title.lowercased())."
        isPerformingSummon = false
    }

    private func rollEntry(
        for category: SummonCategory,
        wallet: PlayerWallet
    ) -> SummonDropEntry {
        if let pityThreshold = category.pityThreshold,
            wallet.summonPity >= max(0, pityThreshold - 1),
            let featured = category.dropTable.first(where: \.isFeatured)
        {
            return featured
        }

        let totalWeight = max(1, category.dropTable.reduce(0) { $0 + $1.chance })
        let roll = Int.random(in: 0..<totalWeight)
        var running = 0

        for entry in category.dropTable {
            running += entry.chance
            if roll < running {
                return entry
            }
        }

        return category.dropTable.last
            ?? SummonDropEntry(
                id: "fallback",
                kind: .coins,
                chance: 1,
                rewardId: nil,
                minAmount: 50,
                maxAmount: 80,
                isFeatured: false
            )
    }

    private func award(entry: SummonDropEntry, wallet: PlayerWallet) -> AwardResult {
        switch entry.kind {
        case .coins:
            let amount = randomAmount(for: entry, fallback: 220)
            wallet.coins += amount
            return rewardItem(
                title: "+\(amount) COINS",
                badge: "COIN DROP",
                preview: "icon_coin",
                accentHex: "#F6C745",
                isFeatured: entry.isFeatured
            )
        case .crystals:
            let amount = randomAmount(for: entry, fallback: 24)
            wallet.crystals += amount
            return rewardItem(
                title: "+\(amount) CRYSTALS",
                badge: "CRYSTAL DROP",
                preview: "icon_crystal",
                accentHex: "#20D7FF",
                isFeatured: entry.isFeatured
            )
        case .shards:
            let amount = randomAmount(for: entry, fallback: 28)
            wallet.shards += amount
            return rewardItem(
                title: "+\(amount) SHARDS",
                badge: "SHARD DROP",
                preview: "icon_shard",
                accentHex: "#FF8E2B",
                isFeatured: entry.isFeatured
            )
        case .skin:
            return awardSkin(entry: entry, wallet: wallet)
        case .battleCard:
            return awardBattleCard(entry: entry, wallet: wallet)
        case .backgroundTheme:
            return awardBackgroundTheme(entry: entry, wallet: wallet)
        case .characterIcon:
            return awardCharacter(entry: entry, wallet: wallet)
        }
    }

    private func awardSkin(entry: SummonDropEntry, wallet: PlayerWallet) -> AwardResult {
        let pool = shopData.categories.flatMap(\.items).filter { $0.type == .skin }
        let preferredItem = pool.first(where: { $0.skinId == entry.rewardId })
        guard let skinItem = preferredItem ?? pool.randomElement() else {
            wallet.shards += 60
            return rewardItem(
                title: "+60 SHARDS",
                badge: "DUPLICATE",
                preview: "icon_shard",
                accentHex: "#FF8E2B",
                isFeatured: false
            )
        }

        guard let skinId = skinItem.skinId, !wallet.ownedSkins.contains(skinId) else {
            wallet.shards += 120
            return rewardItem(
                title: "+120 SHARDS",
                badge: "SKIN DUPLICATE",
                preview: "icon_shard",
                accentHex: "#FF8E2B",
                isFeatured: false
            )
        }

        wallet.ownedSkins.append(skinId)
        wallet.equippedSkin = skinId
        return rewardItem(
            title: skinItem.name.uppercased(),
            badge: "SKIN UNLOCK",
            preview: skinItem.preview,
            accentHex: "#FF4FB7",
            isFeatured: entry.isFeatured
        )
    }

    private func awardBattleCard(
        entry: SummonDropEntry,
        wallet: PlayerWallet
    ) -> AwardResult {
        let pool =
            (battleCardCatalog.characters.flatMap(\.cards) + battleCardCatalog.defaults)
            .filter { $0.isTransformVariant != true }
        let preferredTemplate = entry.rewardId.flatMap { battleCardTemplateMap[$0] }
        guard let template = preferredTemplate ?? pool.randomElement() else {
            wallet.shards += 40
            return rewardItem(
                title: "+40 SHARDS",
                badge: "FALLBACK",
                preview: "icon_shard",
                accentHex: "#FF8E2B",
                isFeatured: false
            )
        }

        guard !wallet.ownedBattleCardIDs.contains(template.id) else {
            wallet.shards += 35
            return rewardItem(
                title: "+35 SHARDS",
                badge: "CARD DUPLICATE",
                preview: "icon_shard",
                accentHex: "#FF8E2B",
                isFeatured: false
            )
        }

        wallet.ownedBattleCardIDs.append(template.id)
        return rewardItem(
            title: template.title.uppercased(),
            badge: template.rarity.displayTitle,
            preview: template.artworkName ?? "icon_crystal",
            accentHex: "#20D7FF",
            isFeatured: entry.isFeatured
        )
    }

    private func awardBackgroundTheme(
        entry: SummonDropEntry,
        wallet: PlayerWallet
    ) -> AwardResult {
        let pool = backgroundCatalog.themes
        let preferredTheme = pool.first(where: { $0.id == entry.rewardId })
        guard let theme = preferredTheme ?? pool.randomElement() else {
            wallet.shards += 50
            return rewardItem(
                title: "+50 SHARDS",
                badge: "THEME DUPLICATE",
                preview: "icon_shard",
                accentHex: "#FF8E2B",
                isFeatured: false
            )
        }

        guard !wallet.ownedBackgroundThemeIDs.contains(theme.id) else {
            wallet.shards += 50
            return rewardItem(
                title: "+50 SHARDS",
                badge: "THEME DUPLICATE",
                preview: "icon_shard",
                accentHex: "#FF8E2B",
                isFeatured: false
            )
        }

        wallet.ownedBackgroundThemeIDs.append(theme.id)
        return rewardItem(
            title: theme.name.uppercased(),
            badge: "SLEEVE UNLOCK",
            preview: theme.imageAssetName ?? "icon_crystal",
            accentHex: "#C56CFF",
            isFeatured: entry.isFeatured
        )
    }

    private func awardCharacter(
        entry: SummonDropEntry,
        wallet: PlayerWallet
    ) -> AwardResult {
        let pool = gameState.characterDisplays
        let preferredDisplay = pool.first(where: { $0.key == entry.rewardId })
        guard let display = preferredDisplay ?? pool.randomElement() else {
            wallet.shards += 44
            return rewardItem(
                title: "+44 SHARDS",
                badge: "ICON DUPLICATE",
                preview: "icon_shard",
                accentHex: "#FF8E2B",
                isFeatured: false
            )
        }

        guard !wallet.unlockedCharacters.contains(display.key) else {
            wallet.shards += 60
            return rewardItem(
                title: "+60 SHARDS",
                badge: "ICON DUPLICATE",
                preview: "icon_shard",
                accentHex: "#FF8E2B",
                isFeatured: false
            )
        }

        wallet.unlockedCharacters.append(display.key)
        return rewardItem(
            title: display.name.uppercased(),
            badge: "ICON UNLOCK",
            preview: display.previewImage(using: wallet),
            accentHex: "#20D7FF",
            isFeatured: entry.isFeatured
        )
    }

    private func rewardItem(
        title: String,
        badge: String,
        preview: String,
        accentHex: String,
        isFeatured: Bool
    ) -> AwardResult {
        AwardResult(
            item: SummonResultView.Item(
                title: title,
                badge: badge,
                preview: preview,
                accentHex: accentHex
            ),
            isFeatured: isFeatured,
            accentHex: accentHex
        )
    }

    private func resolveFeaturedReward(_ entry: SummonDropEntry) -> FeaturedRewardCard? {
        switch entry.kind {
        case .coins:
            return FeaturedRewardCard(
                id: entry.id,
                title: "COIN CACHE",
                subtitle: "Economy payout",
                badge: "COINS",
                preview: "icon_coin",
                accentHex: "#F6C745"
            )
        case .crystals:
            return FeaturedRewardCard(
                id: entry.id,
                title: "CRYSTAL BURST",
                subtitle: "Premium cashback",
                badge: "CRYSTALS",
                preview: "icon_crystal",
                accentHex: "#20D7FF"
            )
        case .shards:
            return FeaturedRewardCard(
                id: entry.id,
                title: "SHARD CACHE",
                subtitle: "Upgrade fuel",
                badge: "SHARDS",
                preview: "icon_shard",
                accentHex: "#FF8E2B"
            )
        case .skin:
            let item = shopData.categories
                .flatMap(\.items)
                .first(where: { $0.skinId == entry.rewardId })
            return FeaturedRewardCard(
                id: entry.id,
                title: item?.name.uppercased() ?? "FEATURED SKIN",
                subtitle: "Skin unlock",
                badge: "SKIN",
                preview: item?.preview ?? "icon_crystal",
                accentHex: "#FF4FB7"
            )
        case .battleCard:
            let template = entry.rewardId.flatMap { battleCardTemplateMap[$0] }
            return FeaturedRewardCard(
                id: entry.id,
                title: template?.title.uppercased() ?? "BATTLE CARD",
                subtitle: template?.subtitle.uppercased() ?? "Deck upgrade",
                badge: template?.rarity.displayTitle ?? "CARD",
                preview: template?.artworkName ?? "icon_crystal",
                accentHex: "#20D7FF"
            )
        case .backgroundTheme:
            let theme = backgroundCatalog.themes.first(where: { $0.id == entry.rewardId })
            return FeaturedRewardCard(
                id: entry.id,
                title: theme?.name.uppercased() ?? "THEME UNLOCK",
                subtitle: theme?.subtitle ?? "Cosmetic reward",
                badge: theme?.rarity.title ?? "THEME",
                preview: theme?.imageAssetName ?? "icon_crystal",
                accentHex: theme?.accentHex ?? "#C56CFF"
            )
        case .characterIcon:
            let display = gameState.characterDisplays.first(where: { $0.key == entry.rewardId })
            return FeaturedRewardCard(
                id: entry.id,
                title: display?.name.uppercased() ?? "CHARACTER ICON",
                subtitle: "Roster unlock",
                badge: "ICON",
                preview: display?.previewImage(using: wallet) ?? "icon_crystal",
                accentHex: "#20D7FF"
            )
        }
    }

    private func randomAmount(for entry: SummonDropEntry, fallback: Int) -> Int {
        let minAmount = entry.minAmount ?? fallback
        let maxAmount = entry.maxAmount ?? minAmount
        return Int.random(in: minAmount...max(minAmount, maxAmount))
    }

    private func canPerform(_ action: SummonBannerAction) -> Bool {
        guard let wallet else { return false }
        return wallet.crystals >= action.cost && !isPerformingSummon
    }

    private func sectionBackground(metrics: Metrics, accent: Color) -> some View {
        RoundedRectangle(cornerRadius: metrics.cardCornerRadius, style: .continuous)
            .fill(Color.white.opacity(0.05))
            .overlay(
                RoundedRectangle(
                    cornerRadius: metrics.cardCornerRadius,
                    style: .continuous
                )
                .stroke(accent.opacity(0.18), lineWidth: 1)
            )
    }

    private func heroChip(_ title: String, color: Color) -> some View {
        Text(title)
            .font(.system(size: 9, weight: .black, design: .rounded))
            .tracking(1.4)
            .foregroundStyle(.black)
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(Capsule().fill(color))
    }

    private func sectionLabel(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 11, weight: .black, design: .rounded))
            .tracking(1.6)
            .foregroundStyle(.white)
    }

    private func statChip(icon: String, title: String, value: Int, color: Color)
        -> some View
    {
        HStack(spacing: 6) {
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(width: 13, height: 13)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 7, weight: .black, design: .rounded))
                    .tracking(1)
                    .foregroundStyle(.white.opacity(0.56))

                Text("\(value)")
                    .font(.system(size: 12, weight: .black, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.white)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.black.opacity(0.34))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(color.opacity(0.24), lineWidth: 1)
                )
        )
    }
}

#Preview {
    SummonView()
        .environmentObject(GlobalChromeState(isEnabled: false))
        .environmentObject(summonPreviewGameState)
}

@MainActor
private var summonPreviewGameState: GameState {
    let gameState = GameState()
    gameState.characterDisplays = gameState.loadCharacterDisplays()
    gameState.wallet = PlayerWallet(
        coins: 5_400,
        crystals: 3_200,
        shards: 280,
        unlockedCharacters: gameState.characterDisplays.map(\.key)
    )
    gameState.screen = .summon
    return gameState
}
