//
//  CreativeHomeView.swift
//  TimeNest
//
//  Created by IGOR on 16/10/2025.
//

import SwiftUI

struct CreativeHomeView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var showingAddProject = false
    @State private var showingAddSession = false
    @State private var selectedProject: CreativeProject?
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:
            return "Good morning, creator!"
        case 12..<17:
            return "Afternoon inspiration!"
        case 17..<22:
            return "Evening flow!"
        default:
            return "Night owl session!"
        }
    }
    
    private var todaysDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: Date())
    }
    
    var body: some View {
        ZStack {
            // Creative gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.backgroundYellow,
                    Color.backgroundYellow.opacity(0.7),
                    Color(hex: "FFE5B4")
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Creative Header
                    VStack(spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(greeting)
                                    .font(AppFonts.title)
                                    .foregroundColor(Color.textDark)
                                
                                Text(todaysDate)
                                    .font(AppFonts.callout)
                                    .foregroundColor(Color.textDark.opacity(0.7))
                            }
                            
                            Spacer()
                            
                            // Creative energy indicator
                            CreativeEnergyIndicator()
                        }
                        
                        // Quick stats
                        HStack(spacing: 16) {
                            QuickStatCard(
                                title: "Active Projects",
                                value: "\(dataManager.activeProjects.count)",
                                icon: "paintbrush.fill",
                                color: Color(hex: "FF6B6B")
                            )
                            
                            QuickStatCard(
                                title: "Today's Sessions",
                                value: "\(dataManager.todaysCreativeSessions.count)",
                                icon: "brain.head.profile",
                                color: Color(hex: "4ECDC4")
                            )
                            
                            QuickStatCard(
                                title: "Breakthroughs",
                                value: "\(dataManager.creativeProgress.creativeBreakthroughs)",
                                icon: "lightbulb.fill",
                                color: Color(hex: "FFD93D")
                            )
                        }
                    }
                    .slideUpAnimation()
                    
                    // Main Project Focus
                    if let mainProject = dataManager.todaysMainProject {
                        MainProjectCard(
                            project: mainProject,
                            onTap: { selectedProject = mainProject }
                        )
                        .slideUpAnimation()
                    } else if !dataManager.activeProjects.isEmpty {
                        SuggestedProjectCard(
                            project: dataManager.activeProjects.first!,
                            onTap: { selectedProject = dataManager.activeProjects.first! }
                        )
                        .slideUpAnimation()
                    }
                    
                    // Active Projects Grid
                    if !dataManager.activeProjects.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("Your Creative Projects")
                                    .font(AppFonts.headline)
                                    .foregroundColor(Color.textDark)
                                
                                Spacer()
                                
                                Button(action: { showingAddProject = true }) {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title3)
                                        .foregroundColor(Color.primaryOrange)
                                }
                            }
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 16) {
                                ForEach(dataManager.activeProjects.prefix(4)) { project in
                                    ProjectCard(
                                        project: project,
                                        onTap: { selectedProject = project }
                                    )
                                }
                            }
                        }
                        .slideUpAnimation()
                    }
                    
                    // Quick Session Starters
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Start a Creative Session")
                            .font(AppFonts.headline)
                            .foregroundColor(Color.textDark)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            ForEach(SessionType.allCases, id: \.self) { sessionType in
                                SessionTypeCard(
                                    sessionType: sessionType,
                                    onTap: {
                                        // Create and start session
                                        showingAddSession = true
                                    }
                                )
                            }
                        }
                    }
                    .slideUpAnimation()
                    
                    // Empty state for new users
                    if dataManager.activeProjects.isEmpty {
                        EmptyProjectsState(onAddProject: { showingAddProject = true })
                            .slideUpAnimation()
                    }
                    
                    Spacer(minLength: 100)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
        }
        .sheet(isPresented: $showingAddProject) {
            AddProjectView()
                .environmentObject(dataManager)
        }
        .sheet(isPresented: $showingAddSession) {
            AddCreativeSessionView()
                .environmentObject(dataManager)
        }
        .sheet(item: $selectedProject) { project in
            ProjectDetailView(project: project)
                .environmentObject(dataManager)
        }
    }
}

// MARK: - Creative Energy Indicator
struct CreativeEnergyIndicator: View {
    @State private var currentEnergy: EnergyLevel = .medium
    
    var body: some View {
        HStack(spacing: 8) {
            Text(currentEnergy.emoji)
                .font(.title2)
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("Energy")
                    .font(AppFonts.caption)
                    .foregroundColor(Color.textDark.opacity(0.6))
                
                Text(currentEnergy.rawValue)
                    .font(AppFonts.callout)
                    .fontWeight(.medium)
                    .foregroundColor(Color.textDark)
            }
        }
        .padding(12)
        .background(Color.cardWhite.opacity(0.8))
        .cornerRadius(16)
        .onTapGesture {
            withAnimation(.spring()) {
                let allCases = EnergyLevel.allCases
                if let currentIndex = allCases.firstIndex(of: currentEnergy) {
                    let nextIndex = (currentIndex + 1) % allCases.count
                    currentEnergy = allCases[nextIndex]
                }
            }
        }
    }
}

