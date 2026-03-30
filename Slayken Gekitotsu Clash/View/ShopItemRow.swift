//
//  ShopItemRow.swift
//  Slayken Gekitotsu Clash
//
//  Created by Tufan Cakir on 29.03.26.
//

import SwiftUI

struct ShopItemRow: View {
    private enum Layout {
        static let previewSize: CGFloat = 64
        static let cornerRadius: CGFloat = 20
    }

    @State private var showConfirm = false

    let item: ShopItem
    let wallet: PlayerWallet

    private var isEventItem: Bool {
        item.currency == .shards
    }

    private var isOwned: Bool {
        guard let id = item.skinId else { return false }
        return wallet.ownedSkins.contains(id)
    }

    private var isEquipped: Bool {
        guard let id = item.skinId else { return false }
        return wallet.equippedSkin == id
    }

    private var canAfford: Bool {
        guard item.productId == nil else { return true }

        switch item.currency {
        case .coins:
            return wallet.coins >= item.price ?? 0
        case .crystals:
            return wallet.crystals >= item.price ?? 0
        case .shards:
            return wallet.shards >= item.price ?? 0
        case .realMoney:
            return false
        }
    }

    private var confirmTitle: String {
        "Buy • \(item.price ?? 0) \(currencyName)"
    }

    private var currencyName: String {
        switch item.currency {
        case .coins:
            return "Coins"
        case .crystals:
            return "Crystals"
        case .shards:
            return "Shards"
        case .realMoney:
            return "Premium"
        }
    }

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            previewCard

            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 8) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.name.uppercased())
                            .font(
                                .system(size: 16, weight: .black, design: .rounded)
                            )
                            .tracking(0.8)
                            .foregroundStyle(.white)
                            .lineLimit(2)

                        Text(currencyName.uppercased())
                            .font(
                                .system(size: 10, weight: .black, design: .rounded)
                            )
                            .tracking(1.4)
                            .foregroundStyle(highlightColor)
                    }

                    Spacer(minLength: 8)

                    if isEventItem {
                        tag("EVENT")
                    }
                }

                priceView
            }

            Spacer(minLength: 8)

            actionButton
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: Layout.cornerRadius)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.08),
                            Color.black.opacity(0.42),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: Layout.cornerRadius)
                        .stroke(
                            isEventItem
                                ? Color.yellow.opacity(0.55)
                                : highlightColor.opacity(0.22),
                            lineWidth: isEventItem ? 1.5 : 1
                        )
                )
        )
        .shadow(color: highlightColor.opacity(0.14), radius: 10, y: 6)
        .confirmationDialog(
            "Confirm Purchase",
            isPresented: $showConfirm
        ) {
            Button(confirmTitle, action: buy)
                .disabled(!canAfford)

            Button("Cancel", role: .cancel) {}
        }
    }

    private var previewCard: some View {
        ZStack(alignment: .topTrailing) {
            Image(item.preview)
                .resizable()
                .scaledToFit()
                .frame(width: Layout.previewSize, height: Layout.previewSize)
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.black.opacity(0.45))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(highlightColor.opacity(0.28), lineWidth: 1)
                        )
                )

            if isOwned {
                Image(systemName: isEquipped ? "checkmark.seal.fill" : "checkmark")
                    .font(.system(size: 12, weight: .black))
                    .foregroundStyle(isEquipped ? Color.cyan : .white)
                    .padding(6)
                    .background(Circle().fill(Color.black.opacity(0.72)))
                    .offset(x: 6, y: -6)
            }
        }
    }

    private var priceView: some View {
        HStack(spacing: 6) {
            Image(currencyIcon)
                .resizable()
                .scaledToFit()
                .frame(width: 18, height: 18)

            if let amount = item.amount {
                Text("+\(amount)")
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundStyle(highlightColor)
            } else {
                Text("\(item.price ?? 0)")
                    .font(.system(size: 13, weight: .black, design: .rounded))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(
                    isEventItem
                        ? Color.yellow.opacity(0.18)
                        : Color.white.opacity(0.08)
                )
        )
        .overlay(
            Capsule()
                .stroke(highlightColor.opacity(0.2), lineWidth: 1)
        )
        .foregroundStyle(canAfford ? Color.white : Color.red)
    }

    private var actionButton: some View {
        Group {
            if isEquipped {
                statusBadge("EQUIPPED", color: .cyan)
            } else if isOwned {
                statusBadge("OWNED", color: .secondary)
            } else {
                buyButton
            }
        }
    }

    private func statusBadge(
        _ text: String,
        color: Color
    ) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .black, design: .rounded))
            .tracking(1)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(color.opacity(0.16))
            )
            .foregroundStyle(color)
    }

    private var buyButton: some View {
        Button {
            if canAfford {
                showConfirm = true
            }
        } label: {
            Text(canAfford ? "BUY" : "NOT ENOUGH")
                .font(.system(size: 10, weight: .black, design: .rounded))
                .tracking(1)
                .frame(minWidth: 96)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(
                            canAfford
                                ? (isEventItem ? Color.yellow : Color.cyan)
                                : Color.gray.opacity(0.3)
                        )
                )
                .foregroundStyle(.black)
        }
    }

    private var highlightColor: Color {
        isEventItem ? .yellow : .cyan
    }

    private var currencyIcon: String {
        switch item.currency {
        case .coins:
            return "icon_coin"
        case .crystals:
            return "icon_crystal"
        case .shards:
            return "icon_shard"
        case .realMoney:
            return "icon_crystal"
        }
    }

    private func buy() {
        guard !isOwned, canAfford, let skin = skinItem else { return }
        _ = SkinService.buy(skin: skin, wallet: wallet)
    }

    private var skinItem: SkinItem? {
        guard
            item.type == .skin,
            let skinId = item.skinId,
            let price = item.price
        else {
            return nil
        }

        return SkinItem(
            id: skinId,
            name: item.name,
            previewImage: item.preview,
            fighterSprite: skinId,
            price: price,
            currency: item.currency
        )
    }

    private func tag(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 9, weight: .black, design: .rounded))
            .tracking(1)
            .padding(.horizontal, 7)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(Color.yellow.opacity(0.85))
            )
            .foregroundStyle(.black)
    }
}
