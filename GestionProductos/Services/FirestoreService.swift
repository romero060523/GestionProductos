//
//  FirestoreService.swift
//  GestionProductos
//

import FirebaseFirestore

// nonisolated: es un adaptador de infraestructura que habla con el SDK de Firestore
// (callbacks en colas propias de Firebase); no debe heredar el aislamiento a @MainActor
// que el proyecto aplica por defecto. Solo los ViewModels viven en MainActor.
nonisolated final class FirestoreService: FirestoreServiceProtocol {
    private let collection: CollectionReference

    init(firestore: Firestore = .firestore()) {
        self.collection = firestore.collection(FirestoreCollections.productos)
    }

    func fetchProducts() async throws -> [Product] {
        do {
            let snapshot = try await collection.getDocuments()
            return try Self.decode(snapshot)
        } catch {
            throw Self.mapError(error)
        }
    }

    func observeProducts() -> AsyncStream<[Product]> {
        AsyncStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
            let listener = collection.addSnapshotListener { snapshot, error in
                guard let snapshot else {
                    continuation.yield([])
                    return
                }
                let products = snapshot.documents.compactMap { try? $0.data(as: Product.self) }
                continuation.yield(products)
            }

            continuation.onTermination = { _ in
                listener.remove()
            }
        }
    }

    func addProduct(_ product: Product) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            do {
                _ = try collection.addDocument(from: product) { error in
                    if let error {
                        continuation.resume(throwing: Self.mapError(error))
                    } else {
                        continuation.resume()
                    }
                }
            } catch {
                continuation.resume(throwing: Self.mapError(error))
            }
        }
    }

    func updateProduct(_ product: Product) async throws {
        guard let id = product.id, !id.isEmpty else {
            throw FirestoreServiceError.documentNotFound
        }
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            do {
                try collection.document(id).setData(from: product, merge: true) { error in
                    if let error {
                        continuation.resume(throwing: Self.mapError(error))
                    } else {
                        continuation.resume()
                    }
                }
            } catch {
                continuation.resume(throwing: Self.mapError(error))
            }
        }
    }

    func deleteProduct(id: String) async throws {
        do {
            try await collection.document(id).delete()
        } catch {
            throw Self.mapError(error)
        }
    }

    func fetchProducts(byCategory categoria: String) async throws -> [Product] {
        do {
            let snapshot = try await collection
                .whereField("categoria", isEqualTo: categoria)
                .getDocuments()
            return try Self.decode(snapshot)
        } catch {
            throw Self.mapError(error)
        }
    }

    func fetchProducts(minStock: Int) async throws -> [Product] {
        do {
            let snapshot = try await collection
                .whereField("stock", isGreaterThanOrEqualTo: minStock)
                .getDocuments()
            return try Self.decode(snapshot)
        } catch {
            throw Self.mapError(error)
        }
    }

    private static func decode(_ snapshot: QuerySnapshot) throws -> [Product] {
        do {
            return try snapshot.documents.map { try $0.data(as: Product.self) }
        } catch {
            throw FirestoreServiceError.decodingFailed(error)
        }
    }

    private static func mapError(_ error: Error) -> FirestoreServiceError {
        if let error = error as? FirestoreServiceError {
            return error
        }
        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain {
            return .networkError(error)
        }
        if nsError.domain == FirestoreErrorDomain,
           let code = FirestoreErrorCode.Code(rawValue: nsError.code),
           code == .unavailable || code == .deadlineExceeded {
            return .networkError(error)
        }
        return .unknown(error)
    }
}
