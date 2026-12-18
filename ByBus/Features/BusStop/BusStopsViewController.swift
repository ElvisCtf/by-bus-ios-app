//
//  BusStopsViewController.swift
//  ByBus
//
//  Created by Elvis Cheng on 18/2/2025.
//

import UIKit

class BusStopsViewController: UIViewController {
    private lazy var busStopView = BusStopsView(with: viewModel)
    private lazy var viewModel = BusStopsViewModel(with: route)
    private var route: Route
    
    init(route: Route) {
        self.route = route
        super.init(nibName: nil, bundle: nil)
    }
    
    override func loadView() {
        view = busStopView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.largeTitleDisplayMode = .never
        title = [route.company?.name, route.routeNo]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
