//
//  RoutePlateView.swift
//  ByBus
//

import UIKit
import SnapKit

/// Signature Hong Kong bus-stop route plate: high-contrast tabular route number
/// on Citybus yellow with a compact operator label beneath.
final class RoutePlateView: UIView {
    private let plateView = UIView.plain(
        cornerRadius: DesignTokens.Radius.badge,
        bgColor: DesignTokens.Color.routePlateBackground
    )

    let routeNoLabel = UILabel.styled(
        lines: 1,
        alignment: .center,
        style: .title3,
        weight: .bold,
        color: DesignTokens.Color.routePlateInk,
        monospacedDigits: true
    )

    let companyLabel = UILabel.styled(
        lines: 1,
        alignment: .center,
        style: .caption2,
        weight: .medium,
        color: .secondaryLabel
    )

    private var plateWidthConstraint: Constraint?

    init(routeNoID: String = "", companyID: String = "") {
        super.init(frame: .zero)
        routeNoLabel.addAccessibilityID(routeNoID)
        companyLabel.addAccessibilityID(companyID)
        routeNoLabel.adjustsFontSizeToFitWidth = true
        routeNoLabel.minimumScaleFactor = 0.75
        setLayout()
        registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) { (self: Self, _) in
            self.updatePlateWidth()
        }
    }

    private func setLayout() {
        addSubview(plateView)
        plateView.addSubview(routeNoLabel)
        addSubview(companyLabel)

        plateView.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            plateWidthConstraint = $0.width.equalTo(Self.scaledPlateWidth()).constraint
            $0.height.greaterThanOrEqualTo(36)
        }

        routeNoLabel.snp.makeConstraints {
            $0.top.bottom.equalToSuperview().inset(6)
            $0.leading.trailing.equalToSuperview().inset(8)
        }

        companyLabel.snp.makeConstraints {
            $0.top.equalTo(plateView.snp.bottom).offset(4)
            $0.leading.trailing.bottom.equalToSuperview()
        }

        routeNoLabel.setContentHuggingPriority(.required, for: .horizontal)
        companyLabel.setContentHuggingPriority(.required, for: .horizontal)
        routeNoLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
    }

    private func updatePlateWidth() {
        plateWidthConstraint?.update(offset: Self.scaledPlateWidth())
    }

    private static func scaledPlateWidth() -> CGFloat {
        min(max(UIFontMetrics(forTextStyle: .title3).scaledValue(for: 72), 72), 112)
    }

    func configure(routeNo: String?, company: String?) {
        routeNoLabel.text = routeNo
        companyLabel.text = company
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
