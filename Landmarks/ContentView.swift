//
//  ContentView.swift
//  Landmarks
//

import SwiftUI
import Grantiva
import GrantivaUI

struct ContentView: View {
    let grantiva: Grantiva

    @Environment(\.landmarkService) private var landmarkService
    @State private var navigator = Navigator()
    @State private var feedbackStore = FeedbackStore()

    var body: some View {
        @Bindable var navigator = navigator

        TabView(selection: $navigator.selectedTab) {
            NavigationStack(path: $navigator.landmarksPath) {
                LandmarkListView()
                    .screenDestination(path: $navigator.landmarksPath)
            }
            .tabItem { Label("Landmarks", systemImage: "map") }
            .tag(Navigator.Tab.landmarks)
            .accessibilityIdentifier("content-tab-landmarks")

            NavigationStack(path: $navigator.favoritesPath) {
                FavoritesView()
                    .screenDestination(path: $navigator.favoritesPath)
            }
            .tabItem { Label("Favorites", systemImage: "heart") }
            .tag(Navigator.Tab.favorites)
            .accessibilityIdentifier("content-tab-favorites")

            NavigationStack {
                GrantivaView(grantiva: grantiva)
            }
            .tabItem { Label("Grantiva", systemImage: "shield.checkered") }
            .tag(Navigator.Tab.grantiva)
            .accessibilityIdentifier("content-tab-grantiva")

            FeedbackContainerView(store: feedbackStore)
                .feedbackService(.live(grantiva.feedback, store: feedbackStore))
                .tabItem { Label("Feedback", systemImage: "bubble.left.and.text.bubble.right") }
                .tag(Navigator.Tab.feedback)
                .accessibilityIdentifier("content-tab-feedback")

            NavigationStack(path: $navigator.deepLinksPath) {
                DeepLinksView()
                    .screenDestination(path: $navigator.deepLinksPath)
            }
            .tabItem { Label("Deep Links", systemImage: "link") }
            .tag(Navigator.Tab.deepLinks)
            .accessibilityIdentifier("content-tab-deeplinks")
        }
        .environment(navigator)
        .onOpenURL { url in
            navigator.handleDeepLink(url)
        }
        .onAppear {
            navigator.loadState()
        }
        #if canImport(UIKit)
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            navigator.saveState()
        }
        #endif
    }
}

#Preview {
    ContentView(grantiva: Grantiva(teamId: "ABBM6U9RM5"))
        .services(.preview)
}
