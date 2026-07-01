//
//  Data+Thumbnail.swift
//  GestionProductos
//

import UIKit

extension Data {
    /// Redimensiona y comprime a JPEG para poder guardarla como Base64 dentro de un documento
    /// de Firestore (límite real de 1MB por documento) sin depender de un servicio de almacenamiento aparte.
    func comoMiniaturaJPEG(ladoMaximo: CGFloat = 200, calidad: CGFloat = 0.6) -> Data? {
        guard let original = UIImage(data: self) else { return nil }

        let escala = Swift.min(ladoMaximo / original.size.width, ladoMaximo / original.size.height, 1)
        let nuevoTamano = CGSize(width: original.size.width * escala, height: original.size.height * escala)

        let renderizador = UIGraphicsImageRenderer(size: nuevoTamano)
        let miniatura = renderizador.image { _ in
            original.draw(in: CGRect(origin: .zero, size: nuevoTamano))
        }

        return miniatura.jpegData(compressionQuality: calidad)
    }
}
