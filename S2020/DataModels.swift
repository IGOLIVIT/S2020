//
//  DataModels.swift
//  TimeNest
//
//  Created by IGOR on 16/10/2025.
//

import Foundation
import Combine

// MARK: - Creative Project Model
struct CreativeProject: Identifiable, Codable {
    let id = UUID()
    var title: String
    var description: String
    var category: ProjectCategory
    var currentStage: ProjectStage
    var stages: [ProjectStageProgress]
    var createdDate: Date
    var targetCompletionDate: Date?
    var isActive: Bool = true
    var color: String // Hex color for visual distinction
    var notes: [ProjectNote] = []
    
    init(title: String, description: String, category: ProjectCategory, targetDate: Date? = nil) {
        self.title = title
        self.description = description
        self.category = category
        self.currentStage = .ideation
        self.createdDate = Date()
        self.targetCompletionDate = targetDate
        self.color = category.defaultColor
        self.stages = ProjectStage.allCases.map { stage in
            ProjectStageProgress(stage: stage, isCompleted: stage == .ideation)
        }
    }
    
    var progress: Double {
        let completedStages = stages.filter { $0.isCompleted }.count
        return Double(completedStages) / Double(stages.count)
    }
    
    var isCompleted: Bool {
        stages.allSatisfy { $0.isCompleted }
    }
}

enum ProjectCategory: String, CaseIterable, Codable {
    case design = "Design"
    case development = "Development"
    case writing = "Writing"
    case art = "Art"
    case music = "Music"
    case photography = "Photography"
    case research = "Research"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .design: return "paintbrush.fill"
        case .development: return "chevron.left.forwardslash.chevron.right"
        case .writing: return "pencil"
        case .art: return "paintpalette.fill"
        case .music: return "music.note"
        case .photography: return "camera.fill"
        case .research: return "magnifyingglass"
        case .other: return "folder.fill"
        }
    }
    
    var defaultColor: String {
        switch self {
        case .design: return "FF6B6B"
        case .development: return "4ECDC4"
        case .writing: return "45B7D1"
        case .art: return "F39C12"
        case .music: return "9B59B6"
        case .photography: return "E67E22"
        case .research: return "27AE60"
        case .other: return "95A5A6"
        }
    }
}

enum ProjectStage: String, CaseIterable, Codable {
    case ideation = "Ideation"
    case research = "Research"
    case planning = "Planning"
    case creation = "Creation"
    case refinement = "Refinement"
    case finalization = "Finalization"
    
    var description: String {
        switch self {
        case .ideation: return "Brainstorming and concept development"
        case .research: return "Gathering information and inspiration"
        case .planning: return "Creating structure and roadmap"
        case .creation: return "Active creation and development"
        case .refinement: return "Improving and polishing"
        case .finalization: return "Final touches and completion"
        }
    }
    
    var icon: String {
        switch self {
        case .ideation: return "lightbulb.fill"
        case .research: return "magnifyingglass"
        case .planning: return "map.fill"
        case .creation: return "hammer.fill"
        case .refinement: return "slider.horizontal.3"
        case .finalization: return "checkmark.seal.fill"
        }
    }
}

struct ProjectStageProgress: Identifiable, Codable {
    let id = UUID()
    let stage: ProjectStage
    var isCompleted: Bool
    var completedDate: Date?
    var timeSpent: TimeInterval = 0 // in seconds
    
    mutating func complete() {
        isCompleted = true
        completedDate = Date()
    }
}

struct ProjectNote: Identifiable, Codable {
    let id = UUID()
    var content: String
    let createdDate: Date
    var mood: CreativeMood?
    
    init(content: String, mood: CreativeMood? = nil) {
        self.content = content
        self.createdDate = Date()
        self.mood = mood
    }
}

// MARK: - Creative Session Model
struct CreativeSession: Identifiable, Codable {
    let id = UUID()
    var projectId: UUID?
    var title: String
    var sessionType: SessionType
    var plannedDuration: TimeInterval
    var actualDuration: TimeInterval?
    var startTime: Date
    var endTime: Date
    var isCompleted: Bool = false
    var preMood: CreativeMood?
    var postMood: CreativeMood?
    var energyLevel: EnergyLevel?
    var qualityRating: Int? // 1-5 stars
    var notes: String = ""
    
