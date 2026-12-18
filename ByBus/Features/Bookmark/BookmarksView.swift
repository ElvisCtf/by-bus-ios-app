//
//  BookmarksView.swift
//  ByBus
//
//  Created by Elvis Cheng on 17/3/2025.
//

import UIKit
import SnapKit

final class BookmarksView: UIView {
    static let name = "BookmarkView"
    private let viewModel: BookmarksViewModel
    private weak var viewController: UIViewController?

    private lazy var editBtn = UIBarButtonItem(title: String(localized: "edit"), style: .plain, target: self, action: #selector(editBookmark))

    private lazy var tableView: UITableView = {
        let tv = UITableView.plain(id: "\(Self.name)_table", backgroundColor: DesignTokens.Color.surfaceGrouped)
        tv.delegate = self
        tv.dataSource = self
        tv.register(BookmarkCellView.self, forCellReuseIdentifier: BookmarkCellView.reuseID)
        tv.contentInset = UIEdgeInsets(top: 6, left: 0, bottom: 16, right: 0)
        tv.rowHeight = UITableView.automaticDimension
        tv.estimatedRowHeight = 84
        return tv
    }()

    init(with viewModel: BookmarksViewModel, viewController: UIViewController) {
        self.viewModel = viewModel
        self.viewController = viewController
        super.init(frame: .zero)
        setUI()
        setLayout()
        updateChrome()
    }

    private func setUI() {
        backgroundColor = DesignTokens.Color.surfaceGrouped
    }

    @objc private func editBookmark() {
        setEditing(!tableView.isEditing, animated: true)
    }

    private func setEditing(_ editing: Bool, animated: Bool) {
        tableView.setEditing(editing, animated: animated)
        editBtn.title = editing ? String(localized: "done") : String(localized: "edit")
        if #available(iOS 26.0, *) {
            editBtn.style = editing ? .prominent : .plain
        } else {
            editBtn.style = editing ? .done : .plain
        }
    }

    private func updateChrome() {
        let isEmpty = viewModel.bookmarks.isEmpty
        if isEmpty && tableView.isEditing {
            setEditing(false, animated: true)
        }
        viewController?.navigationItem.rightBarButtonItem = isEmpty ? nil : editBtn

        if isEmpty {
            var config = UIContentUnavailableConfiguration.empty()
            config.image = UIImage(systemName: "bookmark")
            config.text = String(localized: "bookmarks_empty_title")
            config.secondaryText = String(localized: "bookmarks_empty_message")
            tableView.backgroundView = UIContentUnavailableView(configuration: config)
        } else {
            tableView.backgroundView = nil
        }
    }

    private func setLayout() {
        addSubview(tableView)
        tableView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
    }

    func reloadData() {
        tableView.reloadData()
        updateChrome()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

// MARK: - Table View Delegate
extension BookmarksView: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.bookmarks.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let row = indexPath.row
        let bookmark = viewModel.bookmarks[row]
        let etaState = viewModel.etaStates[row]
        let isExpanded = viewModel.isExpanded[row]

        let cell = tableView.dequeueReusableCell(withIdentifier: BookmarkCellView.reuseID, for: indexPath) as! BookmarkCellView
        cell.setText(with: bookmark, etaState: etaState, isExpanded: isExpanded)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let row = indexPath.row
        viewModel.isExpanded[row].toggle()
        let bookmark = viewModel.bookmarks[row]
        if viewModel.isExpanded[row] {
            viewModel.etaStates[row] = .loading
            tableView.reloadRows(at: [indexPath], with: .automatic)
            Task { [weak self] in
                guard let self else { return }
                let updated = await self.viewModel.getEta(index: row, stopID: bookmark.stopID, routeNo: bookmark.routeNo)
                if updated, row < self.viewModel.bookmarks.count {
                    tableView.reloadRows(at: [indexPath], with: .automatic)
                }
            }
        } else {
            viewModel.etaStates[row] = .idle
            tableView.reloadRows(at: [indexPath], with: .automatic)
        }
    }

    func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle {
        .delete
    }

    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            tableView.beginUpdates()
            viewModel.removeBookmark(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .automatic)
            tableView.endUpdates()
            updateChrome()
        }
    }
}
