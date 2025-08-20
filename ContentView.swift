//
//  ContentView.swift
//  GymApp
//
//  Created by Axel Rafael Alcocer Lizardi on 15/08/25.
//

/*
import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello, world!")
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
*/



import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var path = NavigationPath()   // ← aquí vive el stack path

    var body: some View {
        NavigationStack(path: $path) {
            RoutineEditorView { routine in
                // Al continuar, “pushea” la rutina al stack
                path.append(routine)
            }
            .task { try? await NotificationService.requestAuthorization() }
            .navigationTitle("Nueva rutina")
            // Declaras un destino para el tipo Routine
            .navigationDestination(for: Routine.self) { routine in
                TimerScreen(routine: routine) // puedes pasar blockIndex si quieres
            }
        }
    }
}

