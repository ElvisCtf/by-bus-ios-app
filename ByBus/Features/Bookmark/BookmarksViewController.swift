//
//  BookmarksViewController.swift
//  ByBus
//
//  Created by Elvis Cheng on 26/11/2024.
//

import UIKit

class BookmarksViewController: UIViewController {
    private let viewModel = BookmarksViewModel()
    private lazy var bookmarkView = BookmarksView(with: viewModel, viewController: self)
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        Task {
            if await viewModel.getBookmarks() {
                bookmarkView.reloadData()
            }
        }
    }
    
    override func loadView() {
        view = bookmarkView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUI()
    }
    
    func setUI() {
        title = String(localized: "bookmark")
        navigationItem.largeTitleDisplayMode = .always
    }
}
