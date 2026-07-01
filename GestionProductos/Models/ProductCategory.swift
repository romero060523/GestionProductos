//
//  ProductCategory.swift
//  GestionProductos
//

import Foundation

// nonisolated: modelo de datos puro, usado también desde FirestoreService (que es nonisolated).
nonisolated enum ProductCategory: String, CaseIterable, Identifiable, Codable {
    case electronica = "Electrónica"
    case ropa = "Ropa"
    case alimentos = "Alimentos"
    case hogar = "Hogar"
    case oficina = "Oficina"
    case juguetes = "Juguetes"
    case otros = "Otros"

    var id: String { rawValue }
}
