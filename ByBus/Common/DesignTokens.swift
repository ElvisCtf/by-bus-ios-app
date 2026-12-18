//
//  DesignTokens.swift
//  ByBus
//

import UIKit

enum DesignTokens {
    enum Color {
        /// Hong Kong transit amber accent.
        /// Light: #B45309 (5.02:1 on #FFFFFF, 4.50:1 on #F2F2F7), High Contrast: #92400E.
        /// Dark: #FBBF24 (10.19:1 on #1C1C1E), High Contrast: #FDE047.
        static let accent = UIColor(named: "AccentColor") ?? UIColor { traits in
            switch (traits.userInterfaceStyle, traits.accessibilityContrast) {
            case (.dark, .high):
                return UIColor(red: 0.992, green: 0.878, blue: 0.278, alpha: 1)
            case (.dark, _):
                return UIColor(red: 0.984, green: 0.749, blue: 0.141, alpha: 1)
            case (_, .high):
                return UIColor(red: 0.573, green: 0.251, blue: 0.055, alpha: 1)
            default:
                return UIColor(red: 0.706, green: 0.325, blue: 0.035, alpha: 1)
            }
        }

        /// Signature Hong Kong Citybus yellow route plate background.
        static let routePlateBackground = UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.898, green: 0.698, blue: 0.133, alpha: 1) // #E5B222
                : UIColor(red: 1.000, green: 0.780, blue: 0.173, alpha: 1) // #FFC72C
        }

        /// High-contrast near-black ink for route plates (11.21:1 on #FFC72C).
        static let routePlateInk = UIColor(red: 0.110, green: 0.098, blue: 0.090, alpha: 1) // #1C1917

        static let surfaceGrouped: UIColor = .systemGroupedBackground
        static let surfaceCard: UIColor = .secondarySystemGroupedBackground
        static let surfaceCardHighlight: UIColor = .tertiarySystemFill
        static let separator: UIColor = .separator
        static let originNode: UIColor = .secondaryLabel
        static let destinationPin: UIColor = .systemRed
        static let routeLine: UIColor = .systemGray3
    }

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        static let minTouchTarget: CGFloat = 44
    }

    enum Radius {
        static let badge: CGFloat = 8
        static let card: CGFloat = 12
    }

    enum Typography {
        static func font(for style: UIFont.TextStyle, weight: UIFont.Weight = .regular) -> UIFont {
            let descriptor = UIFontDescriptor.preferredFontDescriptor(withTextStyle: style)
            let base = UIFont.systemFont(ofSize: descriptor.pointSize, weight: weight)
            return UIFontMetrics(forTextStyle: style).scaledFont(for: base)
        }

        static func monospacedDigit(for style: UIFont.TextStyle, weight: UIFont.Weight = .semibold) -> UIFont {
            let descriptor = UIFontDescriptor.preferredFontDescriptor(withTextStyle: style)
            let base = UIFont.monospacedDigitSystemFont(ofSize: descriptor.pointSize, weight: weight)
            return UIFontMetrics(forTextStyle: style).scaledFont(for: base)
        }
    }

    static func hairline(in traitCollection: UITraitCollection? = nil) -> CGFloat {
        let scale = traitCollection?.displayScale ?? 0
        return scale > 0 ? 1.0 / scale : 0.5
    }
}
