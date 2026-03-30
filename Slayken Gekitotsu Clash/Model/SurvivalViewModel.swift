//
//  SurvivalViewModel.swift
//  Slayken Gekitotsu Clash
//
//  Created by Tufan Cakir on 29.03.26.
//

import Combine
import Foundation

final class SurvivalViewModel: ObservableObject {

    @Published var modes: [SurvivalMode] = []
    @Published var selectedMode: SurvivalMode?

    init() {
        modes = SurvivalLoader.load().modes
    }

    func select(_ mode: SurvivalMode) {
        selectedMode = mode
    }
}
