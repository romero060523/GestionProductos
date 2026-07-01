//
//  ProductValidator.swift
//  GestionProductos
//

import Foundation

enum ValidationError: LocalizedError, Equatable {
    case nombreVacio
    case categoriaVacia
    case precioInvalido
    case stockInvalido

    var errorDescription: String? {
        switch self {
        case .nombreVacio:
            return "El nombre del producto no puede estar vacío."
        case .categoriaVacia:
            return "La categoría no puede estar vacía."
        case .precioInvalido:
            return "El precio debe ser mayor a 0."
        case .stockInvalido:
            return "El stock no puede ser negativo."
        }
    }
}

enum ProductValidator {
    static func validate(
        nombre: String,
        categoria: String,
        precio: Double,
        stock: Int
    ) -> Result<Void, ValidationError> {
        guard !nombre.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return .failure(.nombreVacio)
        }
        guard !categoria.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return .failure(.categoriaVacia)
        }
        guard precio > 0 else {
            return .failure(.precioInvalido)
        }
        guard stock >= 0 else {
            return .failure(.stockInvalido)
        }
        return .success(())
    }
}
