//
//  BusStopCellView.swift
//  ByBus
//
//  Created by Elvis Cheng on 7/3/2025.
//

import UIKit
import SnapKit

final class BusStopCellView: UITableViewCell {
    static let reuseID = "BusStopCellView"

    var onSelect: ((BusStop) -> Void)?
    private var busStop: BusStop?

    private let cardView = UIView.plain(
        cornerRadius: DesignTokens.Radius.card,
        bgColor: DesignTokens.Color.surfaceCard
    )

    private let indexBadge = UIView.plain(cornerRadius: 14, bgColor: .secondarySystemFill)
    private let indexLbl = UILabel.styled(lines: 1, alignment: .center, style: .caption1, weight: .semibold, color: .label, monospacedDigits: true)
    private let nameLbl = UILabel.styled(id: UI.busStopNameLbl.id, lines: 0, style: .body, weight: .regular, color: .label)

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
        setBinding()
    }

    private func setUI() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        separator.isHidden = true
        indexLbl.adjustsFontSizeToFitWidth = true
        indexLbl.minimumScaleFactor = 0.7
    }

    private func setLayout() {
        contentView.addSubview(cardView)
        cardView.addSubview(indexBadge)
        indexBadge.addSubview(indexLbl)
        cardView.addSubview(nameLbl)
        cardView.addSubview(chevronView)
        cardView.addSubview(separator)
        cardView.addSubview(etaView)

        cardView.snp.makeConstraints {
            $0.top.equalToSuperview().inset(DesignTokens.Spacing.xs)
            $0.bottom.equalToSuperview().inset(DesignTokens.Spacing.xs).priority(999)
            $0.leading.trailing.equalToSuperview().inset(DesignTokens.Spacing.lg)
        }

        indexBadge.snp.makeConstraints {
            $0.leading.equalToSuperview().inset(DesignTokens.Spacing.md)
            $0.centerY.equalTo(nameLbl)
            $0.width.equalTo(28)
            $0.height.equalTo(28)
        }

        indexLbl.snp.makeConstraints {
            $0.center.equalToSuperview()
            $0.leading.trailing.equalToSuperview().inset(2)
        }

        nameLbl.snp.makeConstraints {
            $0.top.equalToSuperview().inset(12)
            $0.leading.equalTo(indexBadge.snp.trailing).offset(DesignTokens.Spacing.md)
            $0.trailing.equalTo(chevronView.snp.leading).offset(-DesignTokens.Spacing.sm)
        }

        chevronView.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(DesignTokens.Spacing.md)
            $0.centerY.equalTo(nameLbl)
        }

        separator.snp.makeConstraints {
            $0.top.equalTo(nameLbl.snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview().inset(DesignTokens.Spacing.lg)
            $0.height.equalTo(DesignTokens.hairline(in: traitCollection))
        }

        etaView.snp.makeConstraints {
            $0.top.equalTo(separator.snp.bottom)
            $0.leading.bottom.trailing.equalToSuperview()
        }
    }

    private func setBinding() {
        etaView.bookmarkBtn.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.etaView.bookmarkBtn.isSelected.toggle()
            self.etaView.updateBookmarkAccessibility(isSaved: self.etaView.bookmarkBtn.isSelected)
            if let busStop = self.busStop {
                self.onSelect?(busStop)
            }
        }, for: .touchUpInside)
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

    func setText(with busStop: BusStop) {
        self.busStop = busStop
        indexLbl.text = "\(busStop.index)"
        nameLbl.text = busStop.name.value
        nameLbl.font = DesignTokens.Typography.font(for: .body, weight: busStop.isExpanded ? .semibold : .regular)

        if busStop.isExpanded {
            indexBadge.backgroundColor = DesignTokens.Color.routePlateBackground
            indexLbl.textColor = DesignTokens.Color.routePlateInk
        } else {
            indexBadge.backgroundColor = .secondarySystemFill
            indexLbl.textColor = .label
        }

        etaView.configure(state: busStop.isExpanded ? busStop.etaState : .idle, isSaved: busStop.isSaved, showsBookmarkButton: true)
        separator.isHidden = !busStop.isExpanded
        chevronView.transform = busStop.isExpanded ? CGAffineTransform(rotationAngle: .pi) : .identity
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

// MARK: - Accessibility Identifier
extension BusStopCellView {
    enum UI: String {
        case busStopNameLbl = "busStopNameLabel"

        var id: String {
            return "\(reuseID)_\(rawValue)"
        }
    }
}
