//
//  AppArchitecture_StevenLeeApp.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 19/07/26.
//

import SwiftUI

@main
struct AppArchitecture_StevenLeeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello, world!")
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
