//
//  SplashScreenViewModel.swift
//  ByBus
//
//  Created by Elvis Cheng on 10/3/2025.
//

import Foundation

@MainActor
final class SplashScreenViewModel {
    private let apiService: APIServiceProtocol
    
    init(apiServie: APIServiceProtocol = APIService()) {
        self.apiService = apiServie
    }
    
    func getRoutes() async -> [Route]? {
        let result = await apiService.getRoutes()
        switch result {
        case .success(let data):
            return data.routes
        case .failure:
            return nil
        }
    }
}
