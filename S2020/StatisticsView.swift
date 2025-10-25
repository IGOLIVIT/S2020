//
//  StatisticsView.swift
//  TimeNest
//
//  Created by IGOR on 16/10/2025.
//

import SwiftUI

struct StatisticsView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var showingResetAlert = false
    
    var body: some View {
        ZStack {
            AnimatedBackground()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Creative Progress")
                            .font(AppFonts.title)
                            .foregroundColor(Color.textDark)
                        
                        Text("Track your creative journey")
                            .font(AppFonts.callout)
                            .foregroundColor(Color.textDark.opacity(0.7))
                    }
                    .slideUpAnimation()
                    
                    // Main Stats Cards
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        CreativeStatCard(
                            title: "Creative Sessions",
                            value: "\(dataManager.creativeProgress.totalCreativeSessions)",
                            icon: "brain.head.profile",
                            color: Color(hex: "6C5CE7")
                        )
                        
                        CreativeStatCard(
                            title: "Total Creative Time",
                            value: dataManager.creativeProgress.totalCreativeTimeFormatted,
                            icon: "clock.fill",
                            color: Color(hex: "A29BFE")
                        )
                        
                        CreativeStatCard(
                            title: "Projects Completed",
                            value: "\(dataManager.creativeProgress.completedProjects)",
                            icon: "checkmark.seal.fill",
                            color: Color(hex: "00B894")
                        )
                        
                        CreativeStatCard(
                            title: "Creative Streak",
                            value: "\(dataManager.creativeProgress.currentStreak) days",
                            icon: "flame.fill",
                            color: Color.primaryOrange
                        )
                    }
                    .slideUpAnimation()
                    
                    // Breakthroughs & Inspiration
                    HStack(spacing: 16) {
                        CreativeStatCard(
                            title: "Breakthroughs",
                            value: "\(dataManager.creativeProgress.creativeBreakthroughs)",
                            icon: "lightbulb.fill",
                            color: Color(hex: "FFD93D")
                        )
                        
                        CreativeStatCard(
                            title: "Inspiration Days",
                            value: "\(dataManager.creativeProgress.inspirationDays)",
                            icon: "sparkles",
                            color: Color(hex: "FF6B6B")
                        )
                    }
                    .slideUpAnimation()
                    
                    // Session Types Breakdown
                    SessionTypesBreakdown(progress: dataManager.creativeProgress)
                        .slideUpAnimation()
                    
                    // Mood Trend Chart
                    if !dataManager.creativeProgress.moodHistory.isEmpty {
                        MoodTrendChart(moodHistory: dataManager.getMoodTrend())
                            .slideUpAnimation()
                    }
                    
                    // Projects Overview
                    if !dataManager.projects.isEmpty {
                        ProjectsOverview(
                            activeProjects: dataManager.activeProjects,
                            completedProjects: dataManager.completedProjects
                        )
                        .slideUpAnimation()
                    }
                    
                    // Creative Quality Score
                    if dataManager.creativeProgress.averageSessionQuality > 0 {
                        CreativeQualityCard(
                            averageQuality: dataManager.creativeProgress.averageSessionQuality
                        )
                        .slideUpAnimation()
                    }
                    
                    // Settings
                    VStack(spacing: 16) {
                        Text("Settings")
                            .font(AppFonts.headline)
                            .foregroundColor(Color.textDark)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Button(action: {
                            showingResetAlert = true
                        }) {
                            HStack {
                                Image(systemName: "arrow.clockwise")
                                    .font(.title3)
                                Text("Reset All Progress")
                                    .font(AppFonts.callout)
                            }
                            .foregroundColor(Color.red)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.red.opacity(0.3), lineWidth: 1)
                                    .background(Color.cardWhite)
                            )
                        }
                    }
                    .slideUpAnimation()
                    
                    Spacer(minLength: 100)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
        }
        .alert("Reset All Progress", isPresented: $showingResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                dataManager.resetProgress()
            }
        } message: {
            Text("This will permanently delete all your creative progress, projects, and sessions. This action cannot be undone.")
        }
    }
}

// MARK: - Creative Stat Card
struct CreativeStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            VStack(spacing: 4) {
                Text(value)
                    .font(AppFonts.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color.textDark)
                
                Text(title)
                    .font(AppFonts.caption)
                    .foregroundColor(Color.textDark.opacity(0.6))
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .cardStyle()
    }
}

// MARK: - Session Types Breakdown
struct SessionTypesBreakdown: View {
    let progress: CreativeProgress
    
    private var sessionData: [(SessionType, Int)] {
        [
            (.deepFocus, progress.deepFocusSessions),
            (.creativeFlow, progress.creativeFlowSessions),
            (.inspirationBreak, progress.inspirationBreakSessions),
            (.quickTasks, progress.quickTaskSessions)
        ]
    }
    
    private var maxSessions: Int {
        sessionData.map { $0.1 }.max() ?? 1
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Session Types")
                .font(AppFonts.headline)
                .foregroundColor(Color.textDark)
            
            VStack(spacing: 12) {
                ForEach(sessionData, id: \.0) { sessionType, count in
                    HStack(spacing: 12) {
                        Image(systemName: sessionType.icon)
                            .font(.callout)
                            .foregroundColor(Color(hex: sessionType.color))
                            .frame(width: 24)
                        
                        Text(sessionType.rawValue)
                            .font(AppFonts.callout)
                            .foregroundColor(Color.textDark)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Text("\(count)")
                            .font(AppFonts.callout)
                            .fontWeight(.medium)
                            .foregroundColor(Color.textDark)
                            .frame(width: 30, alignment: .trailing)
                        
                        // Mini bar chart
                        GeometryReader { geometry in
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color(hex: sessionType.color))
                                .frame(width: geometry.size.width * (Double(count) / Double(maxSessions)), height: 4)
                        }
                        .frame(width: 40, height: 4)
                    }
                }
            }
            
