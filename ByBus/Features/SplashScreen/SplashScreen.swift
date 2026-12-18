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
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUI()
        
        Task {
            guard let routes = await viewModel.getRoutes() else { return }
            splashScreenView.stopSpinner()
            let mainController = TabBarController(routes: routes)
            mainController.modalTransitionStyle = .crossDissolve
            mainController.modalPresentationStyle = .fullScreen
            present(mainController, animated: true)
        }
    }
    
    private func setUI() {
        view = splashScreenView
    }
}