// MARK: - Quick Stat Card
struct QuickStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            Text(value)
                .font(AppFonts.headline)
                .fontWeight(.bold)
                .foregroundColor(Color.textDark)
            
            Text(title)
                .font(AppFonts.caption)
                .foregroundColor(Color.textDark.opacity(0.6))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .padding(.horizontal, 8)
        .background(Color.cardWhite.opacity(0.8))
        .cornerRadius(16)
    }
}

// MARK: - Main Project Card
struct MainProjectCard: View {
    let project: CreativeProject
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Today's Main Project")
                            .font(AppFonts.caption)
                            .foregroundColor(Color.textDark.opacity(0.6))
                        
                        Text(project.title)
                            .font(AppFonts.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color.textDark)
                    }
                    
                    Spacer()
                    
                    Image(systemName: project.category.icon)
                        .font(.title2)
                        .foregroundColor(Color(hex: project.color))
                }
                
                // Current stage
                HStack {
                    Image(systemName: project.currentStage.icon)
                        .font(.callout)
                        .foregroundColor(Color.accentBlue)
                    
                    Text(project.currentStage.rawValue)
                        .font(AppFonts.callout)
                        .foregroundColor(Color.textDark)
                    
                    Spacer()
                    
                    Text("\(Int(project.progress * 100))%")
                        .font(AppFonts.callout)
                        .fontWeight(.medium)
                        .foregroundColor(Color.primaryOrange)
                }
                
                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.accentBlue.opacity(0.2))
                            .frame(height: 8)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(hex: project.color),
                                        Color.primaryOrange
                                    ]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geometry.size.width * project.progress, height: 8)
                            .animation(.easeInOut(duration: 0.5), value: project.progress)
                    }
                }
                .frame(height: 8)
            }
            .padding(20)
            .background(Color.cardWhite)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Suggested Project Card
struct SuggestedProjectCard: View {
    let project: CreativeProject
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("✨ Suggested Project")
                        .font(AppFonts.caption)
                        .foregroundColor(Color.primaryOrange)
                    
                    Spacer()
                }
                
                Text(project.title)
                    .font(AppFonts.headline)
                    .foregroundColor(Color.textDark)
                
                Text("Continue with \(project.currentStage.rawValue.lowercased())")
                    .font(AppFonts.callout)
                    .foregroundColor(Color.textDark.opacity(0.7))
            }
            .padding(16)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.primaryOrange.opacity(0.1),
                        Color.accentBlue.opacity(0.1)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.primaryOrange.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Project Card
struct ProjectCard: View {
    let project: CreativeProject
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: project.category.icon)
                        .font(.title3)
                        .foregroundColor(Color(hex: project.color))
                    
                    Spacer()
                    
                    Circle()
                        .fill(Color(hex: project.color))
                        .frame(width: 8, height: 8)
                }
                
                Text(project.title)
                    .font(AppFonts.callout)
                    .fontWeight(.medium)
                    .foregroundColor(Color.textDark)
                    .lineLimit(2)
                
                Text(project.currentStage.rawValue)
                    .font(AppFonts.caption)
                    .foregroundColor(Color.textDark.opacity(0.6))
                
                // Mini progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 4)
                        
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color(hex: project.color))
                            .frame(width: geometry.size.width * project.progress, height: 4)
                    }
                }
                .frame(height: 4)
            }
            .padding(16)
            .background(Color.cardWhite)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Session Type Card
struct SessionTypeCard: View {
    let sessionType: SessionType
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                Image(systemName: sessionType.icon)
                    .font(.title2)
                    .foregroundColor(Color(hex: sessionType.color))
                
                Text(sessionType.rawValue)
                    .font(AppFonts.caption)
                    .fontWeight(.medium)
                    .foregroundColor(Color.textDark)
                    .multilineTextAlignment(.center)
                
                Text("\(Int(sessionType.defaultDuration / 60))m")
                    .font(AppFonts.caption)
                    .foregroundColor(Color.textDark.opacity(0.6))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.cardWhite.opacity(0.8))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(hex: sessionType.color).opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Empty Projects State
struct EmptyProjectsState: View {
    let onAddProject: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 16) {
                Image(systemName: "paintbrush.pointed.fill")
                    .font(.system(size: 60))
                    .foregroundColor(Color.primaryOrange.opacity(0.6))
                
                VStack(spacing: 8) {
                    Text("Welcome to Your Creative Space")
                        .font(AppFonts.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color.textDark)
                    
                    Text("Start by creating your first project and begin your creative journey")
                        .font(AppFonts.body)
                        .foregroundColor(Color.textDark.opacity(0.7))
                        .multilineTextAlignment(.center)
                }
            }
            
            Button(action: onAddProject) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                    Text("Create Your First Project")
                        .font(AppFonts.headline)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 32)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 25)
                        .fill(Color.primaryOrange)
                )
            }
            .pulseAnimation()
        }
        .padding(40)
        .background(Color.cardWhite.opacity(0.8))
        .cornerRadius(20)
    }
}

#Preview {
    CreativeHomeView()
        .environmentObject(DataManager())
}