    init(title: String, sessionType: SessionType, duration: TimeInterval, startTime: Date) {
        self.title = title
        self.sessionType = sessionType
        self.plannedDuration = duration
        self.startTime = startTime
        self.endTime = startTime.addingTimeInterval(duration)
    }
    
    var timeRange: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return "\(formatter.string(from: startTime)) - \(formatter.string(from: endTime))"
    }
}

enum SessionType: String, CaseIterable, Codable {
    case deepFocus = "Deep Focus"
    case creativeFlow = "Creative Flow"
    case inspirationBreak = "Inspiration Break"
    case quickTasks = "Quick Tasks"
    
    var defaultDuration: TimeInterval {
        switch self {
        case .deepFocus: return 5400 // 90 minutes
        case .creativeFlow: return 3600 // 60 minutes
        case .inspirationBreak: return 1800 // 30 minutes
        case .quickTasks: return 1500 // 25 minutes
        }
    }
    
    var icon: String {
        switch self {
        case .deepFocus: return "brain.head.profile"
        case .creativeFlow: return "wand.and.stars"
        case .inspirationBreak: return "leaf.fill"
        case .quickTasks: return "bolt.fill"
        }
    }
    
    var color: String {
        switch self {
        case .deepFocus: return "6C5CE7"
        case .creativeFlow: return "A29BFE"
        case .inspirationBreak: return "00B894"
        case .quickTasks: return "FDCB6E"
        }
    }
    
    var description: String {
        switch self {
        case .deepFocus: return "Uninterrupted deep work sessions"
        case .creativeFlow: return "Creative exploration and experimentation"
        case .inspirationBreak: return "Rest and inspiration gathering"
        case .quickTasks: return "Administrative and quick tasks"
        }
    }
}

enum CreativeMood: String, CaseIterable, Codable {
    case inspired = "Inspired"
    case focused = "Focused"
    case energetic = "Energetic"
    case calm = "Calm"
    case curious = "Curious"
    case frustrated = "Frustrated"
    case tired = "Tired"
    case blocked = "Blocked"
    
    var emoji: String {
        switch self {
        case .inspired: return "✨"
        case .focused: return "🎯"
        case .energetic: return "⚡"
        case .calm: return "🧘"
        case .curious: return "🤔"
        case .frustrated: return "😤"
        case .tired: return "😴"
        case .blocked: return "🧱"
        }
    }
    
    var color: String {
        switch self {
        case .inspired: return "FFD93D"
        case .focused: return "6C5CE7"
        case .energetic: return "FF6B6B"
        case .calm: return "74B9FF"
        case .curious: return "A29BFE"
        case .frustrated: return "E17055"
        case .tired: return "636E72"
        case .blocked: return "2D3436"
        }
    }
}

enum EnergyLevel: String, CaseIterable, Codable {
    case high = "High"
    case medium = "Medium"
    case low = "Low"
    
    var emoji: String {
        switch self {
        case .high: return "🔥"
        case .medium: return "⚡"
        case .low: return "🌙"
        }
    }
}

// MARK: - Focus Session Model (Legacy)
struct FocusSession: Identifiable, Codable {
    let id = UUID()
    let date: Date
    let duration: TimeInterval // in seconds
    let isCompleted: Bool
    
    init(duration: TimeInterval, isCompleted: Bool = false) {
        self.date = Date()
        self.duration = duration
        self.isCompleted = isCompleted
    }
}

// MARK: - Creative Progress Model
struct CreativeProgress: Codable {
    var totalCreativeSessions: Int = 0
    var totalCreativeTime: TimeInterval = 0
    var completedProjects: Int = 0
    var activeProjects: Int = 0
    var creativeBreakthroughs: Int = 0 // High-quality sessions
    var inspirationDays: Int = 0 // Days with multiple good sessions
    var currentStreak: Int = 0
    var lastActiveDate: Date?
    var bestCreativeDay: Date?
    var bestCreativeDayTime: TimeInterval = 0
    
