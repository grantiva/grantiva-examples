//
//  LandmarksApp.swift
//  Landmarks
//

import SwiftUI
import Grantiva

@main
struct LandmarksApp: App {
    let services: Services
    let grantiva: Grantiva

    init() {
        #if DEBUG
        let baseURL = URL(string: "http://localhost:8080")!
        #else
        let baseURL = URL(string: "https://api.yourapp.com")!
        #endif

        services = .live(baseURL: baseURL)
        grantiva = Grantiva(teamId: "ABBM6U9RM5", apiKey: "grantiva_prod_sk_QWmRTPqA5go-S3LGYdhmXAWA3omO_YHpop1mvaYg574")
    }

    var body: some Scene {
        WindowGroup {
            ContentView(grantiva: grantiva)
                .services(services)
        }
    }
}
