//
//  MockFirestoreService.swift
//  GestionProductos
//

import Foundation

@MainActor
final class MockFirestoreService: FirestoreServiceProtocol {
    private var products: [Product]
    private var continuations: [AsyncStream<[Product]>.Continuation] = []

    init(products: [Product] = MockFirestoreService.sampleProducts) {
        self.products = products
    }

    func fetchProducts() async throws -> [Product] {
        products
    }

    // nonisolated para calzar con el requisito no-async del protocolo (ver FirestoreServiceProtocol);
    // el salto explícito a MainActor dentro del Task es lo que permite tocar `products` con seguridad.
    nonisolated func observeProducts() -> AsyncStream<[Product]> {
        AsyncStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
            Task { @MainActor in
                continuation.yield(self.products)
                self.continuations.append(continuation)
            }
        }
    }

    func addProduct(_ product: Product) async throws {
        products.append(product)
        notifyObservers()
    }

    func updateProduct(_ product: Product) async throws {
        guard let index = products.firstIndex(where: { $0.id == product.id }) else {
            throw FirestoreServiceError.documentNotFound
        }
        products[index] = product
        notifyObservers()
    }

    func deleteProduct(id: String) async throws {
        products.removeAll { $0.id == id }
        notifyObservers()
    }

    func fetchProducts(byCategory categoria: String) async throws -> [Product] {
        products.filter { $0.categoria == categoria }
    }

    func fetchProducts(minStock: Int) async throws -> [Product] {
        products.filter { $0.stock >= minStock }
    }

    private func notifyObservers() {
        continuations.forEach { $0.yield(products) }
    }
}

extension MockFirestoreService {
    // nonisolated: se usa como valor por defecto de parámetro en el init, y esos se evalúan
    // en un contexto no aislado (ver el mismo caso resuelto antes en ProductListView.init).
    nonisolated static let sampleProducts: [Product] = [
        Product(id: "1", nombre: "Laptop", categoria: "Electrónica", precio: 3500, stock: 12, fechaRegistro: Date()),
        Product(id: "2", nombre: "Mouse inalámbrico", categoria: "Electrónica", precio: 45.9, stock: 80, fechaRegistro: Date()),
        Product(id: "3", nombre: "Escritorio", categoria: "Muebles", precio: 350, stock: 5, fechaRegistro: Date())
    ]
}
