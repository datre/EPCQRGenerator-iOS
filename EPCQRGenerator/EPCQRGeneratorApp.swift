//
//  EPCQRGeneratorApp.swift
//  EPCQRGenerator
//
//  Created by Claude
//

import SwiftUI

@main
struct EPCQRGeneratorApp: App {
    @StateObject private var draftManager = DraftManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(draftManager)
        }
    }
}
