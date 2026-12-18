//
//  BusStopsViewModel.swift
//  ByBus
//
//  Created by Elvis Cheng on 7/3/2025.
//

import Foundation
import MapKit

@MainActor
final class BusStopsViewModel {
    var direction: Direction = .outbound
    var route: Route
    var busStops = [BusStop]()
    var coordinates: [CLLocationCoordinate2D] = []
    
    private let apiService: APIServiceProtocol
    private let dbService: DatabaseServiceProtocol
    
    init(apiService: APIServiceProtocol = APIService(), dbService: DatabaseServiceProtocol = DatabaseService.shared, with route: Route) {
        self.apiService = apiService
        self.dbService = dbService
        self.route = route
    }
    
    func switchDirection() {
        route.switchDirection()
        direction = direction.toggle
    }
}


// MARK: - API
extension BusStopsViewModel {
    @discardableResult
    func getBusStops(no: String) async -> Bool {
        busStops = []
        switch await apiService.getRouteStops(no: no, direction: direction.value) {
        case .success(let data):
            guard !Task.isCancelled else { return false }
            let routeStops = data.routeStops ?? []
            let fetchedStops = await getBusStopDetails(with: routeStops, routeNo: no)
            guard !Task.isCancelled else { return false }
            self.busStops = fetchedStops
            self.coordinates = getCoordinates(of: fetchedStops)
            return true
        case .failure(_):
            return false
        }
    }
    
    private func getBusStopDetails(with routeStops: [RouteStop], routeNo: String) async -> [BusStop] {
        return await withTaskGroup(of: (Int, Result<StopResponseDto, Error>).self, returning: [BusStop].self) { taskGroup in
            var fetchedBusStops: [BusStop] = []
            
            for routeStop in routeStops {
                if let id = routeStop.id, let index = routeStop.sequence {
                    taskGroup.addTask {
                        await self.apiService.getStop(id: id, index: index)
                    }
                }
            }
            
            for await result in taskGroup {
                let (index, dto) = result
                switch dto {
                case .success(let data):
                    if let stop = data.stop {
                        let isSaved = await checkSaved(id: stop.id ?? "", routeNo: routeNo, origin: route.origin, destination: route.destination)
                        fetchedBusStops.append(BusStop(index: index, routeNo: routeNo, stop: stop, isSaved: isSaved))
                    }
                case .failure(_):
                    ()
                }
            }
            fetchedBusStops.sort { $0.index < $1.index }
            return fetchedBusStops
        }
    }
    
    private func getCoordinates(of busStops: [BusStop]) -> [CLLocationCoordinate2D] {
        var result = [CLLocationCoordinate2D]()
        for busStop in busStops {
            if let coordinate = busStop.coordinate {
                result.append(coordinate)
            } else  {
                return []
            }
        }
        return result
    }
    
    @discardableResult
    func getEta(index: Int, stopID: String, routeNo: String) async -> Bool {
        guard self.busStops.indices.contains(index) else { return false }
        let result = await apiService.getEta(stopID: stopID, routeNo: routeNo)
        guard self.busStops.indices.contains(index), self.busStops[index].isExpanded else { return false }
        switch result {
        case .success(let data):
            let now = Date()
            let items = (data.etas ?? [])
                .compactMap { $0.time }
                .map { EtaDisplayItem(date: $0, now: now) }
            self.busStops[index].etaState = items.isEmpty ? .empty : .loaded(items)
            return true
        case .failure:
            self.busStops[index].etaState = .empty
            return true
        }
    }
}


// MARK: - Database
extension BusStopsViewModel {
    func checkSaved(id stopID: String, routeNo: String, origin: TcEnSc, destination: TcEnSc) async -> Bool {
        let result = await dbService.checkBusStopBookmark(stopID: stopID, routeNo: routeNo, origin: origin, destination: destination)
        switch result {
        case .success(let bookmark):
            return bookmark != nil
        case .failure(_):
            return false
        }
    }
    
    func saveBookmark(id stopID: String, routeNo: String, name: TcEnSc, origin: TcEnSc, destination: TcEnSc) async {
        let result = await dbService.checkBusStopBookmark(stopID: stopID, routeNo: routeNo, origin: origin, destination: destination)
        switch result {
        case .success(let bookmark):
            if let bookmark {
                self.deleteBookmark(bookmark)
            } else {
                self.dbService.saveBusStopBookmark(BusStopBookmark(stopID: stopID, routeNo: routeNo, origin: origin, destination: destination, name: name))
            }
        case .failure(_):
            ()
        }
    }
    
    func deleteBookmark(_ bookmark: BusStopBookmark) {
        dbService.deleteBusStopBookmark(bookmark)
    }
}
