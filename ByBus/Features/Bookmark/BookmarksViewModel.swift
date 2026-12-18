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
            etas = Array(repeating: "", count: bookmarks.count)
            isExpanded = Array(repeating: false, count: bookmarks.count)
        }
    }
    var etas: [String] = []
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
        case .failure(_):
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
        let result = await apiService.getEta(stopID: stopID, routeNo: routeNo)
        switch result {
        case .success(let data):
            guard let etas = data.etas, self.etas.indices.contains(index) else { return false }
            let formattedEtas = etas.map { $0.time?.hhmm() ?? "" }
            self.etas[index] = "\(formattedEtas.joined(separator: "\n\n"))"
            return true
        case .failure(_):
            return false
        }
    }
}
