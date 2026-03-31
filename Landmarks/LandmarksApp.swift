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
        #if UI_TESTING
        services = .mock
        #else
        #if DEBUG
        let baseURL = URL(string: "https://dev-api.grantiva.io")!
        #else
        let baseURL = URL(string: "https://api.grantiva.io")!
        #endif
        services = .live(baseURL: baseURL)
        #endif

        // Test account: test+automation@dev.grantiva.io
        // Team ID placeholder - API key auth used in simulator
        grantiva = Grantiva(teamId: "TESTTEAMID", apiKey: "gpat_6B4LCex26VyoFP9MQkejCazSlr8YkgXTIHYKS_X243Q")
    }

    var body: some Scene {
        WindowGroup {
            ContentView(grantiva: grantiva)
                .services(services)
        }
    }
}
