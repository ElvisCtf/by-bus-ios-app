//
//  LanguageManager.swift
//  ByBus
//

import Foundation

enum AppLanguage: String, CaseIterable {
    case traditionalChinese = "zh-HK"
    case simplifiedChinese = "zh-Hans"
    case english = "en"

    /// Displayed in each language's own script so users can always recognize it.
    var displayName: String {
        switch self {
        case .traditionalChinese: return "繁體中文"
        case .simplifiedChinese: return "简体中文"
        case .english: return "English"
        }
    }
}

final class LanguageManager {
    static let shared = LanguageManager()

    private let storageKey = "app_selected_language"
    private let defaults: UserDefaults

    private(set) var current: AppLanguage
    private(set) var bundle: Bundle

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let initial: AppLanguage
        if let saved = defaults.string(forKey: storageKey), let language = AppLanguage(rawValue: saved) {
            initial = language
        } else {
            initial = Self.resolveInitialDeviceLanguage()
            defaults.set(initial.rawValue, forKey: storageKey)
        }
        self.current = initial
        self.bundle = Self.bundle(for: initial)
    }

    func setLanguage(_ language: AppLanguage) {
        guard language != current else { return }
        current = language
        bundle = Self.bundle(for: language)
        defaults.set(language.rawValue, forKey: storageKey)
        // Keeps system UI strings (e.g. search bar Cancel, Delete) aligned on subsequent launches.
        defaults.set([language.rawValue], forKey: "AppleLanguages")
    }

    func localized(_ key: String) -> String {
        bundle.localizedString(forKey: key, value: nil, table: nil)
    }

    private static func bundle(for language: AppLanguage) -> Bundle {
        guard let path = Bundle.main.path(forResource: language.rawValue, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            return .main
        }
        return bundle
    }

    /// Follows the device's primary language for Traditional Chinese, Simplified Chinese, or English;
    /// defaults to English for all other languages.
    static func resolveInitialDeviceLanguage(preferredLanguages: [String] = Locale.preferredLanguages) -> AppLanguage {
        guard let first = preferredLanguages.first?.lowercased() else {
            return .english
        }
        if first.hasPrefix("zh-hant") || first.hasPrefix("zh-hk") || first.hasPrefix("zh-tw") || first.hasPrefix("zh-mo") {
            return .traditionalChinese
        }
        if first.hasPrefix("zh-hans") || first.hasPrefix("zh-cn") || first.hasPrefix("zh-sg") {
            return .simplifiedChinese
        }
        return .english
    }
}

extension String {
    static func l10n(_ key: String) -> String {
        LanguageManager.shared.localized(key)
    }
}
