//
//  ContentView.swift
//  GlassTimer
//
//  Created by Sentinel on 1/4/26.
//

/* This is the UI you see on screen written using SwiftUI */

import SwiftUI

struct ContentView: View {
    @StateObject fileprivate var viewModel = GlassTimerViewModel()
    var body: some View {
        ZStack {
            ColorBackground()
            VStack(spacing: 50) {
                Text(viewModel.isFocusMode ? "Focus" : "Rest")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                CircularProgressView()
                focusDots()
                Button(viewModel.isRunning ? "STOP" : "START") {
                    if viewModel.isRunning {
                        viewModel.stopTimer()
                    } else {
                        viewModel.startTimer()
                    }
                }.buttonStyle(.glass)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.white.opacity(0.9))
                    
            }
            .padding()
        }
        .environmentObject(viewModel) //Injecting viewmodel as environmentObject
    }
}

struct ColorBackground: View {
    @EnvironmentObject var viewModel: GlassTimerViewModel
    
    var body: some View {
        withAnimation(.easeInOut) {
            LinearGradient(gradient: Gradient(colors: viewModel.isFocusMode ? [.blue, .purple] : [.green, .teal]), startPoint: .top, endPoint: .bottom)
        }
    }
}

struct CircularProgressView: View {
    @EnvironmentObject var viewModel: GlassTimerViewModel //Use the environment object injected to environment by ContentView

    var body: some View {
        ZStack {
                // Glass disc
            Circle()
                .fill(.ultraThinMaterial)
                .frame(width: 800, height: 300)
                .shadow(color: .black, radius: 25, x: 0, y: 10) //Drop shadow to get lifted effect
                .overlay {
                    Circle() //white kind deep effect
                        .stroke(Color.white.opacity(0.3), lineWidth: 5)
                }
                //Progress bar
            Circle()
                .trim(from: 0, to: viewModel.progress)
                .stroke(Color.white, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                .frame(width: 700, height: 275)
                .rotationEffect(.degrees(-90)) // if i dont do this the progress starts happening for 3 o clock
            Text(viewModel.timeString())
                .font(.largeTitle)
                .foregroundStyle(.white)
                .fontWeight(.thin)
        }
    }
}

struct focusDots: View {
    @EnvironmentObject var viewModel: GlassTimerViewModel
    
    var body: some View {
        HStack {
            ForEach(1...viewModel.totalCycle, id:\.self) { index in
                Circle()
                    .fill(index <= viewModel.currentCycle ? .white : .white.opacity(0.3))
                    .frame(width: 10, height: 10)
                    .shadow(radius: 5)
            }
        }
    }
}

#Preview {
    ContentView()
}
