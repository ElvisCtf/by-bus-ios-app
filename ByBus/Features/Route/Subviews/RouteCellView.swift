//
//  RouteCellView.swift
//  ByBus
//
//  Created by Elvis Cheng on 9/12/2024.
//

import UIKit
import SnapKit

final class RouteCellView: UITableViewCell {
    static let reuseID = "RouteCellView"

    private let cardView = UIView.plain(
        cornerRadius: DesignTokens.Radius.card,
        bgColor: DesignTokens.Color.surfaceCard
    )
    private let routePlate = RoutePlateView(routeNoID: UI.routeNo.id, companyID: UI.company.id)

    private let originDot = UIView()
    private let connectorLine = UIView.plain(bgColor: DesignTokens.Color.routeLine)
    private let destinDot = UIView()

    private let originLbl = UILabel.styled(id: UI.origin.id, lines: 0, style: .subheadline, weight: .regular, color: .secondaryLabel)
    private let destinLbl = UILabel.styled(id: UI.destin.id, lines: 0, style: .headline, weight: .semibold, color: .label)
    private let textStack = UIStackView.vertical(spacing: 4, padding: .zero, distribution: .fill, alignment: .fill)

    private let chevronView: UIImageView = {
        let config = UIImage.SymbolConfiguration(textStyle: .footnote, scale: .medium)
        let image = UIImage(systemName: "chevron.right", withConfiguration: config)?
            .applyingSymbolConfiguration(.init(weight: .semibold))
        let iv = UIImageView(image: image)
        iv.tintColor = .tertiaryLabel
        iv.contentMode = .scaleAspectFit
        iv.setContentHuggingPriority(.required, for: .horizontal)
        iv.setContentCompressionResistancePriority(.required, for: .horizontal)
        return iv
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setUI()
        setLayout()
        registerForTraitChanges([UITraitUserInterfaceStyle.self]) { (self: Self, _) in
            self.originDot.layer.borderColor = DesignTokens.Color.originNode.resolvedColor(with: self.traitCollection).cgColor
        }
    }

    private func setUI() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        originDot.backgroundColor = .clear
        originDot.layer.borderWidth = 1.5
        originDot.layer.borderColor = DesignTokens.Color.originNode.resolvedColor(with: traitCollection).cgColor
        originDot.layer.cornerRadius = 3.5

        destinDot.backgroundColor = DesignTokens.Color.accent
        destinDot.layer.cornerRadius = 3.5

        isAccessibilityElement = true
        accessibilityTraits = .button
    }

    private func setLayout() {
        contentView.addSubview(cardView)
        cardView.addSubview(routePlate)
        cardView.addSubview(originDot)
        cardView.addSubview(connectorLine)
        cardView.addSubview(destinDot)
        cardView.addSubview(textStack)
        cardView.addSubview(chevronView)

        textStack.addSubviews([originLbl, destinLbl])

        cardView.snp.makeConstraints {
            $0.top.equalToSuperview().inset(DesignTokens.Spacing.xs)
            $0.bottom.equalToSuperview().inset(DesignTokens.Spacing.xs)
            $0.leading.trailing.equalToSuperview().inset(DesignTokens.Spacing.lg)
        }

        routePlate.snp.makeConstraints {
            $0.leading.equalToSuperview().inset(DesignTokens.Spacing.md)
            $0.centerY.equalToSuperview()
            $0.top.greaterThanOrEqualToSuperview().inset(DesignTokens.Spacing.md)
            $0.bottom.lessThanOrEqualToSuperview().inset(DesignTokens.Spacing.md)
        }

        originDot.snp.makeConstraints {
            $0.leading.equalTo(routePlate.snp.trailing).offset(DesignTokens.Spacing.md)
            $0.centerY.equalTo(originLbl.snp.centerY)
            $0.size.equalTo(7)
        }

        destinDot.snp.makeConstraints {
            $0.centerX.equalTo(originDot)
            $0.centerY.equalTo(destinLbl.snp.centerY)
            $0.size.equalTo(7)
        }

        connectorLine.snp.makeConstraints {
            $0.centerX.equalTo(originDot)
            $0.top.equalTo(originDot.snp.bottom).offset(2)
            $0.bottom.equalTo(destinDot.snp.top).offset(-2)
            $0.width.equalTo(1.5)
        }

        textStack.snp.makeConstraints {
            $0.leading.equalTo(originDot.snp.trailing).offset(10)
            $0.top.bottom.equalToSuperview().inset(DesignTokens.Spacing.md)
            $0.trailing.equalTo(chevronView.snp.leading).offset(-DesignTokens.Spacing.sm)
        }

        chevronView.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(DesignTokens.Spacing.md)
            $0.centerY.equalToSuperview()
        }
    }

    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        let targetColor = highlighted ? DesignTokens.Color.surfaceCardHighlight : DesignTokens.Color.surfaceCard
        if animated && !UIAccessibility.isReduceMotionEnabled {
            UIView.animate(withDuration: 0.12) {
                self.cardView.backgroundColor = targetColor
            }
        } else {
            cardView.backgroundColor = targetColor
        }
    }

    func setText(with route: Route) {
        let company = route.company?.name ?? ""
        let routeNo = route.routeNo ?? ""
        let origin = route.origin.value
        let destin = route.destination.value

        routePlate.configure(routeNo: routeNo, company: company)
        originLbl.text = origin
        destinLbl.text = destin

        accessibilityLabel = "\(company) \(routeNo), \(String(localized: "from")) \(origin), \(String(localized: "to")) \(destin)"
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

// MARK: - Accessibility Identifier
extension RouteCellView {
    enum UI: String {
        case company = "companyLabel"
        case routeNo = "routeNumberLabel"
        case destin  = "destinationLabel"
        case origin  = "originLabel"

        var id: String {
            return "\(reuseID)_\(rawValue)"
        }
    }
}
