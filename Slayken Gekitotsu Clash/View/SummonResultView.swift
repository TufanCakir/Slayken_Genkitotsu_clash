//
//  SummonResultView.swift
//  Slayken Gekitotsu Clash
//
//  Created by Codex on 08.08.25.
//

import SwiftUI

struct SummonResultView: View {
    struct Item: Identifiable {
        let id = UUID()
        let title: String
        let badge: String
        let preview: String
        let accentHex: String
    }

    struct Model: Identifiable {
        let id = UUID()
        let heading: String
        let subheading: String
        let accentHex: String
        let items: [Item]
    }

    let model: Model
    let onContinue: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.black,
                    Color(hex: model.accentHex).opacity(0.22),
                    Color.black,
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 18) {
                Spacer(minLength: 24)

                VStack(spacing: 8) {
                    Text(model.heading)
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .tracking(1.6)
                        .foregroundStyle(.white)

                    Text(model.subheading)
                        .font(.system(size: 12, weight: .black, design: .rounded))
                        .tracking(2)
                        .foregroundStyle(Color(hex: model.accentHex))
                }

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        ForEach(model.items) { item in
                            resultRow(item)
                        }
                    }
                    .padding(.horizontal, 20)
                }

                Button(action: onContinue) {
                    Text("CONTINUE")
                        .font(.system(size: 15, weight: .black, design: .rounded))
                        .tracking(1.8)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            Capsule().fill(
                                LinearGradient(
                                    colors: [.white, Color(hex: model.accentHex)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        )
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
        }
    }

    private func resultRow(_ item: Item) -> some View {
        HStack(spacing: 14) {
            Group {
                if item.preview.hasPrefix("icon_")
                    || UIImage(named: item.preview) != nil
                {
                    Image(item.preview)
                        .resizable()
                        .scaledToFit()
                } else {
                    Image(systemName: item.preview)
                        .font(.system(size: 20, weight: .black))
                        .foregroundStyle(Color(hex: item.accentHex))
                }
            }
            .frame(width: 34, height: 34)

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .foregroundStyle(.white)

                Text(item.badge)
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .tracking(1.2)
                    .foregroundStyle(Color(hex: item.accentHex))
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(
                            Color(hex: item.accentHex).opacity(0.3),
                            lineWidth: 1
                        )
                )
        )
    }
}
