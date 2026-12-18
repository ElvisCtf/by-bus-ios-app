//
//  SettingViewController.swift
//  ByBus
//
//  Created by Elvis Cheng on 26/11/2024.
//

import UIKit

final class SettingViewController: UITableViewController {
    private enum Row: Int, CaseIterable {
        case language
        case version
    }

    private let cellReuseID = "SettingCell"

    init() {
        super.init(style: .insetGrouped)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = String(localized: "setting")
        navigationItem.largeTitleDisplayMode = .always
        view.backgroundColor = DesignTokens.Color.surfaceGrouped
        tableView.backgroundColor = DesignTokens.Color.surfaceGrouped
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: cellReuseID)
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        Row.allCases.count
    }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        String(localized: "settings_section_general")
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: cellReuseID, for: indexPath)
        var config = cell.defaultContentConfiguration()
        config.textProperties.font = DesignTokens.Typography.font(for: .body)

        guard let row = Row(rawValue: indexPath.row) else { return cell }
        switch row {
        case .language:
            config.image = UIImage(systemName: "globe")
            config.text = String(localized: "settings_language")
            cell.accessoryType = .disclosureIndicator
            cell.selectionStyle = .default
        case .version:
            config.image = UIImage(systemName: "info.circle")
            config.text = String(localized: "settings_version")
            let short = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
            let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String
            config.secondaryText = build.map { "\(short) (\($0))" } ?? short
            config.secondaryTextProperties.color = .secondaryLabel
            config.secondaryTextProperties.font = DesignTokens.Typography.monospacedDigit(for: .body, weight: .regular)
            cell.accessoryType = .none
            cell.selectionStyle = .none
        }

        cell.contentConfiguration = config
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard Row(rawValue: indexPath.row) == .language,
              let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}
