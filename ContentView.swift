//
//  ContentView.swift
//  NeonSlide
//
//  Created by Yunila Yasanjith on 2025-11-25.
//

// Legacy view not used anymore
#if false
import SwiftUI

struct ContentView: View {
    @StateObject private var logic = GameLogic()
    var body: some View {
        NavigationStack {
            WelcomeView(logic: logic)
        }
    }
}

#Preview {
    ContentView()
}

#endif
