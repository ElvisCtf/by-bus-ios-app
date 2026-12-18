//
//  UILabel+Ext.swift
//  ByBus
//
//  Created by Elvis Cheng on 10/3/2025.
//

import UIKit
import SnapKit

extension UILabel {
    static func styled(
        id: String = "",
        lines: Int = 0,
        alignment: NSTextAlignment = .natural,
        style: UIFont.TextStyle,
        weight: UIFont.Weight = .regular,
        color: UIColor = .label,
        monospacedDigits: Bool = false,
        text: String? = nil
    ) -> UILabel {
        let lbl = UILabel()
        lbl.addAccessibilityID(id)
        lbl.numberOfLines = lines
        lbl.textAlignment = alignment
        lbl.font = monospacedDigits
            ? DesignTokens.Typography.monospacedDigit(for: style, weight: weight)
            : DesignTokens.Typography.font(for: style, weight: weight)
        lbl.adjustsFontForContentSizeCategory = true
        lbl.textColor = color
        lbl.text = text
        return lbl
    }

    static func plain(
        id: String = "",
        lines: Int = 0,
        alignment: NSTextAlignment = .left,
        weight: UIFont.Weight,
        size: CGFloat,
        color: UIColor,
        text: String? = ""
    ) -> UILabel {
        let lbl = UILabel()
        lbl.addAccessibilityID(id)
        lbl.numberOfLines = lines
        lbl.textAlignment = alignment
        let baseFont = UIFont.systemFont(ofSize: size, weight: weight)
        lbl.font = UIFontMetrics(forTextStyle: Self.textStyle(for: size)).scaledFont(for: baseFont)
        lbl.adjustsFontForContentSizeCategory = true
        lbl.textColor = color
        lbl.text = text
        return lbl
    }

    private static func textStyle(for size: CGFloat) -> UIFont.TextStyle {
        switch size {
        case ..<13: return .caption1
        case ..<15: return .footnote
        case ..<17: return .subheadline
        case ..<20: return .body
        default: return .title3
        }
    }

    static func withIcon(imgName: String, imgSize: CGFloat, spacing: CGFloat, lbl: UILabel) -> UIView {
        let view = UIView(frame: .zero)
        let img = UIImageView(image: UIImage(named: imgName))
        view.addSubview(img)
        view.addSubview(lbl)

        img.snp.makeConstraints {
            $0.leading.top.bottom.equalToSuperview()
            $0.size.equalTo(imgSize)
        }

        lbl.snp.makeConstraints {
            $0.centerY.equalTo(img.snp.centerY)
            $0.leading.equalTo(img.snp.trailing).offset(spacing)
            $0.trailing.equalToSuperview()
        }

        return view
    }
}
