//
//  ChapterHeader.swift
//  Slayken Gekitotsu Clash
//
//  Created by Tufan Cakir on 29.03.26.
//

import SwiftUI

struct ChapterHeader: View {
    let chapter: StoryChapter
    let isExpanded: Bool
    let onTap: () -> Void
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private var compactWidth: Bool {
        horizontalSizeClass == .compact
    }

    private var headerHeight: CGFloat {
        compactWidth ? 88 : 110
    }

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 22)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.cyan.opacity(isExpanded ? 0.24 : 0.12),
                            Color.black.opacity(0.88),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(
                            isExpanded
                                ? Color.cyan.opacity(0.55)
                                : Color.white.opacity(0.12),
                            lineWidth: 1
                        )
                )


            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("CHAPTER \(chapter.id)")
                        .font(
                            .system(size: 10, weight: .black, design: .rounded)
                        )
                        .tracking(1.5)
                        .foregroundStyle(.black)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.cyan))

                    Spacer()

                    Text(isExpanded ? "▼" : "▶")
                        .font(
                            .system(size: 14, weight: .black, design: .rounded)
                        )
                        .foregroundStyle(.cyan)
                }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(chapter.title.uppercased())
                            .font(
                                .system(
                                    size: compactWidth ? 17 : 20,
                                    weight: .black,
                                    design: .rounded
                                )
                            )
                            .foregroundStyle(.white)
                            .lineLimit(1)

                        Text("\(chapter.sections.count) SECTIONS")
                            .font(
                                .system(
                                    size: compactWidth ? 10 : 11,
                                    weight: .bold,
                                    design: .rounded
                                )
                            )
                            .tracking(1.5)
                            .foregroundStyle(.white.opacity(0.62))
                    }
                }
            .padding(compactWidth ? 14 : 18)
        }
        .frame(height: headerHeight)
        .contentShape(Rectangle())
        .onTapGesture {
            onTap()
        }
    }
}
