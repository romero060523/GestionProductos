//
//  FirestoreServiceProtocol.swift
//  GestionProductos
//

import Foundation

protocol FirestoreServiceProtocol {
    func fetchProducts() async throws -> [Product]
    // No es async: el proyecto por defecto aísla todo a @MainActor (SWIFT_DEFAULT_ACTOR_ISOLATION),
    // pero este requisito sincrónico debe poder implementarse fuera de MainActor (ver FirestoreService).
    nonisolated func observeProducts() -> AsyncStream<[Product]>
    func addProduct(_ product: Product) async throws
    func updateProduct(_ product: Product) async throws
    func deleteProduct(id: String) async throws
    func fetchProducts(byCategory categoria: String) async throws -> [Product]
    func fetchProducts(minStock: Int) async throws -> [Product]
}
