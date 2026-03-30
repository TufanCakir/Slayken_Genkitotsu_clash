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
                    Color(hex: model.accentHex).opacity(0.34),
                    Color(red: 0.03, green: 0.04, blue: 0.08),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(Color.black.opacity(0.42))
                .background(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
                .padding(.horizontal, 14)
                .padding(.vertical, 18)

            VStack(spacing: 18) {
                Spacer(minLength: 22)

                VStack(spacing: 10) {
                    Text(model.heading)
                        .font(.system(size: 32, weight: .black, design: .rounded))
                        .tracking(1.2)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)

                    Text(model.subheading)
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .tracking(1.8)
                        .foregroundStyle(.white.opacity(0.82))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(
                            Capsule().fill(Color(hex: model.accentHex).opacity(0.92))
                        )
                        .foregroundStyle(.black)
                }
                .padding(.horizontal, 24)

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        ForEach(Array(model.items.enumerated()), id: \.element.id) { index, item in
                            resultRow(item, index: index)
                        }
                    }
                    .padding(.horizontal, 20)
                }

                Button(action: onContinue) {
                    Text("CONTINUE")
                        .font(.system(size: 16, weight: .black, design: .rounded))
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

    private func resultRow(_ item: Item, index: Int) -> some View {
        HStack(spacing: 14) {
            Text("\(index + 1)")
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(.black)
                .frame(width: 28, height: 28)
                .background(
                    Circle().fill(Color(hex: item.accentHex))
                )

            Group {
                if item.preview.hasPrefix("icon_")
                    || UIImage(named: item.preview) != nil
                {
                    Image(item.preview)
                        .resizable()
                        .scaledToFit()
                } else {
                    Image(systemName: item.preview)
                        .font(.system(size: 24, weight: .black))
                        .foregroundStyle(Color(hex: item.accentHex))
                }
            }
            .frame(width: 46, height: 46)
            .padding(8)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(2)

                Text(item.badge)
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .tracking(1.2)
                    .foregroundStyle(.black)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule().fill(Color(hex: item.accentHex))
                    )
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white.opacity(0.11))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(
                            Color(hex: item.accentHex).opacity(0.44),
                            lineWidth: 1
                        )
                )
        )
        .shadow(color: Color.black.opacity(0.22), radius: 10, y: 6)
    }
}
