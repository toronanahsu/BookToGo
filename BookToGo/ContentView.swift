//
//  ContentView.swift
//  BookToGo
//
//  Created by 04-0214-0337 on 2026/3/20.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            HomeView()
                .toolbar(.hidden, for: .navigationBar)
        }
    }
}

#Preview {
    ContentView()
}
