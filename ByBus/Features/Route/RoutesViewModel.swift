//
//  RoutesViewModel.swift
//  ByBus
//
//  Created by Elvis Cheng on 11/2/2025.
//

import Foundation

@MainActor
final class RoutesViewModel {
    private var routes: [Route]
    private let apiService: APIServiceProtocol
    
    var displayRoutes = [Route]()
    
    
    init(routes: [Route], apiServie: APIServiceProtocol = APIService()) {
        self.routes = routes
        self.displayRoutes = routes
        self.apiService = apiServie
    }
    
    func filterRoutes(by searchingText: String, isSearchBarActive: Bool) {
        if searchingText.isEmpty || !isSearchBarActive {
            self.displayRoutes = routes
        } else {
            displayRoutes = routes.filter {
                if let routeNo = $0.routeNo {
                    return routeNo.lowercased().contains(searchingText.lowercased())
                }
                return false
            }
        }
    }
    
    @discardableResult
    func getRoutes() async -> Bool {
        let result = await apiService.getRoutes()
        switch result {
        case .success(let data):
            if let fetchedRoutes = data.routes {
                self.routes = fetchedRoutes
                self.displayRoutes = fetchedRoutes
                return true
            }
            return false
        case .failure(_):
            return false
        }
    }
}
