import MapKit
import SwiftUI

struct LocationSearchResult: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let completion: MKLocalSearchCompletion
}

@MainActor
final class LocationSearchModel: NSObject, ObservableObject {
    @Published var query = ""
    @Published private(set) var results: [LocationSearchResult] = []
    @Published private(set) var isSearching = false

    private let completer = MKLocalSearchCompleter()

    override init() {
        super.init()
        completer.delegate = self
        completer.resultTypes = [.address, .pointOfInterest]
    }

    func updateQuery(_ text: String) {
        query = text
        completer.queryFragment = text
        if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            results = []
        }
    }

    func resolve(_ result: LocationSearchResult, radius: Double, completion: @escaping (TaskPlace?) -> Void) {
        isSearching = true
        let request = MKLocalSearch.Request(completion: result.completion)
        let search = MKLocalSearch(request: request)

        search.start { [weak self] response, _ in
            Task { @MainActor in
                self?.isSearching = false

                guard let item = response?.mapItems.first else {
                    completion(nil)
                    return
                }

                let coordinate = item.placemark.coordinate
                let name = item.name ?? result.title
                completion(
                    TaskPlace(
                        name: name,
                        latitude: coordinate.latitude,
                        longitude: coordinate.longitude,
                        radius: radius
                    )
                )
            }
        }
    }
}

extension LocationSearchModel: MKLocalSearchCompleterDelegate {
    nonisolated func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        let completions = completer.results
        Task { @MainActor in
            self.results = completions.map {
                LocationSearchResult(title: $0.title, subtitle: $0.subtitle, completion: $0)
            }
        }
    }

    nonisolated func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        Task { @MainActor in
            self.results = []
        }
    }
}

struct MapPlacePicker: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var searchModel = LocationSearchModel()
    @Binding var selectedPlace: TaskPlace?
    var radius: Double

    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 28.6139, longitude: 77.2090),
            span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)
        )
    )

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Map(position: $cameraPosition) {
                    if let selectedPlace {
                        Marker(selectedPlace.name, coordinate: selectedPlace.coordinate)
                    }
                }
                .frame(height: 260)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .padding([.horizontal, .top], 16)

                VStack(alignment: .leading, spacing: 10) {
                    TextField("Search places, cafes, offices, libraries...", text: Binding(
                        get: { searchModel.query },
                        set: { searchModel.updateQuery($0) }
                    ))
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .padding(12)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                    if let selectedPlace {
                        Label("Selected: \(selectedPlace.name)", systemImage: "checkmark.circle.fill")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.teal)
                    }
                }
                .padding(16)

                List(searchModel.results) { result in
                    Button {
                        searchModel.resolve(result, radius: radius) { place in
                            guard let place else { return }
                            selectedPlace = place
                            cameraPosition = .region(
                                MKCoordinateRegion(
                                    center: place.coordinate,
                                    span: MKCoordinateSpan(latitudeDelta: 0.015, longitudeDelta: 0.015)
                                )
                            )
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(result.title)
                                .font(.subheadline.weight(.semibold))
                            if !result.subtitle.isEmpty {
                                Text(result.subtitle)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Choose place")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .disabled(selectedPlace == nil)
                }
            }
        }
    }
}

#Preview {
    MapPlacePicker(
        selectedPlace: .constant(TaskPlace(name: "Connaught Place", latitude: 28.6315, longitude: 77.2167, radius: 250)),
        radius: 250
    )
}
