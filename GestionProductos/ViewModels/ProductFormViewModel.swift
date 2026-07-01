//
//  ProductFormViewModel.swift
//  GestionProductos
//

import Foundation
import Combine
import SwiftUI
import PhotosUI

@MainActor
final class ProductFormViewModel: ObservableObject {
    @Published var nombre: String
    @Published var categoria: ProductCategory
    @Published var precio: String
    @Published var stock: String
    @Published var imagenBase64Existente: String?
    @Published var imagenData: Data?
    @Published var imagenSeleccionada: PhotosPickerItem? {
        didSet { cargarImagenSeleccionada() }
    }
    @Published var validationError: String? = nil
    @Published var isSaving: Bool = false

    private let service: FirestoreServiceProtocol
    private let productoExistente: Product?

    var esEdicion: Bool { productoExistente != nil }

    init(producto: Product? = nil, service: FirestoreServiceProtocol = FirestoreService()) {
        self.productoExistente = producto
        self.service = service
        self.nombre = producto?.nombre ?? ""
        self.categoria = producto.flatMap { ProductCategory(rawValue: $0.categoria) } ?? .electronica
        self.precio = producto.map { String($0.precio) } ?? ""
        self.stock = producto.map { String($0.stock) } ?? ""
        self.imagenBase64Existente = producto?.imagenBase64
        self.imagenSeleccionada = nil
    }

    private func cargarImagenSeleccionada() {
        guard let imagenSeleccionada else { return }
        Task {
            guard let datosOriginales = try? await imagenSeleccionada.loadTransferable(type: Data.self) else { return }
            imagenData = datosOriginales.comoMiniaturaJPEG()
        }
    }

    func guardar() async -> Bool {
        validationError = nil

        guard let precioValor = Double(precio.trimmingCharacters(in: .whitespaces)) else {
            validationError = "El precio debe ser un número válido."
            return false
        }
        guard let stockValor = Int(stock.trimmingCharacters(in: .whitespaces)) else {
            validationError = "El stock debe ser un número entero válido."
            return false
        }

        let validacion = ProductValidator.validate(
            nombre: nombre,
            categoria: categoria.rawValue,
            precio: precioValor,
            stock: stockValor
        )
        if case .failure(let error) = validacion {
            validationError = error.errorDescription
            return false
        }

        isSaving = true
        defer { isSaving = false }

        let imagenBase64 = imagenData?.base64EncodedString() ?? imagenBase64Existente

        do {
            if let productoExistente {
                guard let id = productoExistente.id else {
                    validationError = FirestoreServiceError.documentNotFound.errorDescription
                    return false
                }
                let actualizado = Product(
                    id: id,
                    nombre: nombre,
                    categoria: categoria.rawValue,
                    precio: precioValor,
                    stock: stockValor,
                    fechaRegistro: productoExistente.fechaRegistro,
                    imagenBase64: imagenBase64
                )
                try await service.updateProduct(actualizado)
            } else {
                let nuevo = Product(
                    nombre: nombre,
                    categoria: categoria.rawValue,
                    precio: precioValor,
                    stock: stockValor,
                    imagenBase64: imagenBase64
                )
                try await service.addProduct(nuevo)
            }
            return true
        } catch {
            validationError = error.localizedDescription
            return false
        }
    }
}
