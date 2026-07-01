//
//  ProductListView.swift
//  GestionProductos
//

import SwiftUI

struct ProductListView: View {
    @StateObject private var viewModel: ProductListViewModel
    @State private var productoAEliminar: Product?
    @State private var mostrarConfirmacionEliminar = false

    init(service: FirestoreServiceProtocol = FirestoreService()) {
        _viewModel = StateObject(wrappedValue: ProductListViewModel(service: service))
    }

    var body: some View {
        NavigationStack {
            content
                .background(BrutalTheme.background)
                .scrollContentBackground(.hidden)
                .navigationTitle("Productos")
                .toolbar { toolbarContent }
                .confirmationDialog(
                    "¿Eliminar este producto?",
                    isPresented: $mostrarConfirmacionEliminar,
                    titleVisibility: .visible,
                    presenting: productoAEliminar
                ) { producto in
                    Button("Eliminar", role: .destructive) {
                        if let id = producto.id {
                            Task { await viewModel.eliminarProducto(id: id) }
                        }
                    }
                    Button("Cancelar", role: .cancel) {}
                }
                .alert(
                    "Ocurrió un error",
                    isPresented: Binding(
                        get: { viewModel.errorMessage != nil },
                        set: { isPresented in
                            if !isPresented { viewModel.errorMessage = nil }
                        }
                    ),
                    presenting: viewModel.errorMessage
                ) { _ in
                    Button("OK") { viewModel.errorMessage = nil }
                } message: { mensaje in
                    Text(mensaje)
                }
                .task {
                    viewModel.startObserving()
                }
                .onDisappear {
                    viewModel.stopObserving()
                }
        }
        .tint(BrutalTheme.ink)
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading && viewModel.productos.isEmpty {
            ProgressView("Cargando productos…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if viewModel.productosFiltrados.isEmpty {
            estadoVacio
        } else {
            List {
                ForEach(viewModel.productosFiltrados) { producto in
                    ProductRowView(producto: producto)
                        .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                productoAEliminar = producto
                                mostrarConfirmacionEliminar = true
                            } label: {
                                Label("Eliminar", systemImage: "trash")
                            }

                            NavigationLink {
                                ProductFormView(producto: producto)
                            } label: {
                                Label("Editar", systemImage: "pencil")
                            }
                            .tint(.orange)
                        }
                }
            }
            .listStyle(.plain)
        }
    }

    private var estadoVacio: some View {
        VStack(spacing: 14) {
            Image(systemName: "shippingbox.fill")
                .font(.system(size: 40))
                .foregroundStyle(BrutalTheme.ink)
                .padding(20)
                .brutalCard(cornerRadius: 20, accent: .white)

            Text("No hay productos para mostrar")
                .font(.system(.headline, design: .rounded, weight: .heavy))
                .foregroundStyle(BrutalTheme.ink)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            NavigationLink {
                ProductFormView()
            } label: {
                Image(systemName: "plus")
                    .brutalIcon()
            }
            .accessibilityLabel("Nuevo producto")
        }

        ToolbarItem(placement: .navigationBarTrailing) {
            Menu {
                Button("Todas") { viewModel.categoriaFiltro = nil }
                ForEach(ProductCategory.allCases) { categoria in
                    Button(categoria.rawValue) { viewModel.categoriaFiltro = categoria.rawValue }
                }
            } label: {
                Image(systemName: "line.3.horizontal.decrease.circle")
                    .brutalIcon()
            }
            .accessibilityLabel("Filtrar por categoría")
            .accessibilityValue(viewModel.categoriaFiltro ?? "Todas")
        }

        ToolbarItem(placement: .navigationBarTrailing) {
            Button {
                viewModel.ordenarPorFechaAscendente.toggle()
            } label: {
                Image(systemName: viewModel.ordenarPorFechaAscendente ? "arrow.up" : "arrow.down")
                    .brutalIcon()
            }
            .accessibilityLabel("Ordenar por fecha de registro")
            .accessibilityValue(viewModel.ordenarPorFechaAscendente ? "Ascendente" : "Descendente")
        }
    }
}

private extension Image {
    func brutalIcon() -> some View {
        self
            .font(.system(size: 15, weight: .heavy))
            .foregroundStyle(BrutalTheme.ink)
            .frame(width: 32, height: 32)
            .background(Circle().fill(.white))
            .overlay(Circle().stroke(BrutalTheme.ink, lineWidth: 1.5))
    }
}

#Preview {
    ProductListView(service: MockFirestoreService())
}
