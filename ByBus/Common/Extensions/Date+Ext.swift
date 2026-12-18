//
//  Date+Ext.swift
//  ByBus
//
//  Created by Elvis Cheng on 10/3/2025.
//

import Foundation

extension Date {
    private static let hhmmFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()

    func hhmm() -> String {
        Self.hhmmFormatter.string(from: self)
    }

    func etaRelativeText(from now: Date = Date()) -> String {
        let minutes = Int(ceil(timeIntervalSince(now) / 60.0))
        if minutes <= 1 {
            return String(localized: "eta_arriving")
        }
        return String(format: String(localized: "eta_min"), minutes)
    }
}
