//
//  SummonData.swift
//  Slayken Gekitotsu Clash
//
//  Created by Codex on 08.08.25.
//

import Foundation
import SwiftUI

struct SummonCatalog: Codable {
    let utilityTabs: [SummonShortcut]
    let categories: [SummonCategory]
}

struct SummonShortcut: Codable, Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let systemName: String
    let accentHex: String
    let target: GameScreen

    var accentColor: Color { Color(hex: accentHex) }
}

struct SummonCategory: Codable, Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let badge: String
    let description: String
    let heroPreview: String
    let accentHex: String
    let pityThreshold: Int?
    let actions: [SummonBannerAction]
    let featuredDrops: [SummonFeaturedDrop]
    let rateRows: [SummonRateRow]
    let stepUpBanner: SummonStepUpBanner?
    let dropTable: [SummonDropEntry]

    var accentColor: Color { Color(hex: accentHex) }
}

struct SummonBannerAction: Codable, Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let systemName: String
    let accentHex: String
    let cost: Int
    let pulls: Int

    var accentColor: Color { Color(hex: accentHex) }
}

struct SummonFeaturedDrop: Codable, Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let badge: String
    let preview: String
    let accentHex: String

    var accentColor: Color { Color(hex: accentHex) }
}

struct SummonRateRow: Codable, Identifiable {
    let id: String
    let label: String
    let value: String
    let colorHex: String

    var color: Color { Color(hex: colorHex) }
}

struct SummonStepUpBanner: Codable {
    let title: String
    let subtitle: String
    let detail: String
    let accentHex: String

    var accentColor: Color { Color(hex: accentHex) }
}

struct SummonDropEntry: Codable, Identifiable {
    let id: String
    let kind: SummonRewardKind
    let chance: Int
    let rewardId: String?
    let minAmount: Int?
    let maxAmount: Int?
    let isFeatured: Bool
}

enum SummonRewardKind: String, Codable {
    case coins
    case crystals
    case shards
    case skin
    case battleCard
    case backgroundTheme
    case characterIcon
}

final class SummonLoader {
    static func load() -> SummonCatalog {
        guard
            let url = Bundle.main.url(
                forResource: "summons",
                withExtension: "json"
            ),
            let data = try? Data(contentsOf: url),
            let decoded = try? JSONDecoder().decode(SummonCatalog.self, from: data)
        else {
            return SummonCatalog(utilityTabs: [], categories: [])
        }

        return decoded
    }
}
