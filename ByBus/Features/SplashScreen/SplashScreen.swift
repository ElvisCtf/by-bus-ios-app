//
//  SplashScreen.swift
//  ByBus
//
//  Created by Elvis Cheng on 10/3/2025.
//

import UIKit

final class SplashScreen: UIViewController {
    private lazy var splashScreenView = SplashScreenView()
    private let viewModel = SplashScreenViewModel()

    override func loadView() {
        view = splashScreenView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        loadRoutes()
    }

    private func loadRoutes() {
        contentUnavailableConfiguration = nil
        splashScreenView.startSpinner()

        Task {
            guard let routes = await viewModel.getRoutes() else {
                splashScreenView.stopSpinner()
                showErrorState()
                return
            }
            splashScreenView.stopSpinner()
            transitionToMain(with: routes)
        }
    }

    private func showErrorState() {
        var config = UIContentUnavailableConfiguration.empty()
        config.image = UIImage(systemName: "wifi.slash")
        config.text = String(localized: "routes_error_title")
        config.secondaryText = String(localized: "routes_error_message")
        var buttonConfig = UIButton.Configuration.filled()
        buttonConfig.title = String(localized: "retry")
        config.button = buttonConfig
        config.buttonProperties.primaryAction = UIAction { [weak self] _ in
            self?.loadRoutes()
        }
        contentUnavailableConfiguration = config
    }

    private func transitionToMain(with routes: [Route]) {
        let mainController = TabBarController(routes: routes)
        guard let window = view.window else {
            mainController.modalTransitionStyle = .crossDissolve
            mainController.modalPresentationStyle = .fullScreen
            present(mainController, animated: !UIAccessibility.isReduceMotionEnabled)
            return
        }
        window.rootViewController = mainController
        if !UIAccessibility.isReduceMotionEnabled {
            UIView.transition(with: window, duration: 0.25, options: .transitionCrossDissolve, animations: nil)
        }
    }
}
