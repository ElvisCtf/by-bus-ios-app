//
//  SwapperView.swift
//  ByBus
//
//  Created by Elvis Cheng on 5/3/2025.
//

import UIKit
import SnapKit

final class SwapperView: UIView {
    static let name = "SwapperView"

    private let cardView = UIView.plain(
        cornerRadius: DesignTokens.Radius.card,
        bgColor: DesignTokens.Color.surfaceCard
    )

    private let originDot = UIView()
    private let connectorLine = UIView.plain(bgColor: DesignTokens.Color.routeLine)
    private let destinIcon: UIImageView = {
        let config = UIImage.SymbolConfiguration(pointSize: 13, weight: .semibold)
        let iv = UIImageView(image: UIImage(systemName: "mappin.circle.fill", withConfiguration: config))
        iv.tintColor = DesignTokens.Color.destinationPin
        iv.contentMode = .scaleAspectFit
        return iv
    }()

    private let originLbl = UILabel.styled(id: UI.originLbl.id, lines: 2, style: .subheadline, weight: .regular, color: .secondaryLabel)
    private let divider = UIView.plain(bgColor: DesignTokens.Color.separator)
    private let destinLbl = UILabel.styled(id: UI.destinLbl.id, lines: 2, style: .headline, weight: .semibold, color: .label)

    let swapBtn = UIButton.icon(
        id: UI.swapBtn.id,
        imgName: "arrow.up.arrow.down",
        bgColor: .clear,
        imgColor: DesignTokens.Color.accent,
        symbolPointSize: 17,
        symbolWeight: .semibold
    )

    private let haptic = UIImpactFeedbackGenerator(style: .light)
    private var isRotated = false

    init() {
        super.init(frame: .zero)
        setUI()
        setLayout()
        registerForTraitChanges([UITraitUserInterfaceStyle.self]) { (self: Self, _) in
            self.originDot.layer.borderColor = DesignTokens.Color.originNode.resolvedColor(with: self.traitCollection).cgColor
        }
    }

    private func setUI() {
        originDot.backgroundColor = .clear
        originDot.layer.borderWidth = 1.75
        originDot.layer.borderColor = DesignTokens.Color.originNode.resolvedColor(with: traitCollection).cgColor
        originDot.layer.cornerRadius = 4.5

        swapBtn.accessibilityLabel = String(localized: "a11y_swap_direction")
    }

    private func setLayout() {
        addSubview(cardView)
        cardView.addSubview(originDot)
        cardView.addSubview(connectorLine)
        cardView.addSubview(destinIcon)
        cardView.addSubview(originLbl)
        cardView.addSubview(divider)
        cardView.addSubview(destinLbl)
        cardView.addSubview(swapBtn)

        cardView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }

        originDot.snp.makeConstraints {
            $0.leading.equalToSuperview().inset(14)
            $0.centerY.equalTo(originLbl)
            $0.size.equalTo(9)
        }

        destinIcon.snp.makeConstraints {
            $0.centerX.equalTo(originDot)
            $0.centerY.equalTo(destinLbl)
            $0.size.equalTo(15)
        }

        connectorLine.snp.makeConstraints {
            $0.centerX.equalTo(originDot)
            $0.top.equalTo(originDot.snp.bottom).offset(3)
            $0.bottom.equalTo(destinIcon.snp.top).offset(-3)
            $0.width.equalTo(1.5)
        }

        originLbl.snp.makeConstraints {
            $0.top.equalToSuperview().inset(10)
            $0.leading.equalTo(originDot.snp.trailing).offset(12)
            $0.trailing.equalTo(swapBtn.snp.leading).offset(-4)
        }

        divider.snp.makeConstraints {
            $0.top.equalTo(originLbl.snp.bottom).offset(8)
            $0.leading.equalTo(originLbl)
            $0.trailing.equalTo(originLbl)
            $0.height.equalTo(DesignTokens.hairline(in: traitCollection))
        }

        destinLbl.snp.makeConstraints {
            $0.top.equalTo(divider.snp.bottom).offset(8)
            $0.leading.trailing.equalTo(originLbl)
            $0.bottom.equalToSuperview().inset(10)
        }

        swapBtn.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(4)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(DesignTokens.Spacing.minTouchTarget)
        }
    }

    func setText(origin: String?, destin: String?) {
        originLbl.text = origin
        destinLbl.text = destin
        originLbl.accessibilityLabel = "\(String(localized: "from")) \(origin ?? "")"
        destinLbl.accessibilityLabel = "\(String(localized: "to")) \(destin ?? "")"
    }

    func swap() {
        haptic.impactOccurred()
        let temp = originLbl.text
        setText(origin: destinLbl.text, destin: temp)

        isRotated.toggle()
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        UIView.animate(withDuration: 0.22, delay: 0, options: [.curveEaseInOut]) {
            self.swapBtn.transform = self.isRotated ? CGAffineTransform(rotationAngle: .pi) : .identity
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

// MARK: - Accessibility Identifier
extension SwapperView {
    enum UI: String {
        case originLbl = "originLabel"
        case destinLbl = "destinationLabel"
        case swapBtn   = "swapButton"

        var id: String {
            return "\(name)_\(rawValue)"
        }
    }
}
