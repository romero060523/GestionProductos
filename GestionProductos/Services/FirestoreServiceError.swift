//
//  FirestoreServiceError.swift
//  GestionProductos
//

import Foundation

enum FirestoreServiceError: LocalizedError {
    case decodingFailed(Error)
    case documentNotFound
    case networkError(Error)
    case unknown(Error)

    var errorDescription: String? {
        switch self {
        case .decodingFailed:
            return "No se pudo interpretar el producto recibido desde Firestore."
        case .documentNotFound:
            return "El producto no existe o ya fue eliminado."
        case .networkError:
            return "No hay conexión con el servidor. Intenta nuevamente."
        case .unknown:
            return "Ocurrió un error inesperado."
        }
    }
}
