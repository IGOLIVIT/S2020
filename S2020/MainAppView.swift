//
//  MainAppView.swift
//  TimeNest
//
//  Created by IGOR on 16/10/2025.
//

import SwiftUI

struct MainAppView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            CreativeHomeView()
                .tabItem {
                    Image(systemName: "paintbrush.pointed.fill")
                    Text("Create")
                }
                .tag(0)
            
            TimerView()
                .tabItem {
                    Image(systemName: "brain.head.profile")
                    Text("Focus")
                }
                .tag(1)
            
            StatisticsView()
                .tabItem {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                    Text("Progress")
                }
                .tag(2)
        }
        .accentColor(Color.primaryOrange)
        .environmentObject(dataManager)
    }
}

#Preview {
    MainAppView()
        .environmentObject(DataManager())
}