            if progress.totalCreativeSessions == 0 {
                Text("Complete creative sessions to see your breakdown")
                    .font(AppFonts.caption)
                    .foregroundColor(Color.textDark.opacity(0.6))
            }
        }
        .padding(20)
        .cardStyle()
    }
}

// MARK: - Mood Trend Chart
struct MoodTrendChart: View {
    let moodHistory: [MoodEntry]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Mood Trend (Last 7 Days)")
                .font(AppFonts.headline)
                .foregroundColor(Color.textDark)
            
            if moodHistory.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.title2)
                        .foregroundColor(Color.textDark.opacity(0.3))
                    
                    Text("Complete sessions with mood tracking to see trends")
                        .font(AppFonts.callout)
                        .foregroundColor(Color.textDark.opacity(0.6))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(moodHistory.suffix(10), id: \.date) { entry in
                            VStack(spacing: 4) {
                                Text(entry.postMood.emoji)
                                    .font(.title3)
                                
                                Text(formatMoodDate(entry.date))
                                    .font(.caption2)
                                    .foregroundColor(Color.textDark.opacity(0.6))
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 4)
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.horizontal, -20)
            }
        }
        .padding(20)
        .cardStyle()
    }
    
    private func formatMoodDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
    }
}

// MARK: - Projects Overview
struct ProjectsOverview: View {
    let activeProjects: [CreativeProject]
    let completedProjects: [CreativeProject]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Projects Overview")
                .font(AppFonts.headline)
                .foregroundColor(Color.textDark)
            
            HStack(spacing: 16) {
                VStack(spacing: 8) {
                    Text("\(activeProjects.count)")
                        .font(AppFonts.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color.accentBlue)
                    
                    Text("Active")
                        .font(AppFonts.caption)
                        .foregroundColor(Color.textDark.opacity(0.6))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.accentBlue.opacity(0.1))
                .cornerRadius(12)
                
                VStack(spacing: 8) {
                    Text("\(completedProjects.count)")
                        .font(AppFonts.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color.primaryOrange)
                    
                    Text("Completed")
                        .font(AppFonts.caption)
                        .foregroundColor(Color.textDark.opacity(0.6))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.primaryOrange.opacity(0.1))
                .cornerRadius(12)
            }
            
            // Recent completed projects
            if !completedProjects.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Recently Completed")
                        .font(AppFonts.callout)
                        .foregroundColor(Color.textDark)
                    
                    ForEach(completedProjects.suffix(3).reversed(), id: \.id) { project in
                        HStack {
                            Image(systemName: project.category.icon)
                                .font(.callout)
                                .foregroundColor(Color(hex: project.color))
                            
                            Text(project.title)
                                .font(AppFonts.callout)
                                .foregroundColor(Color.textDark)
                            
                            Spacer()
                            
                            Image(systemName: "checkmark.circle.fill")
                                .font(.callout)
                                .foregroundColor(Color.primaryOrange)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .padding(20)
        .cardStyle()
    }
}

// MARK: - Creative Quality Card
struct CreativeQualityCard: View {
    let averageQuality: Double
    
    private var qualityText: String {
        switch averageQuality {
        case 4.5...5.0:
            return "Exceptional"
        case 3.5..<4.5:
            return "Great"
        case 2.5..<3.5:
            return "Good"
        case 1.5..<2.5:
            return "Fair"
        default:
            return "Needs Focus"
        }
    }
    
    private var qualityColor: Color {
        switch averageQuality {
        case 4.5...5.0:
            return Color(hex: "FFD93D")
        case 3.5..<4.5:
            return Color(hex: "00B894")
        case 2.5..<3.5:
            return Color(hex: "74B9FF")
        case 1.5..<2.5:
            return Color(hex: "FDCB6E")
        default:
            return Color(hex: "E17055")
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Creative Quality Score")
                    .font(AppFonts.headline)
                    .foregroundColor(Color.textDark)
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(String(format: "%.1f", averageQuality))
                        .font(AppFonts.title2)
                        .fontWeight(.bold)
                        .foregroundColor(qualityColor)
                    
                    Text("/ 5.0")
                        .font(AppFonts.caption)
                        .foregroundColor(Color.textDark.opacity(0.6))
                }
            }
            
            HStack {
                Text(qualityText)
                    .font(AppFonts.callout)
                    .fontWeight(.medium)
                    .foregroundColor(qualityColor)
                
                Spacer()
                
                HStack(spacing: 2) {
                    ForEach(1...5, id: \.self) { star in
                        Image(systemName: Double(star) <= averageQuality ? "star.fill" : "star")
                            .font(.callout)
                            .foregroundColor(qualityColor)
                    }
                }
            }
            
            // Quality progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(qualityColor)
                        .frame(width: geometry.size.width * (averageQuality / 5.0), height: 8)
                        .animation(.easeInOut(duration: 0.5), value: averageQuality)
                }
            }
            .frame(height: 8)
            
            Text("Based on your post-session mood ratings")
                .font(AppFonts.caption)
                .foregroundColor(Color.textDark.opacity(0.6))
        }
        .padding(20)
        .cardStyle()
    }
}

#Preview {
    StatisticsView()
        .environmentObject(DataManager())
}