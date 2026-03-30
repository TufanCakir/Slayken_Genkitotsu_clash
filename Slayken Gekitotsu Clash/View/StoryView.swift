//
//  StoryView.swift
//  Slayken Gekitotsu Clash
//
//  Created by Tufan Cakir on 29.03.26.
//

import SwiftUI

struct StoryView: View {
    private struct Metrics {
        let size: CGSize

        var horizontalPadding: CGFloat {
            size.width < 390 ? 14 : 18
        }

        var heroHeight: CGFloat {
            size.height < 780 ? 144 : 180
        }

        var compactWidth: Bool {
            size.width < 390
        }
    }

    @ObservedObject var viewModel: StoryViewModel
    @EnvironmentObject var gameState: GameState

    let onStartFight: (StoryChapter, StorySection) -> Void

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
                .zIndex(20)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {

                        StoryListView(viewModel: viewModel)
                            .padding(.top, 4)
                    }
                    .padding(.horizontal, metrics.horizontalPadding)
                    .padding(.top, 56)
                    .padding(.bottom, 120)
                }

                if let dialog = viewModel.activeDialog {
                    StoryDialogView(dialog: dialog) {
                        viewModel.continueAfterDialog()

                        guard
                            let chapter = viewModel.selectedChapter,
                            let section = viewModel.selectedSection
                        else { return }

                        onStartFight(chapter, section)
                    }
                    .transition(.opacity)
                    .zIndex(30)
                }
            }
        }
    }

    private var backgroundLayer: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.02, green: 0.02, blue: 0.08),
                    Color(red: 0.08, green: 0.02, blue: 0.15),
                    Color.black,
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color.cyan.opacity(0.12))
                .frame(width: 320, height: 320)
                .blur(radius: 38)
                .offset(x: -120, y: -220)

            Circle()
                .fill(Color.pink.opacity(0.12))
                .frame(width: 360, height: 360)
                .blur(radius: 46)
                .offset(x: 150, y: 160)

            AngularGradient(
                colors: [
                    .clear,
                    .white.opacity(0.08),
                    .clear,
                    .cyan.opacity(0.14),
                    .clear,
                ],
                center: .center
            )
            .ignoresSafeArea()
            .blendMode(.screen)
        }
    }

    private func storyStatusChip(title: String, color: Color) -> some View {
        Text(title)
            .font(.system(size: 10, weight: .black, design: .rounded))
            .tracking(1.5)
            .foregroundStyle(.black)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Capsule().fill(color))
    }
}
