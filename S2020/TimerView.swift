//
//  TimerView.swift
//  TimeNest
//
//  Created by IGOR on 16/10/2025.
//

import SwiftUI
import Combine

struct TimerView: View {
    @EnvironmentObject var dataManager: DataManager
    @StateObject private var timerManager = TimerManager()
    @State private var selectedSessionType: SessionType = .creativeFlow
    @State private var selectedProject: CreativeProject?
    @State private var showingCompletionAnimation = false
    @State private var showingSessionSetup = false
    @State private var currentSession: CreativeSession?
    @State private var preMood: CreativeMood?
    @State private var energyLevel: EnergyLevel = .medium
    
    private var selectedDuration: TimeInterval {
        selectedSessionType.defaultDuration
    }
    
    var body: some View {
        ZStack {
            AnimatedBackground()
            
            ScrollView {
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Creative Focus")
                            .font(AppFonts.title)
                            .foregroundColor(Color.textDark)
                        
                        Text("Enter your creative flow state")
                            .font(AppFonts.callout)
                            .foregroundColor(Color.textDark.opacity(0.7))
                    }
                    .slideUpAnimation()
                    
                    // Circular Timer
                    ZStack {
                        // Background circle
                        Circle()
                            .stroke(Color.accentBlue.opacity(0.2), lineWidth: 12)
                            .frame(width: 250, height: 250)
                        
                        // Progress circle
                        Circle()
                            .trim(from: 0, to: timerManager.progress)
                            .stroke(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(hex: selectedSessionType.color),
                                        Color.primaryOrange
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                style: StrokeStyle(lineWidth: 12, lineCap: .round)
                            )
                            .frame(width: 250, height: 250)
                            .rotationEffect(.degrees(-90))
                            .animation(.linear(duration: 1), value: timerManager.progress)
                        
                        // Timer display
                        VStack(spacing: 12) {
                            Text(timerManager.timeDisplayText)
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundColor(Color.textDark)
                                .monospacedDigit()
                            
                            VStack(spacing: 4) {
                                HStack {
                                    Image(systemName: selectedSessionType.icon)
                                        .font(.callout)
                                    Text(selectedSessionType.rawValue)
                                        .font(AppFonts.callout)
                                }
                                .foregroundColor(Color(hex: selectedSessionType.color))
                                
                                if timerManager.isRunning {
                                    Text("Stay in the flow...")
                                        .font(AppFonts.caption)
                                        .foregroundColor(Color.textDark.opacity(0.6))
                                        .pulseAnimation()
                                } else if timerManager.isPaused {
                                    Text("Paused")
                                        .font(AppFonts.caption)
                                        .foregroundColor(Color.primaryOrange)
                                } else {
                                    Text("Ready to create")
                                        .font(AppFonts.caption)
                                        .foregroundColor(Color.textDark.opacity(0.6))
                                }
                            }
                        }
                    }
                    .slideUpAnimation()
                    
                    // Session Type Selector (when not running)
                    if !timerManager.isRunning && !timerManager.isPaused {
                        VStack(spacing: 16) {
                            Text("Choose Your Creative Mode")
                                .font(AppFonts.headline)
                                .foregroundColor(Color.textDark)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 12) {
                                ForEach(SessionType.allCases, id: \.self) { sessionType in
                                    CreativeSessionTypeCard(
                                        sessionType: sessionType,
                                        isSelected: selectedSessionType == sessionType,
                                        onTap: {
                                            selectedSessionType = sessionType
                                            timerManager.setDuration(sessionType.defaultDuration)
                                        }
                                    )
                                }
                            }
                        }
                        .slideUpAnimation()
                    }
                    
                    // Project Selection (when not running)
                    if !timerManager.isRunning && !timerManager.isPaused && !dataManager.activeProjects.isEmpty {
                        VStack(spacing: 12) {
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
                    
                    // Control Buttons
                    HStack(spacing: 20) {
                        if timerManager.isRunning {
                            // Pause Button
                            Button(action: {
                                timerManager.pauseTimer()
                            }) {
                                Image(systemName: "pause.fill")
                                    .font(.title2)
                                    .foregroundColor(.white)
                                    .frame(width: 60, height: 60)
                                    .background(Circle().fill(Color.primaryOrange))
                            }
                        } else if timerManager.isPaused {
                            // Resume Button
                            Button(action: {
                                timerManager.resumeTimer()
                            }) {
                                Image(systemName: "play.fill")
                                    .font(.title2)
                                    .foregroundColor(.white)
                                    .frame(width: 60, height: 60)
                                    .background(Circle().fill(Color.primaryOrange))
                            }
                            
                            // Reset Button
                            Button(action: {
                                timerManager.resetTimer()
                                currentSession = nil
                            }) {
                                Image(systemName: "stop.fill")
                                    .font(.title2)
                                    .foregroundColor(.white)
                                    .frame(width: 60, height: 60)
                                    .background(Circle().fill(Color.accentBlue))
                            }
                        } else {
                            // Start Button
                            Button(action: startCreativeSession) {
                                HStack {
                                    Image(systemName: selectedSessionType.icon)
                                        .font(.title3)
                                    Text("Start \(selectedSessionType.rawValue)")
                                        .font(AppFonts.headline)
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 32)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 30)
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
                            .pulseAnimation()
                        }
                    }
                    .slideUpAnimation()
                    
                    // Creative Progress Display
                    CreativeProgressDisplay(progress: dataManager.creativeProgress)
                        .slideUpAnimation()
                    
                    Spacer(minLength: 100)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
            
            // Completion Animation Overlay
            if showingCompletionAnimation {
                CreativeCompletionView(
                    sessionType: selectedSessionType,
                    onComplete: { rating, postMood in
                        completeSession(rating: rating, postMood: postMood)
                        showingCompletionAnimation = false
                    }
                )
            }
        }
        .onReceive(timerManager.$isCompleted) { isCompleted in
            if isCompleted {
                showingCompletionAnimation = true
            }
        }
        .onAppear {
            timerManager.setDuration(selectedDuration)
        }
    }
    
    private func startCreativeSession() {
        // Create new creative session
        let session = CreativeSession(
            title: "\(selectedSessionType.rawValue) Session",
            sessionType: selectedSessionType,
            duration: selectedDuration,
            startTime: Date()
        )
        
        var mutableSession = session
        mutableSession.projectId = selectedProject?.id
        mutableSession.preMood = preMood
        mutableSession.energyLevel = energyLevel
        
        currentSession = mutableSession
        timerManager.startTimer()
    }
    
    private func completeSession(rating: Int, postMood: CreativeMood?) {
        guard var session = currentSession else { return }
        
        session.isCompleted = true
        session.actualDuration = selectedDuration - timerManager.timeRemaining
        session.qualityRating = rating
        session.postMood = postMood
        
        dataManager.addCreativeSession(session)
        timerManager.resetTimer()
        currentSession = nil
    }
}

// MARK: - Creative Session Type Card
struct CreativeSessionTypeCard: View {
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
                    
