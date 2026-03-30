//
//  SkinItem.swift
//  Slayken Gekitotsu Clash
//
//  Created by Tufan Cakir on 29.03.26.
//

import Foundation

struct SkinItem: Codable, Identifiable {
    let id: String
    let name: String
    let previewImage: String
    let fighterSprite: String
    let price: Int
    let currency: Currency
}
