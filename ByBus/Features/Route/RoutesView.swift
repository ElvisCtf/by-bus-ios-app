//
//  RoutesView.swift
//  ByBus
//
//  Created by Elvis Cheng on 9/12/2024.
//

import UIKit
import SnapKit

final class RoutesView: UIView {
    static let name = "Routes"
    private let viewModel: RoutesViewModel
    private var isLoading = false
    private var hasError = false

    private lazy var refreshControl: UIRefreshControl = {
        let rc = UIRefreshControl()
        rc.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        return rc
    }()

    private lazy var tableView: UITableView = {
        let tv = UITableView.plain(id: "\(Self.name)_table", backgroundColor: DesignTokens.Color.surfaceGrouped)
        tv.delegate = self
        tv.dataSource = self
        tv.register(RouteCellView.self, forCellReuseIdentifier: RouteCellView.reuseID)
        tv.contentInset = UIEdgeInsets(top: 6, left: 0, bottom: 16, right: 0)
        tv.keyboardDismissMode = .onDrag
        tv.refreshControl = refreshControl
        tv.rowHeight = UITableView.automaticDimension
        tv.estimatedRowHeight = 76
        return tv
    }()

    private lazy var searchController: UISearchController = {
        let controller = UISearchController(searchResultsController: nil)
        controller.searchBar.keyboardType = .asciiCapable
        controller.searchResultsUpdater = self
        controller.obscuresBackgroundDuringPresentation = false
        controller.searchBar.placeholder = String(localized: "routes_search_placeholder")
        return controller
    }()

    weak var parentVC: UIViewController?

    init(parentVC: UIViewController, with viewModel: RoutesViewModel) {
        self.parentVC = parentVC
        self.viewModel = viewModel
        super.init(frame: .zero)
        setUI()
        setLayout()
    }

    private func setUI() {
        backgroundColor = DesignTokens.Color.surfaceGrouped
        parentVC?.navigationItem.searchController = searchController
    }

    private func setLayout() {
        addSubview(tableView)
        tableView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
    }

    func loadRoutes() {
        isLoading = true
        hasError = false
        updateEmptyState()

        Task { [weak self] in
            guard let self else { return }
            let success = await self.viewModel.getRoutes()
            self.isLoading = false
            self.hasError = !success && self.viewModel.displayRoutes.isEmpty
            self.refreshControl.endRefreshing()
            self.tableView.reloadData()
            self.updateEmptyState()
        }
    }

    @objc private func handleRefresh() {
        loadRoutes()
    }

    private func updateEmptyState() {
        if isLoading && viewModel.displayRoutes.isEmpty {
            tableView.backgroundView = UIContentUnavailableView(configuration: .loading())
            return
        }

        if hasError {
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
            tableView.backgroundView = UIContentUnavailableView(configuration: config)
            return
        }

        let query = searchController.searchBar.text ?? ""
        if searchController.isActive && !query.isEmpty && viewModel.displayRoutes.isEmpty {
            tableView.backgroundView = UIContentUnavailableView(configuration: .search())
            return
        }

        tableView.backgroundView = nil
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

// MARK: - Table View Delegate
extension RoutesView: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.displayRoutes.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: RouteCellView.reuseID, for: indexPath) as! RouteCellView
        cell.setText(with: viewModel.displayRoutes[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let busStopVC = BusStopsViewController(route: viewModel.displayRoutes[indexPath.row])
        busStopVC.hidesBottomBarWhenPushed = true
        parentVC?.navigationController?.pushViewController(busStopVC, animated: true)
    }
}

// MARK: - UISearchController Delegate
extension RoutesView: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        if let searchingText = searchController.searchBar.text {
            viewModel.filterRoutes(by: searchingText, isSearchBarActive: searchController.isActive)
            tableView.reloadData()
            updateEmptyState()
        }
    }
}
