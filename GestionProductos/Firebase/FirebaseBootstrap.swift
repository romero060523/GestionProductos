//
//  FirebaseBootstrap.swift
//  GestionProductos
//

import FirebaseCore
import FirebaseFirestore

enum FirebaseBootstrap {
    static func configure() {
        // Evita crashear si algo más (previews, tests) ya llamó a configure().
        guard FirebaseApp.app() == nil else { return }

        FirebaseApp.configure()

        let settings = FirestoreSettings()
        settings.cacheSettings = PersistentCacheSettings()
        Firestore.firestore().settings = settings
    }
}