    // Session type statistics
    var deepFocusSessions: Int = 0
    var creativeFlowSessions: Int = 0
    var inspirationBreakSessions: Int = 0
    var quickTaskSessions: Int = 0
    
    // Mood tracking
    var moodHistory: [MoodEntry] = []
    
    mutating func addCreativeSession(_ session: CreativeSession) {
        if session.isCompleted {
            totalCreativeSessions += 1
            if let actualDuration = session.actualDuration {
                totalCreativeTime += actualDuration
            } else {
                totalCreativeTime += session.plannedDuration
            }
            
            // Track session types
            switch session.sessionType {
            case .deepFocus:
                deepFocusSessions += 1
            case .creativeFlow:
                creativeFlowSessions += 1
            case .inspirationBreak:
                inspirationBreakSessions += 1
            case .quickTasks:
                quickTaskSessions += 1
            }
            
            // Check for breakthrough (high quality rating)
            if let quality = session.qualityRating, quality >= 4 {
                creativeBreakthroughs += 1
            }
            
            // Track mood if available
            if let preMood = session.preMood, let postMood = session.postMood {
                moodHistory.append(MoodEntry(
                    date: session.startTime,
                    preMood: preMood,
                    postMood: postMood,
                    sessionType: session.sessionType
                ))
            }
            
            updateStreak()
            checkForInspirationDay()
        }
    }
    
    mutating func completeProject() {
        completedProjects += 1
    }
    
    mutating func updateActiveProjects(_ count: Int) {
        activeProjects = count
    }
    
    mutating func reset() {
        totalCreativeSessions = 0
        totalCreativeTime = 0
        completedProjects = 0
        activeProjects = 0
        creativeBreakthroughs = 0
        inspirationDays = 0
        currentStreak = 0
        lastActiveDate = nil
        bestCreativeDay = nil
        bestCreativeDayTime = 0
        deepFocusSessions = 0
        creativeFlowSessions = 0
        inspirationBreakSessions = 0
        quickTaskSessions = 0
        moodHistory = []
    }
    
    private mutating func updateStreak() {
        let today = Calendar.current.startOfDay(for: Date())
        
        if let lastDate = lastActiveDate {
            let lastActiveDay = Calendar.current.startOfDay(for: lastDate)
            let daysBetween = Calendar.current.dateComponents([.day], from: lastActiveDay, to: today).day ?? 0
            
            if daysBetween == 1 {
                currentStreak += 1
            } else if daysBetween > 1 {
                currentStreak = 1
            }
        } else {
            currentStreak = 1
        }
        
        lastActiveDate = Date()
    }
    
