//
//  BusStopsView.swift
//  ByBus
//
//  Created by Elvis Cheng on 18/2/2025.
//

import UIKit
import MapKit
import SnapKit

final class BusStopsView: UIView {
    static let name = "BusStopsView"
    private static let markerReuseID = "BusStopMarker"

    private let viewModel: BusStopsViewModel
    private var loadStopsTask: Task<Void, Never>?

    private let originDestinView = SwapperView()

    private let locationManager = CLLocationManager()

    private lazy var mapView: MKMapView = {
        let mapView = MKMapView()
        mapView.preferredConfiguration = MKStandardMapConfiguration(elevationStyle: .flat, emphasisStyle: .muted)
        mapView.showsUserLocation = true
        mapView.showsCompass = true
        mapView.isZoomEnabled = true
        mapView.isRotateEnabled = true
        mapView.delegate = self
        mapView.layer.cornerRadius = DesignTokens.Radius.card
        mapView.clipsToBounds = true
        mapView.register(MKMarkerAnnotationView.self, forAnnotationViewWithReuseIdentifier: Self.markerReuseID)
        return mapView
    }()

    private lazy var tableView: UITableView = {
        let tv = UITableView.plain(id: UI.tableView.id, backgroundColor: DesignTokens.Color.surfaceGrouped)
        tv.delegate = self
        tv.dataSource = self
        tv.register(BusStopCellView.self, forCellReuseIdentifier: BusStopCellView.reuseID)
        tv.contentInset = UIEdgeInsets(top: 6, left: 0, bottom: 20, right: 0)
        tv.rowHeight = UITableView.automaticDimension
        tv.estimatedRowHeight = 56
        return tv
    }()

    init(with viewModel: BusStopsViewModel) {
        self.viewModel = viewModel
        super.init(frame: .zero)
        setUI()
        setLayout()
        setBinding()
        getBusStops()
        showUserCurrentLocation()
    }

    private func setUI() {
        backgroundColor = DesignTokens.Color.surfaceGrouped
        originDestinView.setText(origin: viewModel.route.origin.value, destin: viewModel.route.destination.value)
    }

    private func setLayout() {
        addSubview(originDestinView)
        addSubview(mapView)
        addSubview(tableView)

        originDestinView.snp.makeConstraints {
            $0.top.equalTo(safeAreaLayoutGuide).offset(DesignTokens.Spacing.sm)
            $0.leading.trailing.equalTo(safeAreaLayoutGuide).inset(DesignTokens.Spacing.lg)
        }

        mapView.snp.makeConstraints {
            $0.top.equalTo(originDestinView.snp.bottom).offset(DesignTokens.Spacing.md)
            $0.leading.trailing.equalTo(safeAreaLayoutGuide).inset(DesignTokens.Spacing.lg)
            $0.height.equalTo(safeAreaLayoutGuide).multipliedBy(0.30).priority(750)
            $0.height.greaterThanOrEqualTo(180)
            $0.height.lessThanOrEqualTo(280)
        }

        tableView.snp.makeConstraints {
            $0.top.equalTo(mapView.snp.bottom).offset(DesignTokens.Spacing.xs)
            $0.leading.trailing.bottom.equalToSuperview()
        }
    }