                    Text("\(Int(sessionType.defaultDuration / 60)) min")
                        .font(AppFonts.caption)
                        .foregroundColor(isSelected ? .white.opacity(0.8) : Color.textDark.opacity(0.6))
                    
                    Text(sessionType.description)
                        .font(AppFonts.caption)
                        .foregroundColor(isSelected ? .white.opacity(0.7) : Color.textDark.opacity(0.5))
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

// MARK: - Creative Progress Display
struct CreativeProgressDisplay: View {
    let progress: CreativeProgress
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Your Creative Journey")
                .font(AppFonts.headline)
                .foregroundColor(Color.textDark)
            
            HStack(spacing: 20) {
                CreativeStatItem(
                    title: "Breakthroughs",
                    value: "\(progress.creativeBreakthroughs)",
                    icon: "lightbulb.fill",
                    color: Color(hex: "FFD93D")
                )
                
                CreativeStatItem(
                    title: "Flow Sessions",
                    value: "\(progress.creativeFlowSessions)",
                    icon: "wand.and.stars",
                    color: Color(hex: "A29BFE")
                )
                
                CreativeStatItem(
                    title: "Streak",
                    value: "\(progress.currentStreak)",
                    icon: "flame.fill",
                    color: Color.primaryOrange
                )
            }
        }
        .padding(20)
        .background(Color.cardWhite.opacity(0.8))
        .cornerRadius(20)
    }
}

// MARK: - Creative Stat Item
struct CreativeStatItem: View {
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
    }
}

// MARK: - Creative Completion View
struct CreativeCompletionView: View {
    let sessionType: SessionType
    let onComplete: (Int, CreativeMood?) -> Void
    