    private mutating func checkForInspirationDay() {
        let today = Calendar.current.startOfDay(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        
        // Count today's creative time
        let todaysTime = moodHistory
            .filter { entry in
                entry.date >= today && entry.date < tomorrow
            }
            .reduce(0.0) { _, _ in 3600 } // Approximate session time
        
        if todaysTime > bestCreativeDayTime {
            bestCreativeDay = Date()
            bestCreativeDayTime = todaysTime
        }
        
        // Check if it's an inspiration day (multiple good sessions)
        let todaysGoodSessions = moodHistory
            .filter { entry in
                entry.date >= today && entry.date < tomorrow &&
                (entry.postMood == .inspired || entry.postMood == .focused || entry.postMood == .energetic)
            }
        
        if todaysGoodSessions.count >= 2 {
            inspirationDays += 1
        }
    }
    
    var totalCreativeTimeFormatted: String {
        let hours = Int(totalCreativeTime) / 3600
        let minutes = Int(totalCreativeTime) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    var averageSessionQuality: Double {
        let qualityEntries = moodHistory.compactMap { entry -> Double? in
            switch entry.postMood {
            case .inspired, .focused: return 5.0
            case .energetic, .calm: return 4.0
            case .curious: return 3.0
            case .frustrated: return 2.0
            case .tired, .blocked: return 1.0
            }
        }
        
        return qualityEntries.isEmpty ? 0 : qualityEntries.reduce(0, +) / Double(qualityEntries.count)
    }
}

struct MoodEntry: Codable {
    let date: Date
    let preMood: CreativeMood
    let postMood: CreativeMood
    let sessionType: SessionType
}

// MARK: - Creative Data Manager
@MainActor
class DataManager: ObservableObject {
    @Published var projects: [CreativeProject] = []
    @Published var creativeSessions: [CreativeSession] = []
    @Published var focusSessions: [FocusSession] = [] // Keep for compatibility
    @Published var creativeProgress = CreativeProgress()
    @Published var hasCompletedOnboarding = false
    
    private let projectsKey = "CreativeProjects"
    private let creativeSessionsKey = "CreativeSessions"
    private let focusSessionsKey = "SavedFocusSessions"
    private let creativeProgressKey = "CreativeProgress"
    private let onboardingKey = "HasCompletedOnboarding"
    
    init() {
        loadData()
        updateActiveProjectsCount()
    }
    
    // MARK: - Project Management
    func addProject(_ project: CreativeProject) {
        projects.append(project)
        updateActiveProjectsCount()
        saveProjects()
    }
    
    func updateProject(_ project: CreativeProject) {
        if let index = projects.firstIndex(where: { $0.id == project.id }) {
            let wasCompleted = projects[index].isCompleted
            projects[index] = project
            
            // Check if project was just completed
            if !wasCompleted && project.isCompleted {
                creativeProgress.completeProject()
                saveCreativeProgress()
            }
            
            updateActiveProjectsCount()
            saveProjects()
        }
    }
    
    func deleteProject(_ project: CreativeProject) {
        projects.removeAll { $0.id == project.id }
        updateActiveProjectsCount()
        saveProjects()
    }
    
    func advanceProjectStage(_ projectId: UUID, stage: ProjectStage) {
        if let index = projects.firstIndex(where: { $0.id == projectId }) {
            if let stageIndex = projects[index].stages.firstIndex(where: { $0.stage == stage }) {
                projects[index].stages[stageIndex].complete()
                
                // Update current stage to next uncompleted stage
                if let nextStage = projects[index].stages.first(where: { !$0.isCompleted }) {
                    projects[index].currentStage = nextStage.stage
                }
                
                updateProject(projects[index])
            }
        }
    }
    
    func addNoteToProject(_ projectId: UUID, note: ProjectNote) {
        if let index = projects.firstIndex(where: { $0.id == projectId }) {
            projects[index].notes.append(note)
            saveProjects()
        }
    }
    
    var activeProjects: [CreativeProject] {
        projects.filter { $0.isActive && !$0.isCompleted }
    }
    
    var completedProjects: [CreativeProject] {
        projects.filter { $0.isCompleted }
    }
    
    var todaysMainProject: CreativeProject? {
        // Return the most recently worked on active project
        activeProjects.sorted { project1, project2 in
            let sessions1 = todaysCreativeSessions.filter { $0.projectId == project1.id }
            let sessions2 = todaysCreativeSessions.filter { $0.projectId == project2.id }
            return sessions1.count > sessions2.count
        }.first
    }
    
    // MARK: - Creative Session Management
    func addCreativeSession(_ session: CreativeSession) {
        creativeSessions.append(session)
        creativeProgress.addCreativeSession(session)
        
        // Update project stage time if linked to project
        if let projectId = session.projectId,
           let projectIndex = projects.firstIndex(where: { $0.id == projectId }) {
            let currentStage = projects[projectIndex].currentStage
            if let stageIndex = projects[projectIndex].stages.firstIndex(where: { $0.stage == currentStage }) {
                let timeToAdd = session.actualDuration ?? session.plannedDuration
                projects[projectIndex].stages[stageIndex].timeSpent += timeToAdd
            }
        }
        
        saveCreativeSessions()
        saveCreativeProgress()
        saveProjects()
    }
    
    func updateCreativeSession(_ session: CreativeSession) {
        if let index = creativeSessions.firstIndex(where: { $0.id == session.id }) {
            creativeSessions[index] = session
            saveCreativeSessions()
        }
    }
    
    var todaysCreativeSessions: [CreativeSession] {
        let today = Calendar.current.startOfDay(for: Date())
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        
        return creativeSessions.filter { session in
            session.startTime >= today && session.startTime < tomorrow
        }.sorted { $0.startTime < $1.startTime }
    }
    
    // MARK: - Focus Session Management (Legacy compatibility)
    func addFocusSession(_ session: FocusSession) {
        focusSessions.append(session)
        
        // Convert to creative session for new system
        let creativeSession = CreativeSession(
            title: "Focus Session",
            sessionType: .deepFocus,
            duration: session.duration,
            startTime: session.date
        )
        var mutableSession = creativeSession
        mutableSession.isCompleted = session.isCompleted
        mutableSession.actualDuration = session.duration
        
        addCreativeSession(mutableSession)
        saveFocusSessions()
    }
    
    // MARK: - Progress Management
    func resetProgress() {
        creativeProgress.reset()
        creativeSessions.removeAll()
        focusSessions.removeAll()
        saveCreativeProgress()
        saveCreativeSessions()
        saveFocusSessions()
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: onboardingKey)
    }
    
    private func updateActiveProjectsCount() {
        creativeProgress.updateActiveProjects(activeProjects.count)
    }
    
    // MARK: - Analytics
    func getProjectProgress(_ projectId: UUID) -> Double {
        guard let project = projects.first(where: { $0.id == projectId }) else { return 0 }
        return project.progress
    }
    
    func getSessionsForProject(_ projectId: UUID) -> [CreativeSession] {
        return creativeSessions.filter { $0.projectId == projectId }
    }
    
    func getMoodTrend(for days: Int = 7) -> [MoodEntry] {
        let startDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        return creativeProgress.moodHistory.filter { $0.date >= startDate }
    }
    
    // MARK: - Data Persistence
    private func saveProjects() {
        if let encoded = try? JSONEncoder().encode(projects) {
            UserDefaults.standard.set(encoded, forKey: projectsKey)
        }
    }
    
    private func loadProjects() {
        if let data = UserDefaults.standard.data(forKey: projectsKey),
           let decoded = try? JSONDecoder().decode([CreativeProject].self, from: data) {
            projects = decoded
        }
    }
    
    private func saveCreativeSessions() {
        if let encoded = try? JSONEncoder().encode(creativeSessions) {
            UserDefaults.standard.set(encoded, forKey: creativeSessionsKey)
        }
    }
    
    private func loadCreativeSessions() {
        if let data = UserDefaults.standard.data(forKey: creativeSessionsKey),
           let decoded = try? JSONDecoder().decode([CreativeSession].self, from: data) {
            creativeSessions = decoded
        }
    }
    
    private func saveFocusSessions() {
        if let encoded = try? JSONEncoder().encode(focusSessions) {
            UserDefaults.standard.set(encoded, forKey: focusSessionsKey)
        }
    }
    
    private func loadFocusSessions() {
        if let data = UserDefaults.standard.data(forKey: focusSessionsKey),
           let decoded = try? JSONDecoder().decode([FocusSession].self, from: data) {
            focusSessions = decoded
        }
    }
    
    private func saveCreativeProgress() {
        if let encoded = try? JSONEncoder().encode(creativeProgress) {
            UserDefaults.standard.set(encoded, forKey: creativeProgressKey)
        }
    }
    
    private func loadCreativeProgress() {
        if let data = UserDefaults.standard.data(forKey: creativeProgressKey),
           let decoded = try? JSONDecoder().decode(CreativeProgress.self, from: data) {
            creativeProgress = decoded
        }
    }
    
    private func loadOnboardingStatus() {
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: onboardingKey)
    }
    
    private func loadData() {
        loadProjects()
        loadCreativeSessions()
        loadFocusSessions()
        loadCreativeProgress()
        loadOnboardingStatus()
    }
}