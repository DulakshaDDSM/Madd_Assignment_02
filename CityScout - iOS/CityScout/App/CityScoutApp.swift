//
//  CityScoutApp.swift
//  CityScout
//
//  Created by Yunila Yasanjith on 2025-11-24.
//

import SwiftUI
import CoreData

@main
struct CityScoutApp: App {
    let persistenceController = PersistenceController.shared
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}

struct RootView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var showSplash = true
    
    var body: some View {
        ZStack {
            HomeMapView()
            if showSplash {
                SplashView()
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                withAnimation(.easeOut(duration: 0.35)) {
                    showSplash = false
                }
            }
        }
    }
}