    private func setBinding() {
        originDestinView.swapBtn.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.viewModel.switchDirection()
            self.originDestinView.swap()
            self.getBusStops()
        }, for: .touchUpInside)
    }

    private func getBusStops() {
        loadStopsTask?.cancel()
        tableView.reloadData()
        tableView.backgroundView = UIContentUnavailableView(configuration: .loading())

        loadStopsTask = Task { [weak self] in
            guard let self, let routeNo = self.viewModel.route.routeNo else { return }
            let updated = await self.viewModel.getBusStops(no: routeNo)
            guard !Task.isCancelled else { return }
            self.tableView.backgroundView = nil
            guard updated else { return }
            self.tableView.reloadData()
            self.drawRouteOnMap()
        }
    }

    deinit {
        loadStopsTask?.cancel()
    }

    private func drawRouteOnMap() {
        let existingAnnotations = mapView.annotations.filter { !($0 is MKUserLocation) }
        mapView.removeAnnotations(existingAnnotations)
        mapView.removeOverlays(mapView.overlays)

        let coordinates = viewModel.coordinates
        guard !coordinates.isEmpty else { return }

        if coordinates.count > 1 {
            let polyline = MKPolyline(coordinates: coordinates, count: coordinates.count)
            mapView.addOverlay(polyline, level: .aboveRoads)
        }

        var annotations: [MKPointAnnotation] = []
        for (index, stop) in viewModel.busStops.enumerated() {
            guard let coordinate = stop.coordinate else { continue }
            let annotation = MKPointAnnotation()
            annotation.coordinate = coordinate
            annotation.title = "\(stop.index)"
            annotation.subtitle = stop.name.value
            annotations.append(annotation)
            if index == coordinates.count { break }
        }

        mapView.addAnnotations(annotations)
        mapView.showAnnotations(annotations, animated: !UIAccessibility.isReduceMotionEnabled)
    }

    private func focusMap(on coordinate: CLLocationCoordinate2D?) {
        guard let coordinate else { return }
        let region = MKCoordinateRegion(
            center: coordinate,
            latitudinalMeters: 450,
            longitudinalMeters: 450
        )
        mapView.setRegion(region, animated: !UIAccessibility.isReduceMotionEnabled)
    }

    private func showUserCurrentLocation() {
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

// MARK: - Table View Delegate
extension BusStopsView: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.busStops.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let row = indexPath.row
        let busStop = viewModel.busStops[row]
        let cell = tableView.dequeueReusableCell(withIdentifier: BusStopCellView.reuseID, for: indexPath) as! BusStopCellView
        cell.setText(with: busStop)
        cell.onSelect = { [weak self] busStop in
            guard let self else { return }
            if let currentIndex = self.viewModel.busStops.firstIndex(where: { $0.id == busStop.id && $0.index == busStop.index }) {
                self.viewModel.busStops[currentIndex].isSaved.toggle()
            }
            self.saveBusStop(with: busStop)
        }
        return cell
    }

    private func saveBusStop(with busStop: BusStop) {
        Task { [weak self] in
            guard let self else { return }
            let origin = self.viewModel.route.origin
            let destination = self.viewModel.route.destination
            await self.viewModel.saveBookmark(id: busStop.id, routeNo: busStop.routeNo, name: busStop.name, origin: origin, destination: destination)
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let row = indexPath.row
        viewModel.busStops[row].isExpanded.toggle()
        let busStop = viewModel.busStops[row]
        if busStop.isExpanded {
            viewModel.busStops[row].etaState = .loading
            tableView.reloadRows(at: [indexPath], with: .automatic)
            focusMap(on: busStop.coordinate)
            Task { [weak self] in
                guard let self else { return }
                let updated = await self.viewModel.getEta(index: row, stopID: busStop.id, routeNo: busStop.routeNo)
                if updated, row < self.viewModel.busStops.count {
                    tableView.reloadRows(at: [indexPath], with: .automatic)
                }
            }
        } else {
            viewModel.busStops[row].etaState = .idle
            tableView.reloadRows(at: [indexPath], with: .automatic)
        }
    }
}

// MARK: - MKMapViewDelegate
extension BusStopsView: MKMapViewDelegate {
    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        guard !(annotation is MKUserLocation), let point = annotation as? MKPointAnnotation else {
            return nil
        }
        let view = mapView.dequeueReusableAnnotationView(withIdentifier: Self.markerReuseID, for: annotation) as! MKMarkerAnnotationView
        view.markerTintColor = DesignTokens.Color.accent
        view.glyphText = point.title
        view.clusteringIdentifier = "busStop"
        view.canShowCallout = true
        return view
    }

    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
        if let polyline = overlay as? MKPolyline {
            let renderer = MKPolylineRenderer(polyline: polyline)
            renderer.strokeColor = DesignTokens.Color.accent
            renderer.lineWidth = 4
            renderer.lineCap = .round
            renderer.lineJoin = .round
            return renderer
        }
        return MKOverlayRenderer(overlay: overlay)
    }
}

// MARK: - CLLocationManagerDelegate
extension BusStopsView: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.startUpdatingLocation()
        default:
            break
        }
    }
}

// MARK: - Accessibility Identifier
extension BusStopsView {
    enum UI: String {
        case tableView = "tableView"
        case backBtn   = "backButton"

        var id: String {
            return "\(name)_\(rawValue)"
        }
    }
}
