

import SwiftUI

enum Level: Int, CaseIterable {
    case l1 = 1, l2, l3, l4

    init(progress: Double) {
        let index = min(max(Int(progress * 4), 0), 3)
        self = Level.allCases[index]
    }

    var gridCount: Int {
        switch self {
        case .l1: return 3
        case .l2: return 4
        case .l3: return 6
        case .l4: return 9
        }
    }

    var litWindow: Double {
        switch self {
        case .l1: return 1.2
        case .l2: return 0.9
        case .l3: return 0.7
        case .l4: return 0.55
        }
    }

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
