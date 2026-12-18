//
//  UIButton+Ext.swift
//  ByBus
//
//  Created by Elvis Cheng on 10/3/2025.
//

import UIKit

extension UIButton {
    static func filled(id: String = "", weight: UIFont.Weight, size: CGFloat, textColor: UIColor, text: String? = "", bgColor: UIColor, cornerRadius: CGFloat, padding: NSDirectionalEdgeInsets) -> UIButton {
        var config = UIButton.Configuration.filled()
        config.title = text
        config.baseBackgroundColor = bgColor
        config.baseForegroundColor = textColor
        config.contentInsets = padding
        config.background.cornerRadius = cornerRadius
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            let base = UIFont.systemFont(ofSize: size, weight: weight)
            outgoing.font = UIFontMetrics(forTextStyle: .body).scaledFont(for: base)
            return outgoing
        }

        let btn = UIButton(configuration: config)
        btn.addAccessibilityID(id)
        return btn
    }

    static func icon(
        id: String = "",
        imgName: String,
        bgColor: UIColor = .clear,
        imgColor: UIColor = DesignTokens.Color.accent,
        symbolPointSize: CGFloat = 18,
        symbolWeight: UIImage.SymbolWeight = .semibold
    ) -> UIButton {
        var config = bgColor == .clear ? UIButton.Configuration.plain() : UIButton.Configuration.filled()
        let symbolConfig = UIImage.SymbolConfiguration(pointSize: symbolPointSize, weight: symbolWeight)
        config.image = UIImage(systemName: imgName, withConfiguration: symbolConfig)
        config.imagePlacement = .all
        config.contentInsets = .zero
        if bgColor != .clear {
            config.baseBackgroundColor = bgColor
            config.cornerStyle = .capsule
        }
        config.baseForegroundColor = imgColor

        let btn = UIButton(configuration: config)
        btn.addAccessibilityID(id)
        return btn
    }

    static func selected(
        id: String = "",
        normalImg: String,
        selectedImg: String,
        color: UIColor? = nil,
        symbolPointSize: CGFloat = 19,
        symbolWeight: UIImage.SymbolWeight = .medium
    ) -> UIButton {
        var config = UIButton.Configuration.plain()
        config.contentInsets = .zero
        config.baseForegroundColor = color ?? DesignTokens.Color.accent
        config.background.backgroundColor = .clear

        let btn = UIButton(configuration: config)
        btn.addAccessibilityID(id)
        let symbolConfig = UIImage.SymbolConfiguration(pointSize: symbolPointSize, weight: symbolWeight)
        btn.configurationUpdateHandler = { button in
            var updated = button.configuration ?? UIButton.Configuration.plain()
            let name = button.isSelected ? selectedImg : normalImg
            updated.image = UIImage(systemName: name, withConfiguration: symbolConfig)
            updated.background.backgroundColor = .clear
            button.configuration = updated
        }
        return btn
    }
}
