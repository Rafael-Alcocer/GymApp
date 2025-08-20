//
//  Untitled.swift
//  GymApp
//
//  Created by Axel Rafael Alcocer Lizardi on 15/08/25.
//

import SwiftUI

struct TimerScreen: View {
    @StateObject private var vm: TimerScreenVM

    init(routine: Routine, blockIndex: Int = 0) {
        _vm = StateObject(wrappedValue: TimerScreenVM(routine: routine, blockIndex: blockIndex))
    }

    var body: some View {
        VStack(spacing: 0) {
            // HEADER
            HeaderView(
                title: vm.headerTitle,
                currentExcerciseName: vm.currentBlock.title,
                bigTime: vm.bigTime,
                sub: "\(vm.subLabel) · \(vm.roundText)",
                isRunning: vm.isRunning,
                onToggle: vm.toggle
            )

            // LISTA DE TARJETAS
            ScrollView {
                LazyVStack(spacing: 12) {
                    InfoCard(title: "Work",
                             value: timeString(vm.workDurationPerRound),
                             color: Color.green.opacity(0.15),
                             icon: "figure.run")

                    InfoCard(title: "Rest",
                             value: timeString(vm.restDurationPerRound),
                             color: Color.red.opacity(0.15),
                             icon: "pause.circle")

                    InfoCard(title: "Exercises",
                             value: "\(vm.exercisesCount)",
                             color: Color.gray.opacity(0.15),
                             icon: "list.number")

                    InfoCard(title: "Rounds",
                             value: "\(vm.roundsCount)×",
                             color: Color.blue.opacity(0.15),
                             icon: "repeat")

                    InfoCard(title: "Round Reset",
                             value: timeString(vm.roundReset),
                             color: Color.yellow.opacity(0.18),
                             icon: "clock.arrow.2.circlepath")
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
        }
        // 👇 Oculta la barra en esta pantalla para alinear el header al notch
        .toolbar(.hidden, for: .navigationBar)
        .toolbarBackground(.hidden, for: .navigationBar)
        .onAppear { vm.start() }
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground))
    }

    private func timeString(_ seconds: TimeInterval) -> String {
        let s = Int(seconds)
        return String(format: "%02d:%02d", s/60, s%60)
    }
}

// MARK: - Header

private struct HeaderView: View {
    let title: String
    let currentExcerciseName: String
    let bigTime: String
    let sub: String
    let isRunning: Bool
    var onToggle: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: [Color(red: 1.0, green: 0.35, blue: 0.45),
                         Color(red: 1.0, green: 0.55, blue: 0.25)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .frame(maxWidth: .infinity)
            .frame(height: 300) // un poco más alto para “aire”
            .ignoresSafeArea(edges: .top)

            VStack(spacing: 12) {
                Text(title)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.95))
                
                Text(currentExcerciseName)
                    .font(.headline)                     // ajusta a tu gusto
                    .foregroundStyle(.white.opacity(0.95))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)             // por si el nombre es largo
                    .multilineTextAlignment(.center)
                    .font(.headline.bold())
                
                Text(bigTime)
                    .font(.system(size: 72, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.white)

                Text(sub)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(.top, 24)
            
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
        // Botón flotante acoplado al borde inferior del header
        .overlay(alignment: .bottom) {
            Button(action: onToggle) {
                Image(systemName: isRunning ? "pause.fill" : "play.fill")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(.pink)
                    .frame(width: 88, height: 88)
                    .background(.white)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.25), radius: 10, x: 0, y: 6)
                    .accessibilityLabel(isRunning ? "Pausar" : "Iniciar")
            }
            .padding(.bottom, -30) // cuelga un poco hacia la lista
        }
        // Reserva espacio para que el botón no tape el contenido
        .padding(.bottom, 60)
    }
}

// MARK: - Card

private struct InfoCard: View {
    let title: String
    let value: String
    let color: Color
    let icon: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .imageScale(.large)
                .frame(width: 28, alignment: .center)

            Text(title)
                .font(.body.weight(.semibold))

            Spacer()

            Text(value)
                .font(.body.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, minHeight: 56)
        .background(color)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
