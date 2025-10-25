//
//  AddProjectView.swift
//  TimeNest
//
//  Created by IGOR on 16/10/2025.
//

import SwiftUI

struct AddProjectView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var projectTitle = ""
    @State private var projectDescription = ""
    @State private var selectedCategory: ProjectCategory = .design
    @State private var targetDate: Date?
    @State private var hasTargetDate = false
    @State private var selectedColor = "FF6B6B"
    
    private let availableColors = [
        "FF6B6B", "4ECDC4", "45B7D1", "F39C12", "9B59B6",
        "E67E22", "27AE60", "E74C3C", "3498DB", "8E44AD"
    ]
    
    private var isValidProject: Bool {
        !projectTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !projectDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.backgroundYellow.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 8) {
                            Text("Create New Project")
                                .font(AppFonts.title2)
                                .fontWeight(.bold)
                                .foregroundColor(Color.textDark)
                            
                            Text("Start your creative journey")
                                .font(AppFonts.callout)
                                .foregroundColor(Color.textDark.opacity(0.7))
                        }
                        .slideUpAnimation()
                        
                        // Project Title
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Project Title")
                                .font(AppFonts.headline)
                                .foregroundColor(Color.textDark)
                            
                            TextField("Enter your project name", text: $projectTitle)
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
                        
                        // Project Description
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Description")
                                .font(AppFonts.headline)
                                .foregroundColor(Color.textDark)
                            
                            TextField("Describe your creative vision", text: $projectDescription)
                                .font(AppFonts.body)
                                .lineLimit(4)
                                .padding(16)
                                .background(Color.cardWhite)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.accentBlue.opacity(0.3), lineWidth: 1)
                                )
                        }
                        .slideUpAnimation()
                        
                        // Category Selection
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Category")
                                .font(AppFonts.headline)
                                .foregroundColor(Color.textDark)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 12) {
                                ForEach(ProjectCategory.allCases, id: \.self) { category in
                                    CategoryCard(
                                        category: category,
                                        isSelected: selectedCategory == category,
                                        onTap: {
                                            selectedCategory = category
                                            selectedColor = category.defaultColor
                                        }
                                    )
                                }
                            }
                        }
                        .slideUpAnimation()
                        
                        // Color Selection
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Project Color")
                                .font(AppFonts.headline)
                                .foregroundColor(Color.textDark)
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                                ForEach(availableColors, id: \.self) { color in
                                    ColorSwatch(
                                        color: color,
                                        isSelected: selectedColor == color,
                                        onTap: { selectedColor = color }
                                    )
                                }
                            }
                        }
                        .slideUpAnimation()
                        
                        // Target Date
                        VStack(alignment: .leading, spacing: 12) {
                            Toggle(isOn: $hasTargetDate) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Set Target Completion Date")
                                        .font(AppFonts.callout)
                                        .foregroundColor(Color.textDark)
                                    
                                    Text("Optional deadline for motivation")
                                        .font(AppFonts.caption)
                                        .foregroundColor(Color.textDark.opacity(0.6))
                                }
                            }
                            .toggleStyle(SwitchToggleStyle(tint: Color.primaryOrange))
                            
                            if hasTargetDate {
                                DatePicker(
                                    "Target Date",
                                    selection: Binding(
                                        get: { targetDate ?? Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date() },
                                        set: { targetDate = $0 }
                                    ),
                                    in: Date()...,
                                    displayedComponents: [.date]
                                )
                                .datePickerStyle(GraphicalDatePickerStyle())
                                .accentColor(Color.primaryOrange)
                                .background(Color.cardWhite)
                                .cornerRadius(12)
                            }
                        }
                        .padding(16)
                        .background(Color.cardWhite.opacity(0.8))
                        .cornerRadius(12)
                        .slideUpAnimation()
                        
                        // Project Preview
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Preview")
                                .font(AppFonts.headline)
                                .foregroundColor(Color.textDark)
                            
                            ProjectPreviewCard(
                                title: projectTitle.isEmpty ? "Your Project Title" : projectTitle,
                                description: projectDescription.isEmpty ? "Your project description" : projectDescription,
                                category: selectedCategory,
                                color: selectedColor
                            )
                        }
                        .slideUpAnimation()
                        
                        // Create Button
                        Button(action: createProject) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title3)
                                Text("Create Project")
                                    .font(AppFonts.headline)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 25)
                                    .fill(isValidProject ? Color.primaryOrange : Color.gray)
                            )
                        }
                        .disabled(!isValidProject)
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
                        
                        Text("New Project")
                            .font(AppFonts.headline)
                            .foregroundColor(Color.textDark)
                        
                        Spacer()
                        
                        Button("Create") {
                            createProject()
                        }
                        .foregroundColor(isValidProject ? Color.primaryOrange : Color.gray)
                        .disabled(!isValidProject)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(Color.backgroundYellow.opacity(0.95))
                    
                    Spacer()
                }
            )
        }
    }
    
    private func createProject() {
        let project = CreativeProject(
            title: projectTitle.trimmingCharacters(in: .whitespacesAndNewlines),
            description: projectDescription.trimmingCharacters(in: .whitespacesAndNewlines),
            category: selectedCategory,
            targetDate: hasTargetDate ? targetDate : nil
        )
        
        var mutableProject = project
        mutableProject.color = selectedColor
        
        dataManager.addProject(mutableProject)
        dismiss()
    }
}

// MARK: - Category Card
struct CategoryCard: View {
    let category: ProjectCategory
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                Image(systemName: category.icon)
                    .font(.title2)
                    .foregroundColor(isSelected ? .white : Color(hex: category.defaultColor))
                
                Text(category.rawValue)
                    .font(AppFonts.caption)
                    .fontWeight(.medium)
                    .foregroundColor(isSelected ? .white : Color.textDark)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color(hex: category.defaultColor) : Color.cardWhite)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(hex: category.defaultColor).opacity(0.3), lineWidth: isSelected ? 0 : 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - Color Swatch
struct ColorSwatch: View {
    let color: String
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            Circle()
                .fill(Color(hex: color))
                .frame(width: 40, height: 40)
                .overlay(
                    Circle()
                        .stroke(Color.white, lineWidth: isSelected ? 3 : 0)
                        .overlay(
                            Circle()
                                .stroke(Color.textDark.opacity(0.2), lineWidth: 1)
                        )
                )
                .scaleEffect(isSelected ? 1.2 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Project Preview Card
struct ProjectPreviewCard: View {
    let title: String
    let description: String
    let category: ProjectCategory
    let color: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: category.icon)
                    .font(.title3)
                    .foregroundColor(Color(hex: color))
                
                Spacer()
                
                Circle()
                    .fill(Color(hex: color))
                    .frame(width: 8, height: 8)
            }
            
            Text(title)
                .font(AppFonts.callout)
                .fontWeight(.medium)
                .foregroundColor(Color.textDark)
                .lineLimit(2)
            
            Text(description)
                .font(AppFonts.caption)
                .foregroundColor(Color.textDark.opacity(0.7))
                .lineLimit(3)
            
            Text("Ideation")
                .font(AppFonts.caption)
                .foregroundColor(Color.accentBlue)
            
            // Mini progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 4)
                    
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(hex: color))
                        .frame(width: geometry.size.width * 0.17, height: 4) // 1/6 for first stage
                }
            }
            .frame(height: 4)
        }
        .padding(16)
        .background(Color.cardWhite)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    AddProjectView()
        .environmentObject(DataManager())
}
