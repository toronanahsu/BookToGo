//
//  BookToGoApp.swift
//  BookToGo
//
//  Created by 04-0214-0337 on 2026/3/20.
//

import SwiftUI

@main
struct BookToGoApp: App {
    @StateObject private var notesStore = NotesStore()
    @StateObject private var booksStore = BooksStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(notesStore)
                .environmentObject(booksStore)
        }
    }
}
