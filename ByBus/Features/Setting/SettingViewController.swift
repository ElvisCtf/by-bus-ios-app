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
        title = .l10n("setting")
        navigationItem.largeTitleDisplayMode = .always
        view.backgroundColor = DesignTokens.Color.surfaceGrouped
        tableView.backgroundColor = DesignTokens.Color.surfaceGrouped
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: cellReuseID)
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        Row.allCases.count
    }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        .l10n("settings_section_general")
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: cellReuseID, for: indexPath)
        var config = UIListContentConfiguration.valueCell()
        config.textProperties.font = DesignTokens.Typography.font(for: .body)
        config.secondaryTextProperties.color = .secondaryLabel

        guard let row = Row(rawValue: indexPath.row) else { return cell }
        switch row {
        case .language:
            config.image = UIImage(systemName: "globe")
            config.text = .l10n("settings_language")
            config.secondaryText = LanguageManager.shared.current.displayName
            cell.accessoryType = .disclosureIndicator
            cell.selectionStyle = .default
        case .version:
            config.image = UIImage(systemName: "info.circle")
            config.text = .l10n("settings_version")
            let short = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
            let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String
            config.secondaryText = build.map { "\(short) (\($0))" } ?? short
            config.secondaryTextProperties.font = DesignTokens.Typography.monospacedDigit(for: .body, weight: .regular)
            cell.accessoryType = .none
            cell.selectionStyle = .none
        }

        cell.contentConfiguration = config
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard Row(rawValue: indexPath.row) == .language else { return }
        let picker = LanguagePickerViewController()
        navigationController?.pushViewController(picker, animated: true)
    }
}

private final class LanguagePickerViewController: UITableViewController {
    private let cellReuseID = "LanguageCell"
    private let languages = AppLanguage.allCases

    init() {
        super.init(style: .insetGrouped)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = .l10n("settings_language")
        navigationItem.largeTitleDisplayMode = .never
        view.backgroundColor = DesignTokens.Color.surfaceGrouped
        tableView.backgroundColor = DesignTokens.Color.surfaceGrouped
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: cellReuseID)
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        languages.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: cellReuseID, for: indexPath)
        let language = languages[indexPath.row]
        var config = cell.defaultContentConfiguration()
        config.text = language.displayName
        config.textProperties.font = DesignTokens.Typography.font(for: .body)
        cell.contentConfiguration = config
        cell.accessoryType = language == LanguageManager.shared.current ? .checkmark : .none
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let selected = languages[indexPath.row]
        guard selected != LanguageManager.shared.current else { return }

        LanguageManager.shared.setLanguage(selected)
        reloadAppInterface()
    }

    private func reloadAppInterface() {
        guard let window = view.window else { return }
        let tabBar = TabBarController(initialSelectedIndex: 2)
        window.rootViewController = tabBar
        if !UIAccessibility.isReduceMotionEnabled {
            UIView.transition(with: window, duration: 0.22, options: .transitionCrossDissolve, animations: nil)
        }
    }
}
