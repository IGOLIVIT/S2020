//
//  OnboardingView.swift
//  TimeNest
//
//  Created by IGOR on 16/10/2025.
//

import SwiftUI

struct OnboardingView: View {
    @StateObject private var dataManager = DataManager()
    @State private var currentPage = 0
    @State private var showMainApp = false
    
    var body: some View {
        if showMainApp {
            MainAppView()
                .environmentObject(dataManager)
        } else {
            ZStack {
                AnimatedBackground()
                
                TabView(selection: $currentPage) {
                    OnboardingPage1()
                        .tag(0)
                    OnboardingPage2()
                        .tag(1)
                    OnboardingPage3(onGetStarted: {
                        dataManager.completeOnboarding()
                        withAnimation(.easeInOut(duration: 0.5)) {
                            showMainApp = true
                        }
                    })
                    .tag(2)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
                .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
            }
        }
    }
}

// MARK: - Onboarding Page 1: Sunrise Animation
struct OnboardingPage1: View {
    @State private var sunOffset: CGFloat = 100
    @State private var sunOpacity: Double = 0
    @State private var raysRotation: Double = 0
    @State private var textOpacity: Double = 0
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Animated Sunrise
            ZStack {
                // Sun rays
                ForEach(0..<8) { index in
                    Rectangle()
                        .fill(Color.primaryOrange.opacity(0.6))
                        .frame(width: 3, height: 40)
                        .offset(y: -60)
                        .rotationEffect(.degrees(Double(index) * 45 + raysRotation))
                }
                
                // Sun
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [Color.yellow, Color.primaryOrange]),
                            center: .center,
                            startRadius: 10,
                            endRadius: 50
                        )
                    )
                    .frame(width: 100, height: 100)
                    .offset(y: sunOffset)
                    .opacity(sunOpacity)
                
                // Horizon line
                Rectangle()
                    .fill(Color.accentBlue.opacity(0.3))
                    .frame(height: 2)
                    .offset(y: 50)
            }
            .frame(height: 200)
            
            VStack(spacing: 16) {
                        Text("Ignite your creative spark")
                            .font(AppFonts.title)
                            .foregroundColor(Color.textDark)
                            .multilineTextAlignment(.center)
                            .opacity(textOpacity)
                        
                        Text("Welcome to TimeNest - your creative sanctuary")
                            .font(AppFonts.body)
                            .foregroundColor(Color.textDark.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .opacity(textOpacity)
            }
            .padding(.horizontal, 40)
            
            Spacer()
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.5)) {
                sunOffset = -20
                sunOpacity = 1
            }
            
            withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                raysRotation = 360
            }
            
            withAnimation(.easeIn(duration: 1).delay(0.5)) {
                textOpacity = 1
            }
        }
    }
}

// MARK: - Onboarding Page 2: Clock and Checklist Animation
struct OnboardingPage2: View {
    @State private var clockRotation: Double = 0
    @State private var checkmarkStates: [Bool] = [false, false, false]
    @State private var textOpacity: Double = 0
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Animated Clock and Checklist
            HStack(spacing: 30) {
                // Clock
                ZStack {
                    Circle()
                        .stroke(Color.accentBlue, lineWidth: 4)
                        .frame(width: 80, height: 80)
                    
                    // Clock hands
                    Rectangle()
                        .fill(Color.textDark)
                        .frame(width: 2, height: 25)
                        .offset(y: -12)
                        .rotationEffect(.degrees(clockRotation))
                    
                    Rectangle()
                        .fill(Color.primaryOrange)
                        .frame(width: 1.5, height: 35)
                        .offset(y: -17)
                        .rotationEffect(.degrees(clockRotation * 12))
                    
                    Circle()
                        .fill(Color.textDark)
                        .frame(width: 6, height: 6)
                }
                
                // Checklist
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(0..<3) { index in
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .stroke(Color.accentBlue, lineWidth: 2)
                                    .frame(width: 20, height: 20)
                                
                                if checkmarkStates[index] {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(Color.accentBlue)
                                        .scaleEffect(checkmarkStates[index] ? 1 : 0)
                                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: checkmarkStates[index])
                                }
                            }
                            
