//
//  Level.swift
//  TapFrenzy
//
//  Light It Up difficulty. The round is split into four equal parts,
//  one per level. Each level has more cards and a shorter lit window.
//
//  60-second round:
//    L1   0–15s   3 cards   1.20s window
//    L2  15–30s   4 cards   0.90s window
//    L3  30–45s   6 cards   0.70s window
//    L4  45–60s   9 cards   0.55s window
//

import SwiftUI

enum Level: Int, CaseIterable {
    case l1 = 1, l2, l3, l4

    /// The level for how far through the round we are (0 … 1).
    init(progress: Double) {
        let index = min(max(Int(progress * 4), 0), 3)
        self = Level.allCases[index]
    }

    /// Number of cards on the grid.
    var gridCount: Int {
        switch self {
        case .l1: return 3
        case .l2: return 4
        case .l3: return 6
        case .l4: return 9
        }
    }

    /// How long a card stays lit, in seconds.
    var litWindow: Double {
        switch self {
        case .l1: return 1.2
        case .l2: return 0.9
        case .l3: return 0.7
        case .l4: return 0.55
        }
    }

    /// Glow colour for the lit card — a new colour each level.
    var color: Color {
        switch self {
        case .l1: return .cyan
        case .l2: return .yellow
        case .l3: return .orange
        case .l4: return .white
        }
    }

    /// Grid columns. Landscape gets wider rows.
    func columns(landscape: Bool) -> Int {
        switch self {
        case .l1: return 3
        case .l2: return landscape ? 4 : 2
        case .l3: return landscape ? 3 : 2
        case .l4: return 3
        }
    }
}
