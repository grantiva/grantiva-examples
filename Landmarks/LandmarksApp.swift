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
        grantiva = Grantiva(teamId: "YOUR_TEAM_ID", apiKey: "grantiva_dev_sk_YOUR_DEV_KEY_HERE")
    }

    var body: some Scene {
        WindowGroup {
            ContentView(grantiva: grantiva)
                .services(services)
        }
    }
}
