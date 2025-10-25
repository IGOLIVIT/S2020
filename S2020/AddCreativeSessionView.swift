//
//  AddCreativeSessionView.swift
//  TimeNest
//
//  Created by IGOR on 16/10/2025.
//

import SwiftUI

struct AddCreativeSessionView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var sessionTitle = ""
    @State private var selectedSessionType: SessionType = .creativeFlow
    @State private var selectedProject: CreativeProject?
    @State private var customDuration: TimeInterval = 3600 // 60 minutes
    @State private var useCustomDuration = false
    @State private var startTime = Date()
    @State private var preMood: CreativeMood?
    @State private var energyLevel: EnergyLevel = .medium
    @State private var sessionNotes = ""
    
    private var sessionDuration: TimeInterval {
        useCustomDuration ? customDuration : selectedSessionType.defaultDuration
    }
    
    private var isValidSession: Bool {
        !sessionTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.backgroundYellow.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 8) {
                            Text("Start Creative Session")
                                .font(AppFonts.title2)
                                .fontWeight(.bold)
                                .foregroundColor(Color.textDark)
                            
                            Text("Focus your creative energy")
                                .font(AppFonts.callout)
                                .foregroundColor(Color.textDark.opacity(0.7))
                        }
                        .slideUpAnimation()
                        
                        // Session Title
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Session Title")
                                .font(AppFonts.headline)
                                .foregroundColor(Color.textDark)
                            
                            TextField("What will you work on?", text: $sessionTitle)
                                .font(AppFonts.body)
                                .padding(16)
                                .background(Color.cardWhite)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.accentBlue.opacity(0.3), lineWidth: 1)
                                )
                        }
                        .slideUpAnimation()
                        
                        // Session Type Selection
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Session Type")
                                .font(AppFonts.headline)
                                .foregroundColor(Color.textDark)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 12) {
                                ForEach(SessionType.allCases, id: \.self) { sessionType in
                                    SessionTypeSelectionCard(
                                        sessionType: sessionType,
                                        isSelected: selectedSessionType == sessionType,
                                        onTap: { 
                                            selectedSessionType = sessionType
                                            if !useCustomDuration {
                                                customDuration = sessionType.defaultDuration
                                            }
                                        }
                                    )
                                }
                            }
                        }
                        .slideUpAnimation()
                        
                        // Duration Settings
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Duration")
                                    .font(AppFonts.headline)
                                    .foregroundColor(Color.textDark)
                                
                                Spacer()
                                
                                Text(formatDuration(sessionDuration))
                                    .font(AppFonts.callout)
                                    .foregroundColor(Color.primaryOrange)
                                    .fontWeight(.medium)
                            }
                            
                            Toggle(isOn: $useCustomDuration) {
                                Text("Custom Duration")
                                    .font(AppFonts.callout)
                                    .foregroundColor(Color.textDark)
                            }
                            .toggleStyle(SwitchToggleStyle(tint: Color.primaryOrange))
                            
                            if useCustomDuration {
                                VStack(spacing: 8) {
                                    Slider(
                                        value: $customDuration,
                                        in: 900...7200, // 15 minutes to 2 hours
                                        step: 300 // 5-minute steps
                                    ) {
                                        Text("Duration")
                                    }
                                    .accentColor(Color.primaryOrange)
                                    
                                    HStack {
                                        Text("15m")
                                            .font(AppFonts.caption)
                                            .foregroundColor(Color.textDark.opacity(0.6))
                                        
                                        Spacer()
                                        
                                        Text("2h")
                                            .font(AppFonts.caption)
                                            .foregroundColor(Color.textDark.opacity(0.6))
                                    }
                                }
                            }
                        }
                        .padding(16)
                        .background(Color.cardWhite.opacity(0.8))
                        .cornerRadius(12)
                        .slideUpAnimation()
                        
                        // Project Selection
                        if !dataManager.activeProjects.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Link to Project (Optional)")
                                    .font(AppFonts.headline)
                                    .foregroundColor(Color.textDark)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        // No project option
                                        ProjectSelectionCard(
                                            project: nil,
                                            isSelected: selectedProject == nil,
                                            onTap: { selectedProject = nil }
                                        )
                                        
                                        ForEach(dataManager.activeProjects) { project in
                                            ProjectSelectionCard(
                                                project: project,
                                                isSelected: selectedProject?.id == project.id,
                                                onTap: { selectedProject = project }
                                            )
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                }
                                .padding(.horizontal, -20)
                            }
                            .slideUpAnimation()
                        }
                        
                        // Pre-session Mood & Energy
                        VStack(alignment: .leading, spacing: 16) {
                            Text("How are you feeling?")
                                .font(AppFonts.headline)
                                .foregroundColor(Color.textDark)
                            
                            VStack(spacing: 12) {
                                // Energy Level
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Energy Level")
                                        .font(AppFonts.callout)
                                        .foregroundColor(Color.textDark)
                                    
                                    HStack(spacing: 12) {
                                        ForEach(EnergyLevel.allCases, id: \.self) { energy in
                                            EnergyLevelCard(
                                                energyLevel: energy,
                                                isSelected: energyLevel == energy,
                                                onTap: { energyLevel = energy }
                                            )
                                        }
                                    }
                                }
                                
                                // Mood Selection
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Creative Mood")
                                        .font(AppFonts.callout)
                                        .foregroundColor(Color.textDark)
                                    
                                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 8) {
                                        ForEach(CreativeMood.allCases, id: \.self) { mood in
                                            MoodCard(
                                                mood: mood,
                                                isSelected: preMood == mood,
                                                onTap: { 
                                                    preMood = preMood == mood ? nil : mood
                                                }
                                            )
                                        }
                                    }
                                }
                            }
                        }
                        .padding(16)
                        .background(Color.cardWhite.opacity(0.8))
                        .cornerRadius(12)
                        .slideUpAnimation()
                        
                        // Session Notes
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Session Notes (Optional)")
                                .font(AppFonts.headline)
                                .foregroundColor(Color.textDark)
                            
                            TextField("Any specific goals or thoughts?", text: $sessionNotes)
                                .font(AppFonts.body)
                                .lineLimit(3)
                                .padding(16)
                                .background(Color.cardWhite)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.accentBlue.opacity(0.3), lineWidth: 1)
                                )
                        }
                        .slideUpAnimation()
                        
                        // Start Session Button
                        Button(action: startSession) {
                            HStack {
                                Image(systemName: selectedSessionType.icon)
                                    .font(.title3)
                                Text("Start \(selectedSessionType.rawValue)")
                                    .font(AppFonts.headline)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 25)
                                    .fill(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color(hex: selectedSessionType.color),
                                                Color.primaryOrange
                                            ]),
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                            )
                        }
                        .disabled(!isValidSession)
                        .pulseAnimation()
                        .slideUpAnimation()
                        
                        Spacer(minLength: 50)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
            .navigationBarHidden(true)
            .overlay(
                // Custom navigation bar
                VStack {
                    HStack {
                        Button("Cancel") {
                            dismiss()
                        }
                        .foregroundColor(Color.accentBlue)
                        
                        Spacer()
                        
                        Text("New Session")
                            .font(AppFonts.headline)
                            .foregroundColor(Color.textDark)
                        
                        Spacer()
                        
                        Button("Start") {
                            startSession()
                        }
                        .foregroundColor(isValidSession ? Color.primaryOrange : Color.gray)
                        .disabled(!isValidSession)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(Color.backgroundYellow.opacity(0.95))
                    
                    Spacer()
                }
            )
        }
    }
    
    private func startSession() {
        var session = CreativeSession(
            title: sessionTitle.trimmingCharacters(in: .whitespacesAndNewlines),
            sessionType: selectedSessionType,
            duration: sessionDuration,
            startTime: startTime
        )
        
        session.projectId = selectedProject?.id
        session.preMood = preMood
        session.energyLevel = energyLevel
        session.notes = sessionNotes.trimmingCharacters(in: .whitespacesAndNewlines)
        
        dataManager.addCreativeSession(session)
        dismiss()
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

// MARK: - Session Type Selection Card
struct SessionTypeSelectionCard: View {
    let sessionType: SessionType
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                Image(systemName: sessionType.icon)
                    .font(.title2)
                    .foregroundColor(isSelected ? .white : Color(hex: sessionType.color))
                
                VStack(spacing: 4) {
                    Text(sessionType.rawValue)
                        .font(AppFonts.callout)
                        .fontWeight(.medium)
                        .foregroundColor(isSelected ? .white : Color.textDark)
                    
                    Text(sessionType.description)
                        .font(AppFonts.caption)
                        .foregroundColor(isSelected ? .white.opacity(0.8) : Color.textDark.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .padding(.horizontal, 12)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? Color(hex: sessionType.color) : Color.cardWhite)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color(hex: sessionType.color).opacity(0.3), lineWidth: isSelected ? 0 : 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - Project Selection Card
struct ProjectSelectionCard: View {
    let project: CreativeProject?
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                if let project = project {
                    Image(systemName: project.category.icon)
                        .font(.title3)
                        .foregroundColor(Color(hex: project.color))
                    
                    Text(project.title)
                        .font(AppFonts.caption)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textDark)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                } else {
                    Image(systemName: "minus.circle")
                        .font(.title3)
                        .foregroundColor(Color.textDark.opacity(0.5))
                    
                    Text("No Project")
                        .font(AppFonts.caption)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textDark.opacity(0.7))
                }
            }
            .frame(width: 80, height: 80)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.accentBlue.opacity(0.2) : Color.cardWhite)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? Color.accentBlue : Color.gray.opacity(0.3), lineWidth: isSelected ? 2 : 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Energy Level Card
struct EnergyLevelCard: View {
    let energyLevel: EnergyLevel
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text(energyLevel.emoji)
                    .font(.title2)
                
                Text(energyLevel.rawValue)
                    .font(AppFonts.caption)
                    .fontWeight(.medium)
                    .foregroundColor(isSelected ? Color.primaryOrange : Color.textDark)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isSelected ? Color.primaryOrange.opacity(0.2) : Color.cardWhite)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(isSelected ? Color.primaryOrange : Color.gray.opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Mood Card
struct MoodCard: View {
    let mood: CreativeMood
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text(mood.emoji)
                    .font(.title3)
                
                Text(mood.rawValue)
                    .font(AppFonts.caption)
                    .fontWeight(.medium)
                    .foregroundColor(isSelected ? .white : Color.textDark)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color(hex: mood.color) : Color.cardWhite)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(hex: mood.color).opacity(0.3), lineWidth: isSelected ? 0 : 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

#Preview {
    AddCreativeSessionView()
        .environmentObject(DataManager())
}
