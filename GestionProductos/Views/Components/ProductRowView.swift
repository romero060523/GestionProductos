//
//  ProductRowView.swift
//  GestionProductos
//

import SwiftUI
import UIKit

struct ProductRowView: View {
    let producto: Product

    private var categoria: ProductCategory {
        ProductCategory(rawValue: producto.categoria) ?? .otros
    }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            miniatura

            VStack(alignment: .leading, spacing: 8) {
                Text(producto.nombre)
                    .font(.system(.headline, design: .rounded, weight: .heavy))
                    .foregroundStyle(BrutalTheme.ink)

                Text(categoria.rawValue)
                    .brutalBadge(color: categoria.color)
                    .foregroundStyle(BrutalTheme.ink)

                Spacer(minLength: 0)

                HStack {
                    Text(producto.precio.formateadoEnSoles)
                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                    Spacer()
                    Text("STOCK \(producto.stock)")
                        .font(.system(.caption, design: .rounded, weight: .bold))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(14)
        .brutalCard(accent: categoria.color.opacity(0.18))
        .padding(.vertical, 6)
    }

    @ViewBuilder
    private var miniatura: some View {
        Group {
            if let base64 = producto.imagenBase64,
               let data = Data(base64Encoded: base64),
               let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                placeholderIcono
            }
        }
        .frame(width: 56, height: 56)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(BrutalTheme.ink, lineWidth: 1.5)
        )
    }

    private var placeholderIcono: some View {
        ZStack {
            categoria.color.opacity(0.35)
            Image(systemName: "shippingbox.fill")
                .foregroundStyle(BrutalTheme.ink)
        }
    }
}

#Preview {
    ScrollView {
        ForEach(MockFirestoreService.sampleProducts) { producto in
            ProductRowView(producto: producto)
        }
    }
    .padding()
    .background(BrutalTheme.background)
}
