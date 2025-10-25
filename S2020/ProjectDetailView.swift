//
//  ProjectDetailView.swift
//  TimeNest
//
//  Created by IGOR on 16/10/2025.
//

import SwiftUI

struct ProjectDetailView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) private var dismiss
    
    let project: CreativeProject
    @State private var showingAddNote = false
    @State private var newNoteText = ""
    @State private var selectedMood: CreativeMood?
    
    private var projectSessions: [CreativeSession] {
        dataManager.getSessionsForProject(project.id)
    }
    
    private var totalTimeSpent: TimeInterval {
        projectSessions.reduce(0) { total, session in
            total + (session.actualDuration ?? session.plannedDuration)
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.backgroundYellow.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Project Header
                        VStack(spacing: 16) {
                            HStack {
                                Image(systemName: project.category.icon)
                                    .font(.largeTitle)
                                    .foregroundColor(Color(hex: project.color))
                                
                                Spacer()
                                
                                VStack(alignment: .trailing, spacing: 4) {
                                    Text(project.category.rawValue)
                                        .font(AppFonts.caption)
                                        .foregroundColor(Color.textDark.opacity(0.6))
                                    
                                    Circle()
                                        .fill(Color(hex: project.color))
                                        .frame(width: 12, height: 12)
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text(project.title)
                                    .font(AppFonts.largeTitle)
                                    .foregroundColor(Color.textDark)
                                
                                Text(project.description)
                                    .font(AppFonts.body)
                                    .foregroundColor(Color.textDark.opacity(0.7))
                                    .lineLimit(nil)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(20)
                        .background(Color.cardWhite)
                        .cornerRadius(20)
                        .slideUpAnimation()
                        
                        // Progress Overview
                        VStack(spacing: 16) {
                            HStack {
                                Text("Project Progress")
                                    .font(AppFonts.headline)
                                    .foregroundColor(Color.textDark)
                                
                                Spacer()
                                
                    Text("\(Int(project.progress * 100))%")
                        .font(AppFonts.title2)
                        .foregroundColor(Color(hex: project.color))
                            }
                            
                            // Progress Bar
                            GeometryReader { geometry in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color.gray.opacity(0.2))
                                        .frame(height: 16)
                                    
                                    RoundedRectangle(cornerRadius: 8)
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
                                        .frame(width: geometry.size.width * project.progress, height: 16)
                                        .animation(.easeInOut(duration: 0.5), value: project.progress)
                                }
                            }
                            .frame(height: 16)
                            
                            // Stats
                            HStack(spacing: 20) {
                                StatItem(
                                    title: "Time Spent",
                                    value: formatTimeSpent(totalTimeSpent),
                                    icon: "clock.fill"
                                )
                                
                                StatItem(
                                    title: "Sessions",
                                    value: "\(projectSessions.count)",
                                    icon: "brain.head.profile"
                                )
                                
                                StatItem(
                                    title: "Stage",
                                    value: project.currentStage.rawValue,
                                    icon: project.currentStage.icon
                                )
                            }
                        }
                        .padding(20)
                        .background(Color.cardWhite)
                        .cornerRadius(20)
                        .slideUpAnimation()
                        
                        // Project Stages
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Project Stages")
                                .font(AppFonts.headline)
                                .foregroundColor(Color.textDark)
                            
                            VStack(spacing: 12) {
                                ForEach(project.stages) { stageProgress in
                                    ProjectStageRow(
                                        stageProgress: stageProgress,
                                        projectColor: project.color,
                                        isCurrent: stageProgress.stage == project.currentStage,
                                        onAdvance: {
                                            if !stageProgress.isCompleted {
                                                dataManager.advanceProjectStage(project.id, stage: stageProgress.stage)
                                            }
                                        }
                                    )
                                }
                            }
                        }
                        .padding(20)
                        .background(Color.cardWhite)
                        .cornerRadius(20)
                        .slideUpAnimation()
                        
                        // Project Notes
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("Project Notes")
                                    .font(AppFonts.headline)
                                    .foregroundColor(Color.textDark)
                                
                                Spacer()
                                
                                Button(action: { showingAddNote = true }) {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title3)
                                        .foregroundColor(Color.primaryOrange)
                                }
                            }
                            
                            if project.notes.isEmpty {
                                VStack(spacing: 12) {
                                    Image(systemName: "note.text")
                                        .font(.title2)
                                        .foregroundColor(Color.textDark.opacity(0.3))
                                    
                                    Text("No notes yet")
                                        .font(AppFonts.callout)
                                        .foregroundColor(Color.textDark.opacity(0.6))
                                    
                                    Button("Add First Note") {
                                        showingAddNote = true
                                    }
                                    .font(AppFonts.callout)
                                    .foregroundColor(Color.accentBlue)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 20)
                            } else {
                                VStack(spacing: 12) {
                                    ForEach(project.notes.sorted { $0.createdDate > $1.createdDate }) { note in
                                        ProjectNoteCard(note: note)
                                    }
                                }
                            }
                        }
                        .padding(20)
                        .background(Color.cardWhite)
                        .cornerRadius(20)
                        .slideUpAnimation()
                        
                        // Recent Sessions
                        if !projectSessions.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Recent Sessions")
                                    .font(AppFonts.headline)
                                    .foregroundColor(Color.textDark)
                                
                                VStack(spacing: 8) {
                                    ForEach(projectSessions.suffix(3).reversed(), id: \.id) { session in
                                        SessionSummaryCard(session: session)
                                    }
                                }
                            }
                            .padding(20)
                            .background(Color.cardWhite)
                            .cornerRadius(20)
                            .slideUpAnimation()
                        }
                        
                        Spacer(minLength: 100)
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
                        Button(action: { dismiss() }) {
                            Image(systemName: "chevron.left")
                                .font(.title3)
                                .foregroundColor(Color.accentBlue)
                        }
                        
                        Spacer()
                        
                        Text("Project Details")
                            .font(AppFonts.headline)
                            .foregroundColor(Color.textDark)
                        
                        Spacer()
                        
                        Button(action: {}) {
                            Image(systemName: "ellipsis")
                                .font(.title3)
                                .foregroundColor(Color.textDark.opacity(0.6))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(Color.backgroundYellow.opacity(0.95))
                    
                    Spacer()
                }
            )
        }
        .sheet(isPresented: $showingAddNote) {
            AddNoteSheet(
                noteText: $newNoteText,
                selectedMood: $selectedMood,
                onSave: {
                    let note = ProjectNote(content: newNoteText, mood: selectedMood)
                    dataManager.addNoteToProject(project.id, note: note)
                    newNoteText = ""
                    selectedMood = nil
                    showingAddNote = false
                }
            )
        }
    }
    
    private func formatTimeSpent(_ timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

// MARK: - Stat Item
struct StatItem: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(Color.accentBlue)
            
            Text(value)
                .font(AppFonts.callout)
                .foregroundColor(Color.textDark)
            
            Text(title)
                .font(AppFonts.caption)
                .foregroundColor(Color.textDark.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Project Stage Row
struct ProjectStageRow: View {
    let stageProgress: ProjectStageProgress
    let projectColor: String
    let isCurrent: Bool
    let onAdvance: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            // Stage Icon
            ZStack {
                Circle()
                    .fill(stageProgress.isCompleted ? Color(hex: projectColor) : 
                          isCurrent ? Color.accentBlue.opacity(0.2) : Color.gray.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                if stageProgress.isCompleted {
                    Image(systemName: "checkmark")
                        .font(.callout)
                        .foregroundColor(.white)
                } else {
                    Image(systemName: stageProgress.stage.icon)
                        .font(.callout)
                        .foregroundColor(isCurrent ? Color.accentBlue : Color.gray)
                }
            }
            
            // Stage Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(stageProgress.stage.rawValue)
                        .font(AppFonts.callout)
                        .foregroundColor(Color.textDark)
                    
                    if isCurrent {
                        Text("Current")
                            .font(AppFonts.caption)
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.accentBlue)
                            .cornerRadius(8)
                    }
                    
                    Spacer()
                    
                    if stageProgress.timeSpent > 0 {
                        Text(formatStageTime(stageProgress.timeSpent))
                            .font(AppFonts.caption)
                            .foregroundColor(Color.textDark.opacity(0.6))
                    }
                }
                
                Text(stageProgress.stage.description)
                    .font(AppFonts.caption)
                    .foregroundColor(Color.textDark.opacity(0.7))
                    .lineLimit(2)
            }
            
            // Action Button
            if isCurrent && !stageProgress.isCompleted {
                Button(action: onAdvance) {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.title3)
                        .foregroundColor(Color(hex: projectColor))
                }
            }
        }
        .padding(.vertical, 8)
        .opacity(stageProgress.isCompleted ? 1.0 : isCurrent ? 1.0 : 0.6)
    }
    
    private func formatStageTime(_ timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

// MARK: - Project Note Card
struct ProjectNoteCard: View {
    let note: ProjectNote
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                if let mood = note.mood {
                    Text(mood.emoji)
                        .font(.callout)
                }
                
                Text(formatNoteDate(note.createdDate))
                    .font(AppFonts.caption)
                    .foregroundColor(Color.textDark.opacity(0.6))
                
                Spacer()
            }
            
            Text(note.content)
                .font(AppFonts.callout)
                .foregroundColor(Color.textDark)
                .lineLimit(nil)
        }
        .padding(12)
        .background(Color.backgroundYellow.opacity(0.3))
        .cornerRadius(12)
    }
    
    private func formatNoteDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Session Summary Card