                            Rectangle()
                                .fill(Color.textDark.opacity(0.3))
                                .frame(width: 60, height: 2)
                                .cornerRadius(1)
                        }
                    }
                }
            }
            .frame(height: 120)
            
            VStack(spacing: 16) {
                Text("Structure your creative flow")
                    .font(AppFonts.title)
                    .foregroundColor(Color.textDark)
                    .multilineTextAlignment(.center)
                    .opacity(textOpacity)
                
                Text("Transform ideas into meaningful projects")
                    .font(AppFonts.body)
                    .foregroundColor(Color.textDark.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .opacity(textOpacity)
            }
            .padding(.horizontal, 40)
            
            Spacer()
        }
        .onAppear {
            withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
                clockRotation = 360
            }
            
            // Animate checkmarks sequentially
            for index in 0..<3 {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.5 + 1) {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                        checkmarkStates[index] = true
                    }
                }
            }
            
            withAnimation(.easeIn(duration: 1).delay(0.5)) {
                textOpacity = 1
            }
        }
    }
}

// MARK: - Onboarding Page 3: Calendar to Sun Animation
struct OnboardingPage3: View {
    @State private var showCalendar = true
    @State private var calendarOpacity: Double = 1
    @State private var sunScale: CGFloat = 0
    @State private var sunOpacity: Double = 0
    @State private var textOpacity: Double = 0
    @State private var buttonOpacity: Double = 0
    
    let onGetStarted: () -> Void
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Calendar morphing to Sun
            ZStack {
                // Calendar
                if showCalendar {
                    VStack(spacing: 4) {
                        // Calendar header
                        Rectangle()
                            .fill(Color.accentBlue)
                            .frame(width: 100, height: 20)
                            .cornerRadius(4)
                        
                        // Calendar grid
                        VStack(spacing: 2) {
                            ForEach(0..<4) { row in
                                HStack(spacing: 2) {
                                    ForEach(0..<7) { col in
                                        Rectangle()
                                            .fill(Color.textDark.opacity(0.2))
                                            .frame(width: 12, height: 12)
                                            .cornerRadius(2)
                                    }
                                }
                            }
                        }
                    }
                    .opacity(calendarOpacity)
                }
                
                // Happy Sun
                ZStack {
                    // Sun body
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [Color.yellow, Color.primaryOrange]),
                                center: .center,
                                startRadius: 20,
                                endRadius: 50
                            )
                        )
                        .frame(width: 100, height: 100)
                    
                    // Sun face
                    VStack(spacing: 8) {
                        HStack(spacing: 12) {
                            Circle()
                                .fill(Color.textDark)
                                .frame(width: 8, height: 8)
                            Circle()
                                .fill(Color.textDark)
                                .frame(width: 8, height: 8)
                        }
                        
                        Path { path in
                            path.move(to: CGPoint(x: 0, y: 0))
                            path.addQuadCurve(to: CGPoint(x: 20, y: 0), control: CGPoint(x: 10, y: 8))
                        }
                        .stroke(Color.textDark, lineWidth: 2)
                        .frame(width: 20, height: 8)
                    }
                    
                    // Sun rays
                    ForEach(0..<8) { index in
                        Rectangle()
                            .fill(Color.primaryOrange)
                            .frame(width: 3, height: 20)
                            .offset(y: -60)
                            .rotationEffect(.degrees(Double(index) * 45))
                    }
                }
                .scaleEffect(sunScale)
                .opacity(sunOpacity)
            }
            .frame(height: 120)
            
            VStack(spacing: 16) {
                Text("Master your creative journey")
                    .font(AppFonts.title)
                    .foregroundColor(Color.textDark)
                    .multilineTextAlignment(.center)
                    .opacity(textOpacity)
                
                Text("Track progress, celebrate breakthroughs, and grow as a creator")
                    .font(AppFonts.body)
                    .foregroundColor(Color.textDark.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .opacity(textOpacity)
            }
            .padding(.horizontal, 40)
            
            Button("Get Started") {
                onGetStarted()
            }
            .buttonStyle(PrimaryButtonStyle())
            .opacity(buttonOpacity)
            
            Spacer()
        }
        .onAppear {
            // Start with calendar, then morph to sun
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                withAnimation(.easeOut(duration: 0.5)) {
                    calendarOpacity = 0
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    showCalendar = false
                    withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                        sunScale = 1
                        sunOpacity = 1
                    }
                }
            }
            
            withAnimation(.easeIn(duration: 1).delay(0.5)) {
                textOpacity = 1
            }
            
            withAnimation(.easeIn(duration: 0.5).delay(2)) {
                buttonOpacity = 1
            }
        }
    }
}

#Preview {
    OnboardingView()
}
