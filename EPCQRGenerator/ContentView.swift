//
//  ContentView.swift
//  EPCQRGenerator
//
//  Created by Claude
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationView {
                SimplePaymentView()
            }
            .tabItem {
                Label(NSLocalizedString("tab.create", comment: ""), systemImage: "qrcode")
            }
            .tag(0)
            
            NavigationView {
                DraftsListView()
            }
            .tabItem {
                Label(NSLocalizedString("tab.drafts", comment: ""), systemImage: "folder")
            }
            .tag(1)
        }
        .accentColor(Color(red: 0/255, green: 102/255, blue: 204/255))
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(DraftManager())
    }
}
