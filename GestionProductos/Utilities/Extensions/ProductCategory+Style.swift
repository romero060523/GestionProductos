//
//  ProductCategory+Style.swift
//  GestionProductos
//

import SwiftUI

extension ProductCategory {
    var color: Color {
        switch self {
        case .electronica: Color(red: 0.36, green: 0.62, blue: 0.98)
        case .ropa: Color(red: 0.98, green: 0.45, blue: 0.62)
        case .alimentos: Color(red: 0.98, green: 0.75, blue: 0.18)
        case .hogar: Color(red: 0.42, green: 0.82, blue: 0.55)
        case .oficina: Color(red: 0.68, green: 0.55, blue: 0.98)
        case .juguetes: Color(red: 0.98, green: 0.55, blue: 0.25)
        case .otros: Color(red: 0.68, green: 0.68, blue: 0.72)
        }
    }
}
