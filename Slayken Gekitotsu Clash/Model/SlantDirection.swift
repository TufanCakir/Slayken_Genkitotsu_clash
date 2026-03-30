//
//  SlantDirection.swift
//  Slayken Gekitotsu Clash
//
//  Created by Tufan Cakir on 29.03.26.
//

import Foundation

enum SlantDirection {
    case left
    case right
}

struct GameHUDModel {
    let leftName: String
    let rightName: String
    let leftHealth: CGFloat
    let rightHealth: CGFloat
    let time: Int
}
