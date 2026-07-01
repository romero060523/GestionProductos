//
//  ProductFormView.swift
//  GestionProductos
//

import SwiftUI
import PhotosUI
import UIKit

struct ProductFormView: View {
    @StateObject private var viewModel: ProductFormViewModel
    @Environment(\.dismiss) private var dismiss

    init(producto: Product? = nil, service: FirestoreServiceProtocol = FirestoreService()) {
        _viewModel = StateObject(wrappedValue: ProductFormViewModel(producto: producto, service: service))
    }

    var body: some View {
        Form {
            Section {
                PhotosPicker(selection: $viewModel.imagenSeleccionada, matching: .images) {
                    imagenPreview
                }
                .buttonStyle(.plain)
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            } header: {
                encabezado("Imagen")
            }

            Section {
                TextField("Nombre", text: $viewModel.nombre)
                Picker("Categoría", selection: $viewModel.categoria) {
                    ForEach(ProductCategory.allCases) { categoria in
                        Text(categoria.rawValue).tag(categoria)
                    }
                }
            } header: {
                encabezado("Información general")
            }

            Section {
                TextField("Precio", text: $viewModel.precio)
                    .keyboardType(.decimalPad)
                TextField("Stock", text: $viewModel.stock)
                    .keyboardType(.numberPad)
            } header: {
                encabezado("Precio y stock")
            }

            if let validationError = viewModel.validationError {
                Section {
                    Text(validationError)
                        .font(.system(.subheadline, design: .rounded, weight: .bold))
                        .foregroundStyle(.red)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(BrutalTheme.background)
        .navigationTitle(viewModel.esEdicion ? "Editar producto" : "Nuevo producto")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    Task {
                        if await viewModel.guardar() {
                            dismiss()
                        }
                    }
                } label: {
                    if viewModel.isSaving {
                        ProgressView()
                            .accessibilityLabel("Guardando")
                    } else {
                        Text("Guardar")
                    }
                }
                .buttonStyle(BrutalButtonStyle(accent: Color(red: 0.42, green: 0.82, blue: 0.55)))
                .disabled(viewModel.isSaving)
            }
        }
    }

    private func encabezado(_ titulo: String) -> some View {
        Text(titulo)
            .font(.system(.caption, design: .rounded, weight: .black))
            .foregroundStyle(BrutalTheme.ink)
    }

    @ViewBuilder
    private var imagenPreview: some View {
        Group {
            if let data = viewModel.imagenData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else if let base64 = viewModel.imagenBase64Existente,
                      let data = Data(base64Encoded: base64),
                      let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                placeholderImagen
            }
        }
        .frame(height: 160)
        .frame(maxWidth: .infinity)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(BrutalTheme.ink, lineWidth: BrutalTheme.borderWidth)
        )
        .padding(.horizontal, 4)
    }

    private var placeholderImagen: some View {
        ZStack {
            BrutalTheme.background
            VStack(spacing: 6) {
                Image(systemName: "photo.badge.plus")
                    .font(.system(size: 28, weight: .bold))
                Text("Agregar imagen")
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
            }
            .foregroundStyle(BrutalTheme.ink)
        }
    }
}

#Preview("Nuevo producto") {
    NavigationStack {
        ProductFormView(service: MockFirestoreService())
    }
}

#Preview("Editar producto") {
    NavigationStack {
        ProductFormView(producto: MockFirestoreService.sampleProducts[0], service: MockFirestoreService())
    }
}
