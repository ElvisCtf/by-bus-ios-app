//
//  BookmarkCellView.swift
//  ByBus
//
//  Created by Elvis Cheng on 18/3/2025.
//

import UIKit
import SnapKit

final class BookmarkCellView: UITableViewCell {
    static let reuseID = "BookmarkCellView"

    private let cardView = UIView.plain(
        cornerRadius: DesignTokens.Radius.card,
        bgColor: DesignTokens.Color.surfaceCard
    )
    private let routePlate = RoutePlateView(routeNoID: UI.routeNo.id, companyID: UI.company.id)
    private let stopLbl = UILabel.styled(id: UI.stop.id, lines: 0, style: .headline, weight: .semibold, color: .label)
    private let directionLbl = UILabel.styled(id: UI.destin.id, lines: 0, style: .subheadline, weight: .regular, color: .secondaryLabel)
    private let textStack = UIStackView.vertical(spacing: 4, padding: .zero, distribution: .fill, alignment: .fill)

    private let chevronView: UIImageView = {
        let config = UIImage.SymbolConfiguration(textStyle: .footnote, scale: .medium)
        let image = UIImage(systemName: "chevron.down", withConfiguration: config)?
            .applyingSymbolConfiguration(.init(weight: .semibold))
        let iv = UIImageView(image: image)
        iv.tintColor = .tertiaryLabel
        iv.contentMode = .scaleAspectFit
        iv.setContentHuggingPriority(.required, for: .horizontal)
        iv.setContentCompressionResistancePriority(.required, for: .horizontal)
        return iv
    }()

    private let separator = UIView.plain(bgColor: DesignTokens.Color.separator)
    private let etaView = EtaView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setUI()
        setLayout()
    }

    private func setUI() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        separator.isHidden = true
        isAccessibilityElement = true
        accessibilityTraits = .button
    }

    private func setLayout() {
        contentView.addSubview(cardView)
        cardView.addSubview(routePlate)
        cardView.addSubview(textStack)
        cardView.addSubview(chevronView)
        cardView.addSubview(separator)
        cardView.addSubview(etaView)

        textStack.addSubviews([stopLbl, directionLbl])

        cardView.snp.makeConstraints {
            $0.top.equalToSuperview().inset(DesignTokens.Spacing.xs)
            $0.bottom.equalToSuperview().inset(DesignTokens.Spacing.xs).priority(999)
            $0.leading.trailing.equalToSuperview().inset(DesignTokens.Spacing.lg)
        }

        routePlate.snp.makeConstraints {
            $0.leading.equalToSuperview().inset(DesignTokens.Spacing.md)
            $0.centerY.equalTo(textStack)
            $0.top.greaterThanOrEqualToSuperview().inset(DesignTokens.Spacing.md)
        }

        textStack.snp.makeConstraints {
            $0.leading.equalTo(routePlate.snp.trailing).offset(DesignTokens.Spacing.md)
            $0.top.equalToSuperview().inset(DesignTokens.Spacing.md)
            $0.trailing.equalTo(chevronView.snp.leading).offset(-DesignTokens.Spacing.sm)
        }

        chevronView.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(DesignTokens.Spacing.md)
            $0.centerY.equalTo(textStack)
        }

        separator.snp.makeConstraints {
            $0.top.greaterThanOrEqualTo(textStack.snp.bottom).offset(DesignTokens.Spacing.md)
            $0.top.greaterThanOrEqualTo(routePlate.snp.bottom).offset(DesignTokens.Spacing.md)
            $0.leading.trailing.equalToSuperview().inset(DesignTokens.Spacing.lg)
            $0.height.equalTo(DesignTokens.hairline(in: traitCollection))
        }

        etaView.snp.makeConstraints {
            $0.top.equalTo(separator.snp.bottom)
            $0.leading.bottom.trailing.equalToSuperview()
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

    func setText(with bookmark: BusStopBookmark, etaState: EtaLoadState, isExpanded: Bool) {
        let company = Company.ctb.name
        let destination = bookmark.destination.value
        let stopName = bookmark.name.value

        routePlate.configure(routeNo: bookmark.routeNo, company: company)
        stopLbl.text = stopName
        directionLbl.text = "\(String(localized: "to")) \(destination)"

        etaView.configure(state: isExpanded ? etaState : .idle, isSaved: true, showsBookmarkButton: false)
        separator.isHidden = !isExpanded

        let targetTransform: CGAffineTransform = isExpanded ? CGAffineTransform(rotationAngle: .pi) : .identity
        chevronView.transform = targetTransform

        accessibilityLabel = "\(company) \(bookmark.routeNo), \(stopName), \(String(localized: "to")) \(destination)"
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

// MARK: - Accessibility Identifier
extension BookmarkCellView {
    enum UI: String {
        case company = "companyLabel"
        case routeNo = "routeNumberLabel"
        case destin  = "destinationLabel"
        case stop    = "stopLabel"

        var id: String {
            return "\(reuseID)_\(rawValue)"
        }
    }
}
