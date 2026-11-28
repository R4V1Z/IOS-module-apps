//
//  Card.swift
//  TapFrenzy
//

import Foundation

/// One card on the Light It Up grid.
struct Card: Identifiable {
    let id = UUID()
    var isLit = false
}
