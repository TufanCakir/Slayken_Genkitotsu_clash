//
//  StartView.swift
//  Slayken Gekitotsu Clash
//
//  Created by Tufan Cakir on 29.03.26.
//

import SwiftUI

struct StartView: View {
    private struct Metrics {
        let size: CGSize

        var isCompactHeight: Bool {
            size.height < 780
        }

        var horizontalPadding: CGFloat {
            size.width < 390 ? 18 : 24
        }

        var verticalPadding: CGFloat {
            isCompactHeight ? 14 : 20
        }

        var heroOrbSize: CGFloat {
            min(size.width * 0.76, isCompactHeight ? 256 : 300)
        }

        var heroImageHeight: CGFloat {
            heroOrbSize * 1.06
        }

        var titleFontSize: CGFloat {
            size.width < 390 ? 30 : 20
        }

        var heroNameFontSize: CGFloat {
            isCompactHeight ? 22 : 26
        }

        var ctaHeight: CGFloat {
            isCompactHeight ? 68 : 78
        }

        var ctaTitleFontSize: CGFloat {
            isCompactHeight ? 21 : 24
        }

        var ctaSubtitleFontSize: CGFloat {
            isCompactHeight ? 9 : 10
        }
    }

    @EnvironmentObject var gameState: GameState

    @State private var breathe = false
    @State private var shimmer = false
    @State private var pulseCTA = false

    var body: some View {
        GeometryReader { geometry in
            let metrics = Metrics(size: geometry.size)

            ZStack {
                backgroundLayer

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 0) {
                        Spacer(minLength: metrics.isCompactHeight ? 12 : 24)

                        titleBlock(metrics: metrics)

                        Spacer(minLength: metrics.isCompactHeight ? 6 : 10)

                        heroDisplay(metrics: metrics)

                        Spacer(minLength: metrics.isCompactHeight ? 12 : 18)

                        ctaSection(metrics: metrics)

                        Spacer(minLength: metrics.isCompactHeight ? 18 : 24)

                        footer
                    }
                    .frame(minHeight: geometry.size.height, alignment: .top)
                    .padding(.horizontal, metrics.horizontalPadding)
                    .padding(.vertical, metrics.verticalPadding)
                }
            }
        }
        .onAppear {
            breathe = true
            shimmer = true
            pulseCTA = true
        }
        .onTapGesture {
            withAnimation(.easeOut(duration: 0.28)) {
                gameState.screen = .home
            }
        }
    }

    private var backgroundLayer: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.02, green: 0.02, blue: 0.07),
                    Color(red: 0.05, green: 0.01, blue: 0.17),
                    Color.black,
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color.cyan.opacity(0.18))
                .frame(width: 320, height: 320)
                .blur(radius: 40)
                .offset(x: -120, y: -250)

            Circle()
                .fill(Color.pink.opacity(0.2))
                .frame(width: 360, height: 360)
                .blur(radius: 44)
                .offset(x: 130, y: 120)

            AngularGradient(
                colors: [
                    .clear,
                    .white.opacity(0.08),
                    .clear,
                    .cyan.opacity(0.14),
                    .clear,
                    .pink.opacity(0.18),
                    .clear,
                ],
                center: .center
            )
            .ignoresSafeArea()
            .blendMode(.screen)
        }
    }

    private func titleBlock(metrics: Metrics) -> some View {
        VStack(spacing: 16) {
            Text("SLAYKEN GENKITOTSU CLASH")
                .font(
                    .system(
                        size: metrics.titleFontSize,
                        weight: .black,
                        design: .rounded
                    )
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            .white, .cyan.opacity(0.9), .pink.opacity(0.85),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .cyan.opacity(0.4), radius: 14)
                .scaleEffect(shimmer ? 1.01 : 0.99)
                .animation(
                    .easeInOut(duration: 2).repeatForever(autoreverses: true),
                    value: shimmer
                )

            Text("RIVAL SPIRITS • CLASH MODE • OFFLINE BATTLE")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .tracking(2.4)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.72))
        }
    }

    private func heroDisplay(metrics: Metrics) -> some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.cyan.opacity(0.34),
                            Color.pink.opacity(0.2),
                            Color.black.opacity(0.94),
                        ],
                        center: .center,
                        startRadius: 10,
                        endRadius: metrics.heroOrbSize * 0.57
                    )
                )
                .frame(width: metrics.heroOrbSize, height: metrics.heroOrbSize)
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.18), lineWidth: 8)
                )
                .overlay(
                    Circle()
                        .stroke(Color.cyan.opacity(0.5), lineWidth: 2)
                        .padding(12)
                )
                .shadow(color: .cyan.opacity(0.4), radius: 22)

            Image("card_riven_base")
                .resizable()
                .scaledToFit()
                .frame(height: metrics.heroImageHeight)
                .scaleEffect(breathe ? 1.03 : 0.99)
                .shadow(color: .white.opacity(0.12), radius: 8)
                .shadow(color: .cyan.opacity(0.35), radius: 26)
                .offset(y: -4)
                .animation(
                    .easeInOut(duration: 2.8).repeatForever(autoreverses: true),
                    value: breathe
                )
        }
    }

    private func ctaSection(metrics: Metrics) -> some View {
        VStack(spacing: 16) {
            ZStack {
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.95),
                                Color.cyan.opacity(0.92),
                                Color.pink.opacity(0.88),
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: metrics.ctaHeight)
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.45), lineWidth: 3)
                    )
                    .shadow(color: .cyan.opacity(0.38), radius: 16)
                    .scaleEffect(pulseCTA ? 1.02 : 0.98)
                    .animation(
                        .easeInOut(duration: 1.4).repeatForever(
                            autoreverses: true
                        ),
                        value: pulseCTA
                    )

                VStack(spacing: 4) {
                    Text("TAP TO ENTER")
                        .font(
                            .system(
                                size: metrics.ctaTitleFontSize,
                                weight: .black,
                                design: .rounded
                            )
                        )
                        .foregroundStyle(.black)
                }
            }

            Text("Build your fighter, unlock modes, and jump into the arena.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.72))
        }
    }

    private var footer: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Circle()
                    .fill(Color.cyan)
                    .frame(width: 7, height: 7)
                Circle()
                    .fill(Color.white.opacity(0.25))
                    .frame(width: 7, height: 7)
                Circle()
                    .fill(Color.white.opacity(0.25))
                    .frame(width: 7, height: 7)
            }

            Text("© 2026 Tufan Cakir")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.58))
        }
    }
}

#Preview {
    StartView()
        .environmentObject(GameState())
}
