//
//  Product.swift
//  GestionProductos
//

import FirebaseFirestore

// nonisolated: modelo de datos puro, decodificado desde FirestoreService (que es nonisolated).
nonisolated struct Product: Identifiable, Codable {
    // (unsafe) es necesario aquí: el compilador sugiere "nonisolated" a secas, pero eso
    // da error de compilación real sobre esta propiedad con @DocumentID (probado).
    @DocumentID nonisolated(unsafe) var id: String?
    var nombre: String
    var categoria: String
    var precio: Double
    var stock: Int
    var fechaRegistro: Date
    var imagenBase64: String?

    init(
        id: String,
        nombre: String,
        categoria: String,
        precio: Double,
        stock: Int,
        fechaRegistro: Date,
        imagenBase64: String? = nil
    ) {
        self.id = id
        self.nombre = nombre
        self.categoria = categoria
        self.precio = precio
        self.stock = stock
        self.fechaRegistro = fechaRegistro
        self.imagenBase64 = imagenBase64
    }

    /// Producto sin persistir todavía: Firestore ignora `@DocumentID` al codificar,
    /// así que el id nunca llega a escribirse en el documento.
    init(
        nombre: String,
        categoria: String,
        precio: Double,
        stock: Int,
        fechaRegistro: Date = Date(),
        imagenBase64: String? = nil
    ) {
        self.id = nil
        self.nombre = nombre
        self.categoria = categoria
        self.precio = precio
        self.stock = stock
        self.fechaRegistro = fechaRegistro
        self.imagenBase64 = imagenBase64
    }
}
