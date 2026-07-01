//
//  GestionProductosApp.swift
//  GestionProductos
//
//  Created by deyby on 1/07/26.
//

import SwiftUI

@main
struct GestionProductosApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            ProductListView()
        }
    }
}
