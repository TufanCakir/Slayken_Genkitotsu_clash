//
//  AssetName.swift
//  Slayken Gekitotsu Clash
//
//  Created by Tufan Cakir on 29.03.26.
//

enum AssetName {

    static func character(
        key: String,
        skin: String,
        state: String
    ) -> String {
        "card_\(key)_\(skin)_\(state)"
    }

    static func preview(
        key: String,
        skin: String
    ) -> String {
        "card_\(key)_\(skin)"
    }
}
