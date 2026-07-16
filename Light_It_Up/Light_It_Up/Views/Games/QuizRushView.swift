import SwiftUI

struct QuizRushView: View {
    @ObservedObject var vm: QuizRushVM
    @Environment(\.dismiss) var dismiss
    @State private var showResult = false
    @State private var selectedAnswerIndex: Int?
    @State private var isAnswerSubmitted = false
    
    var body: some View {
        ZStack {
            // Background
            spaceBackground
            
            VStack(spacing: 20) {
                // Top Bar with Back Button
                HStack {
                    Button(action: {
                        if vm.isGameActive {
                            vm.endGame()
                        }
                        dismiss()
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Back")
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial)
                        .cornerRadius(8)
                    }
                    
                    Spacer()
                    
                    Text("Score: \(vm.score)")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(colors: [.green, .cyan], startPoint: .leading, endPoint: .trailing)
                        )
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                
                if vm.isLoading {
                    VStack(spacing: 20) {
                        ProgressView()
                            .scaleEffect(1.5)
                            .tint(.cyan)
                        Text("Loading Questions...")
                            .foregroundColor(.secondary)
                    }
                    .frame(maxHeight: .infinity)
                } else if let error = vm.errorMessage {
                    VStack(spacing: 20) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.largeTitle)
                            .foregroundColor(.red)
                        Text(error)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                        Button("Retry") {
                            Task {
                                await vm.startGame()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .frame(maxHeight: .infinity)
                } else if !vm.isGameActive {
                    // Start Screen
                    VStack(spacing: 30) {
                        Image(systemName: "questionmark.circle.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(
                                LinearGradient(colors: [.green, .cyan], startPoint: .leading, endPoint: .trailing)
                            )
                        
                        Text("Quiz Rush")
                            .font(.system(size: 36, weight: .black, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(colors: [.cyan, .purple], startPoint: .leading, endPoint: .trailing)
                            )
                        
                        Text("Answer 10 questions to test your knowledge!")
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        Text("High Score: \(vm.highScore)")
                            .font(.headline)
                            .foregroundColor(.yellow)
                        
                        Button {
                            Task {
                                await vm.startGame()
                            }
                        } label: {
                            Text("Start Quiz")
                                .font(.title2)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(colors: [.green, .cyan], startPoint: .leading, endPoint: .trailing)
                                )
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                    }
                    .frame(maxHeight: .infinity)
                } else if vm.isGameActive && !vm.questions.isEmpty && vm.currentQuestionIndex < vm.questions.count {
                    // Question View
                    VStack(spacing: 16) {
                        // Progress
                        HStack {
                            Text("Question \(vm.currentQuestionIndex + 1)/\(vm.questions.count)")
                                .font(.headline)
                                .foregroundColor(.white.opacity(0.7))
                            
                            Spacer()
                            
                            Text("Score: \(vm.score)")
                                .font(.headline)
                                .foregroundColor(.green)
                        }
                        .padding(.horizontal)
                        
                        ProgressView(value: Double(vm.currentQuestionIndex + 1), total: Double(vm.questions.count))
                            .tint(.cyan)
                            .padding(.horizontal)
                        
                        ScrollView {
                            VStack(alignment: .leading, spacing: 20) {
                                // Question
                                Text(vm.questions[vm.currentQuestionIndex].question)
                                    .font(.title3)
                                    .padding()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color(.secondarySystemBackground))
                                    .cornerRadius(12)
                                
                                // Options
                                VStack(spacing: 12) {
                                    ForEach(0..<vm.questions[vm.currentQuestionIndex].options.count, id: \.self) { index in
                                        Button {
                                            // Submit answer and move to next
                                            selectedAnswerIndex = index
                                            isAnswerSubmitted = true
                                            vm.submitAnswer(selectedIndex: index)
                                            
                                            // Reset for next question after delay
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                                                selectedAnswerIndex = nil
                                                isAnswerSubmitted = false
                                            }
                                        } label: {
                                            HStack {
                                                Text("\(String(UnicodeScalar(65 + index)!)).")
                                                    .font(.headline)
                                                    .foregroundColor(.secondary)
                                                Text(vm.questions[vm.currentQuestionIndex].options[index])
                                                    .font(.body)
                                                Spacer()
                                                if let selected = selectedAnswerIndex {
                                                    if selected == index {
                                                        Image(systemName: selected == vm.questions[vm.currentQuestionIndex].correctAnswerIndex ? "checkmark.circle.fill" : "xmark.circle.fill")
                                                            .foregroundColor(selected == vm.questions[vm.currentQuestionIndex].correctAnswerIndex ? .green : .red)
                                                    }
                                                }
                                            }
                                            .padding()
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .background(
                                                RoundedRectangle(cornerRadius: 8)
                                                    .fill(optionColor(for: index))
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 8)
                                                    .stroke(optionBorderColor(for: index), lineWidth: 2)
                                            )
                                        }
                                        .disabled(isAnswerSubmitted)
                                    }
                                }
                            }
                            .padding()
                        }
                    }
                }
                
                Spacer()
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
        .navigationBarHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .alert("Quiz Complete! 🎉", isPresented: $showResult) {
            Button("Play Again") {
                selectedAnswerIndex = nil
                isAnswerSubmitted = false
                Task {
                    await vm.startGame()
                }
            }
            Button("Home") {
                dismiss()
            }
        } message: {
            Text("Final Score: \(vm.score)/\(vm.questions.count * 10)\nHigh Score: \(vm.highScore)")
        }
        .onChange(of: vm.isGameActive) { newValue in
            if !newValue && vm.questions.count > 0 && !vm.questions.isEmpty && vm.currentQuestionIndex >= vm.questions.count {
                showResult = true
            }
        }
        .onChange(of: vm.currentQuestionIndex) { _ in
            // Reset selection when question changes
            selectedAnswerIndex = nil
            isAnswerSubmitted = false
        }
    }
    
    // MARK: - Background
    var spaceBackground: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.03, green: 0.03, blue: 0.15),
                    Color(red: 0.06, green: 0.02, blue: 0.20),
                    Color(red: 0.01, green: 0.08, blue: 0.18)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(Color(red: 0.0, green: 0.4, blue: 1.0).opacity(0.18))
                .frame(width: 360, height: 360)
                .blur(radius: 90)
                .offset(x: -120, y: -200)
            Circle()
                .fill(Color.purple.opacity(0.14))
                .frame(width: 280, height: 280)
                .blur(radius: 70)
                .offset(x: 130, y: 260)
        }
        .ignoresSafeArea()
    }
    
    private func optionColor(for index: Int) -> Color {
        guard vm.isGameActive, vm.currentQuestionIndex < vm.questions.count else {
            return Color(.secondarySystemBackground)
        }
        
        guard let selected = selectedAnswerIndex else {
            return Color(.secondarySystemBackground)
        }
        
        let isCorrect = index == vm.questions[vm.currentQuestionIndex].correctAnswerIndex
        
        if index == selected {
            return isCorrect ? .green.opacity(0.3) : .red.opacity(0.3)
        }
        if isCorrect && isAnswerSubmitted {
            return .green.opacity(0.2)
        }
        return Color(.secondarySystemBackground)
    }
    
    private func optionBorderColor(for index: Int) -> Color {
        guard vm.isGameActive, vm.currentQuestionIndex < vm.questions.count else {
            return .clear
        }
        
        guard let selected = selectedAnswerIndex else {
            return .clear
        }
        
        let isCorrect = index == vm.questions[vm.currentQuestionIndex].correctAnswerIndex
        
        if index == selected {
            return isCorrect ? .green : .red
        }
        if isCorrect && isAnswerSubmitted {
            return .green
        }
        return .clear
    }
}
