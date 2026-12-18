//
//  TabBarController.swift
//  ByBus
//
//  Created by Elvis Cheng on 26/11/2024.
//

import UIKit

final class TabBarController: UITabBarController {
    private let routes: [Route]
    private let initialSelectedIndex: Int

    private lazy var routeTab = UINavigationController(
        title: .l10n("route"),
        defaultImage: "bus.fill",
        selectedImage: "bus.fill",
        viewController: RoutesViewController(routes: routes)
    )

    private lazy var bookmarkTab = UINavigationController(
        title: .l10n("bookmark"),
        defaultImage: "bookmark.fill",
        selectedImage: "bookmark.fill",
        viewController: BookmarksViewController()
    )

    private lazy var settingTab = UINavigationController(
        title: .l10n("setting"),
        defaultImage: "gearshape.fill",
        selectedImage: "gearshape.fill",
        viewController: SettingViewController()
    )

    init(routes: [Route] = [], initialSelectedIndex: Int = 0) {
        self.routes = routes
        self.initialSelectedIndex = initialSelectedIndex
        super.init(nibName: nil, bundle: nil)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        viewControllers = [routeTab, bookmarkTab, settingTab]
        if let count = viewControllers?.count, initialSelectedIndex >= 0, initialSelectedIndex < count {
            selectedIndex = initialSelectedIndex
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
