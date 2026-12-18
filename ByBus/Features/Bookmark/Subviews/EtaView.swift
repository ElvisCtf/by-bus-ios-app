//
//  EtaView.swift
//  ByBus
//
//  Created by Elvis Cheng on 21/3/2025.
//

import UIKit
import SnapKit

struct EtaDisplayItem: Equatable {
    let relativeText: String
    let clockText: String

    init(date: Date, now: Date = Date()) {
        self.relativeText = date.etaRelativeText(from: now)
        self.clockText = date.hhmm()
    }

    init(relativeText: String, clockText: String) {
        self.relativeText = relativeText
        self.clockText = clockText
    }
}

enum EtaLoadState: Equatable {
    case idle
    case loading
    case loaded([EtaDisplayItem])
    case empty
}

final class EtaView: UIView {
    private let contentContainer = UIView()
    private let etaStack = UIStackView.vertical(spacing: 8, padding: .zero, distribution: .fill, alignment: .fill)
    private let statusStack = UIStackView.horizontal(spacing: 8, padding: .zero, distribution: .fill, alignment: .center)
    private let spinner = UIActivityIndicatorView(style: .medium)
    private let statusLabel = UILabel.styled(lines: 0, style: .subheadline, weight: .regular, color: .secondaryLabel)

    let bookmarkBtn = UIButton.selected(id: UI.bookmarkBtn.id, normalImg: "bookmark", selectedImg: "bookmark.fill")
    private let haptic = UIImpactFeedbackGenerator(style: .light)

    private var topConstraint: Constraint?
    private var bottomConstraint: Constraint?
    private var bookmarkWidthConstraint: Constraint?

    init() {
        super.init(frame: .zero)
        setUI()
        setLayout()
        setBinding()
    }

    private func setUI() {
        clipsToBounds = true
        spinner.hidesWhenStopped = true
        spinner.color = DesignTokens.Color.accent
        etaStack.accessibilityIdentifier = UI.arrivalTimeLbl.id
        bookmarkBtn.isHidden = true
        statusStack.isHidden = true
        etaStack.isHidden = true
    }

    private func setLayout() {
        addSubview(contentContainer)
        contentContainer.addSubview(etaStack)
        contentContainer.addSubview(statusStack)
        statusStack.addSubviews([spinner, statusLabel])
        addSubview(bookmarkBtn)

        contentContainer.snp.makeConstraints {
            topConstraint = $0.top.equalToSuperview().inset(0).constraint
            bottomConstraint = $0.bottom.equalToSuperview().inset(0).priority(999).constraint
            $0.leading.equalToSuperview().inset(DesignTokens.Spacing.lg)
            $0.trailing.equalTo(bookmarkBtn.snp.leading).offset(-DesignTokens.Spacing.sm)
        }

        etaStack.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }

        statusStack.snp.makeConstraints {
            $0.top.bottom.leading.equalToSuperview()
            $0.trailing.lessThanOrEqualToSuperview()
        }

        bookmarkBtn.snp.makeConstraints {
            $0.centerY.equalTo(contentContainer)
            $0.trailing.equalToSuperview().inset(DesignTokens.Spacing.xs)
            bookmarkWidthConstraint = $0.width.equalTo(DesignTokens.Spacing.minTouchTarget).constraint
            $0.height.equalTo(DesignTokens.Spacing.minTouchTarget)
        }
    }

    private func setBinding() {
        bookmarkBtn.addAction(UIAction { [weak self] _ in
            self?.haptic.impactOccurred()
        }, for: .touchUpInside)
    }

    func configure(state: EtaLoadState, isSaved: Bool = true, showsBookmarkButton: Bool = true) {
        bookmarkBtn.isSelected = isSaved
        updateBookmarkAccessibility(isSaved: isSaved)

        let isVisible = state != .idle
        let showBookmark = isVisible && showsBookmarkButton
        bookmarkBtn.isHidden = !showBookmark
        bookmarkWidthConstraint?.update(offset: showBookmark ? DesignTokens.Spacing.minTouchTarget : 0)

        let verticalPadding: CGFloat = isVisible ? DesignTokens.Spacing.md : 0
        topConstraint?.update(inset: verticalPadding)
        bottomConstraint?.update(inset: verticalPadding)

        etaStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        switch state {
        case .idle:
            spinner.stopAnimating()
            statusStack.isHidden = true
            etaStack.isHidden = true

        case .loading:
            etaStack.isHidden = true
            statusStack.isHidden = false
            statusLabel.text = String(localized: "eta_loading")
            spinner.startAnimating()

        case .empty:
            spinner.stopAnimating()
            etaStack.isHidden = true
            statusStack.isHidden = false
            statusLabel.text = String(localized: "eta_empty")

        case .loaded(let items):
            spinner.stopAnimating()
            if items.isEmpty {
                etaStack.isHidden = true
                statusStack.isHidden = false
                statusLabel.text = String(localized: "eta_empty")
                return
            }
            statusStack.isHidden = true
            etaStack.isHidden = false
            for (index, item) in items.prefix(3).enumerated() {
                etaStack.addArrangedSubview(makeEtaRow(item: item, isPrimary: index == 0))
            }
        }
    }

    func updateBookmarkAccessibility(isSaved: Bool) {
        bookmarkBtn.accessibilityLabel = isSaved
            ? String(localized: "a11y_bookmark_remove")
            : String(localized: "a11y_bookmark_add")
    }

    private func makeEtaRow(item: EtaDisplayItem, isPrimary: Bool) -> UIView {
        let row = UIStackView.horizontal(spacing: 10, padding: .zero, distribution: .fill, alignment: .firstBaseline)

        let relativeLbl = UILabel.styled(
            lines: 1,
            style: isPrimary ? .headline : .subheadline,
            weight: isPrimary ? .semibold : .regular,
            color: isPrimary ? DesignTokens.Color.accent : .label,
            monospacedDigits: true,
            text: item.relativeText
        )
        relativeLbl.setContentHuggingPriority(.required, for: .horizontal)

        let clockLbl = UILabel.styled(
            lines: 1,
            style: .subheadline,
            weight: .regular,
            color: .secondaryLabel,
            monospacedDigits: true,
            text: item.clockText
        )

        let spacer = UIView()
        spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)

        row.addSubviews([relativeLbl, clockLbl, spacer])
        return row
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

extension EtaView {
    enum UI: String {
        case arrivalTimeLbl = "arrivalTimeLabel"
        case bookmarkBtn    = "bookmarkButton"

        var id: String {
            return "EtaView_\(rawValue)"
        }
    }
}
