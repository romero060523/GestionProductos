//
//  Double+Currency.swift
//  GestionProductos
//

import Foundation

extension Double {
    var formateadoEnSoles: String {
        Self.solesFormatter.string(from: NSNumber(value: self)) ?? "S/ \(self)"
    }

    private static let solesFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "es_PE")
        formatter.currencyCode = "PEN"
        return formatter
    }()
}
