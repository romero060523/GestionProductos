//
//  ProductValidatorTests.swift
//  GestionProductosTests
//

import XCTest
@testable import GestionProductos

final class ProductValidatorTests: XCTestCase {

    func test_datosValidos_retornaExito() {
        let resultado = ProductValidator.validate(nombre: "Laptop", categoria: "Electrónica", precio: 100, stock: 5)
        guard case .success = resultado else {
            return XCTFail("Se esperaba éxito con datos válidos")
        }
    }

    func test_stockCero_esValido() {
        let resultado = ProductValidator.validate(nombre: "Laptop", categoria: "Electrónica", precio: 100, stock: 0)
        guard case .success = resultado else {
            return XCTFail("Stock 0 debería ser válido")
        }
    }

    func test_nombreVacio_fallaConNombreVacio() {
        let resultado = ProductValidator.validate(nombre: "", categoria: "Electrónica", precio: 100, stock: 5)
        assertFailure(resultado, esperado: .nombreVacio)
    }

    func test_nombreSoloEspacios_fallaConNombreVacio() {
        let resultado = ProductValidator.validate(nombre: "   ", categoria: "Electrónica", precio: 100, stock: 5)
        assertFailure(resultado, esperado: .nombreVacio)
    }

    func test_categoriaVacia_fallaConCategoriaVacia() {
        let resultado = ProductValidator.validate(nombre: "Laptop", categoria: "", precio: 100, stock: 5)
        assertFailure(resultado, esperado: .categoriaVacia)
    }

    func test_categoriaSoloEspaciosYSaltosDeLinea_fallaConCategoriaVacia() {
        let resultado = ProductValidator.validate(nombre: "Laptop", categoria: "\n\t ", precio: 100, stock: 5)
        assertFailure(resultado, esperado: .categoriaVacia)
    }

    func test_precioCero_fallaConPrecioInvalido() {
        let resultado = ProductValidator.validate(nombre: "Laptop", categoria: "Electrónica", precio: 0, stock: 5)
        assertFailure(resultado, esperado: .precioInvalido)
    }

    func test_precioNegativo_fallaConPrecioInvalido() {
        let resultado = ProductValidator.validate(nombre: "Laptop", categoria: "Electrónica", precio: -10, stock: 5)
        assertFailure(resultado, esperado: .precioInvalido)
    }

    func test_stockNegativo_fallaConStockInvalido() {
        let resultado = ProductValidator.validate(nombre: "Laptop", categoria: "Electrónica", precio: 100, stock: -1)
        assertFailure(resultado, esperado: .stockInvalido)
    }

    private func assertFailure(
        _ resultado: Result<Void, ValidationError>,
        esperado: ValidationError,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        guard case .failure(let error) = resultado else {
            return XCTFail("Se esperaba un error", file: file, line: line)
        }
        XCTAssertEqual(error, esperado, file: file, line: line)
    }
}