    @State private var selectedRating = 3
    @State private var selectedMood: CreativeMood?
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var sparkleRotation: Double = 0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            VStack(spacing: 32) {
                // Celebration animation
                ZStack {
                    ForEach(0..<6) { index in
                        Image(systemName: "sparkle")
                            .font(.title2)
                            .foregroundColor(Color(hex: sessionType.color))
                            .scaleEffect(0.8)
                            .rotationEffect(.degrees(sparkleRotation + Double(index * 60)))
                            .offset(
                                x: cos(Double(index * 60) * .pi / 180) * 50,
                                y: sin(Double(index * 60) * .pi / 180) * 50
                            )
                    }
                    
                    // Center icon
                    Image(systemName: sessionType.icon)
                        .font(.system(size: 40))
                        .foregroundColor(Color(hex: sessionType.color))
                }
                
                VStack(spacing: 16) {
                    Text("Creative Session Complete!")
                        .font(AppFonts.title2)
                        .foregroundColor(.white)
                        .fontWeight(.bold)
                    
                    Text("How did it go?")
                        .font(AppFonts.body)
                        .foregroundColor(.white.opacity(0.9))
                    
                    // Quality Rating
                    VStack(spacing: 12) {
                        Text("Quality")
                            .font(AppFonts.callout)
                            .foregroundColor(.white.opacity(0.8))
                        
                        HStack(spacing: 8) {
                            ForEach(1...5, id: \.self) { star in
                                Button(action: {
                                    selectedRating = star
                                }) {
                                    Image(systemName: star <= selectedRating ? "star.fill" : "star")
                                        .font(.title3)
                                        .foregroundColor(star <= selectedRating ? Color(hex: "FFD93D") : Color.white.opacity(0.5))
                                }
                            }
                        }
                    }
                    
                    // Post-session Mood
                    VStack(spacing: 12) {
                        Text("How do you feel now?")
                            .font(AppFonts.callout)
                            .foregroundColor(.white.opacity(0.8))
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 8) {
                            ForEach(CreativeMood.allCases, id: \.self) { mood in
                                Button(action: {
                                    selectedMood = selectedMood == mood ? nil : mood
                                }) {
                                    VStack(spacing: 4) {
                                        Text(mood.emoji)
                                            .font(.title3)
                                        
                                        Text(mood.rawValue)
                                            .font(.caption2)
                                            .foregroundColor(selectedMood == mood ? Color(hex: mood.color) : .white.opacity(0.7))
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.7)
                                    }
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 4)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(selectedMood == mood ? Color.white.opacity(0.2) : Color.clear)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 8)
                                                    .stroke(selectedMood == mood ? Color.white : Color.clear, lineWidth: 1)
                                            )
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                    
                    Button("Complete Session") {
                        onComplete(selectedRating, selectedMood)
                    }
                    .buttonStyle(PrimaryButtonStyle())
                }
                .padding(.horizontal, 40)
            }
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                scale = 1.0
                opacity = 1.0
            }
            
            withAnimation(.linear(duration: 3).repeatForever(autoreverses: false).delay(0.2)) {
                sparkleRotation = 360
            }
        }
    }
}

// MARK: - Timer Manager
class TimerManager: ObservableObject {
    @Published var timeRemaining: TimeInterval = 3600 // 60 minutes default
    @Published var isRunning = false
    @Published var isPaused = false
    @Published var isCompleted = false
    
    private var timer: Timer?
    private var totalDuration: TimeInterval = 3600
    
    var progress: CGFloat {
        guard totalDuration > 0 else { return 0 }
        return CGFloat(1 - (timeRemaining / totalDuration))
    }
    
    var timeDisplayText: String {
        let minutes = Int(timeRemaining) / 60
        let seconds = Int(timeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    func setDuration(_ duration: TimeInterval) {
        guard !isRunning else { return }
        totalDuration = duration
        timeRemaining = duration
    }
    
    func startTimer() {
        isRunning = true
        isPaused = false
        isCompleted = false
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.completeTimer()
            }
        }
    }
    
    func pauseTimer() {
        isRunning = false
        isPaused = true
        timer?.invalidate()
        timer = nil
    }
    
    func resumeTimer() {
        startTimer()
    }
    
    func resetTimer() {
        isRunning = false
        isPaused = false
        isCompleted = false
        timeRemaining = totalDuration
        timer?.invalidate()
        timer = nil
    }
    
    private func completeTimer() {
        isRunning = false
        isPaused = false
        isCompleted = true
        timer?.invalidate()
        timer = nil
    }
    
    deinit {
        timer?.invalidate()
    }
}

#Preview {
    TimerView()
        .environmentObject(DataManager())
}