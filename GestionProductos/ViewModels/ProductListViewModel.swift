//
//  ProductListViewModel.swift
//  GestionProductos
//

import Foundation
import Combine

@MainActor
final class ProductListViewModel: ObservableObject {
    @Published var productos: [Product] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var categoriaFiltro: String? = nil
    @Published var ordenarPorFechaAscendente: Bool = false

    private let service: FirestoreServiceProtocol
    private var observationTask: Task<Void, Never>?

    init(service: FirestoreServiceProtocol = FirestoreService()) {
        self.service = service
    }

    var productosFiltrados: [Product] {
        let base = categoriaFiltro.map { categoria in
            productos.filter { $0.categoria == categoria }
        } ?? productos

        return base.sorted { lhs, rhs in
            ordenarPorFechaAscendente
                ? lhs.fechaRegistro < rhs.fechaRegistro
                : lhs.fechaRegistro > rhs.fechaRegistro
        }
    }

    func startObserving() {
        isLoading = true
        observationTask?.cancel()
        observationTask = Task { [weak self] in
            guard let self else { return }
            for await productosActualizados in service.observeProducts() {
                self.productos = productosActualizados
                self.isLoading = false
            }
        }
    }

    func stopObserving() {
        observationTask?.cancel()
        observationTask = nil
    }

    func eliminarProducto(id: String) async {
        do {
            try await service.deleteProduct(id: id)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