struct SessionSummaryCard: View {
    let session: CreativeSession
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: session.sessionType.icon)
                .font(.callout)
                .foregroundColor(Color(hex: session.sessionType.color))
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(session.title)
                    .font(AppFonts.callout)
                    .foregroundColor(Color.textDark)
                    .lineLimit(1)
                
                Text(session.sessionType.rawValue)
                    .font(AppFonts.caption)
                    .foregroundColor(Color.textDark.opacity(0.6))
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                if let duration = session.actualDuration {
                    Text(formatSessionDuration(duration))
                        .font(AppFonts.caption)
                        .foregroundColor(Color.textDark)
                } else {
                    Text(formatSessionDuration(session.plannedDuration))
                        .font(AppFonts.caption)
                        .foregroundColor(Color.textDark.opacity(0.6))
                }
                
                if let rating = session.qualityRating {
                    HStack(spacing: 2) {
                        ForEach(1...5, id: \.self) { star in
                            Image(systemName: star <= rating ? "star.fill" : "star")
                                .font(.caption2)
                                .foregroundColor(Color.primaryOrange)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }
    
    private func formatSessionDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

// MARK: - Add Note Sheet
struct AddNoteSheet: View {
    @Binding var noteText: String
    @Binding var selectedMood: CreativeMood?
    let onSave: () -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                TextField("Write your thoughts...", text: $noteText)
                    .font(AppFonts.body)
                    .lineLimit(5)
                    .padding(16)
                    .background(Color.cardWhite)
                    .cornerRadius(12)
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("How are you feeling about this?")
                        .font(AppFonts.callout)
                        .foregroundColor(Color.textDark)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 8) {
                        ForEach(CreativeMood.allCases, id: \.self) { mood in
                            MoodCard(
                                mood: mood,
                                isSelected: selectedMood == mood,
                                onTap: { 
                                    selectedMood = selectedMood == mood ? nil : mood
                                }
                            )
                        }
                    }
                }
                
                Spacer()
            }
            .padding(20)
            .background(Color.backgroundYellow)
            .navigationTitle("Add Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        onSave()
                    }
                    .disabled(noteText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

#Preview {
    let sampleProject = CreativeProject(
        title: "Mobile App Design",
        description: "Creating a beautiful and intuitive mobile app interface for creative professionals",
        category: .design
    )
    
    return ProjectDetailView(project: sampleProject)
        .environmentObject(DataManager())
}
