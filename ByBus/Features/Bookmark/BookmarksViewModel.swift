//
//  BookmarksViewModel.swift
//  ByBus
//
//  Created by Elvis Cheng on 17/3/2025.
//

import Foundation

@MainActor
final class BookmarksViewModel {
    var bookmarks = [BusStopBookmark]() {
        didSet {
            etaStates = Array(repeating: .idle, count: bookmarks.count)
            isExpanded = Array(repeating: false, count: bookmarks.count)
        }
    }
    var etaStates: [EtaLoadState] = []
    var isExpanded: [Bool] = []

    private let apiService: APIServiceProtocol
    private let dbService: DatabaseServiceProtocol

    init(apiServie: APIServiceProtocol = APIService(), dbService: DatabaseServiceProtocol = DatabaseService.shared) {
        self.apiService = apiServie
        self.dbService = dbService
    }

    @discardableResult
    func getBookmarks() async -> Bool {
        let result = await dbService.getBusStopBookmarks()
        switch result {
        case .success(let bookmarks):
            self.bookmarks = bookmarks
            return true
        case .failure:
            return false
        }
    }

    func removeBookmark(at index: Int) {
        guard index >= 0 && index < bookmarks.count else { return }
        let bookmarkToRemove = bookmarks[index]
        dbService.deleteBusStopBookmark(bookmarkToRemove)
        bookmarks.remove(at: index)
    }

    @discardableResult
    func getEta(index: Int, stopID: String, routeNo: String) async -> Bool {
        guard etaStates.indices.contains(index) else { return false }
        let result = await apiService.getEta(stopID: stopID, routeNo: routeNo)
        guard etaStates.indices.contains(index), isExpanded[index] else { return false }
        switch result {
        case .success(let data):
            let now = Date()
            let items = (data.etas ?? [])
                .compactMap { $0.time }
                .map { EtaDisplayItem(date: $0, now: now) }
            etaStates[index] = items.isEmpty ? .empty : .loaded(items)
            return true
        case .failure:
            etaStates[index] = .empty
            return true
        }
    }
}
