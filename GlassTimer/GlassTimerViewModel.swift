//
//  GlassTimerViewModel.swift
//  GlassTimer
//
//  Created by Sentinel on 1/4/26.
//

/* The ViewModel takes care of all the logic. All timer related update happens here and is free from UI */
import Combine
import Foundation
import SwiftUI
import AudioToolbox

enum Constants {
    static let focusDuration = 1.0
    static let restDuration = 1.0
}

class GlassTimerViewModel: ObservableObject {
    // Constants
    let totalFocusTime = Constants.focusDuration * 60   //Convert to seconds
    let totalRestTime = Constants.restDuration * 60 // Convert to seconds
    let totalCycle = 4
    // Variables
    var timer: Timer?
    @Published var currentCycle = 1
    @Published var isFocusMode = true
    @Published var timeRemaining: TimeInterval
    @Published var totalTimeForCurrentCycle: TimeInterval
    @Published var isRunning = false
    
    init() {
        timeRemaining = Constants.focusDuration * 60
        totalTimeForCurrentCycle = Constants.focusDuration * 60
    }
    
        //Computed property
    var progress: Double {
        timeRemaining/totalTimeForCurrentCycle
    }
    
    /* Start the timer and deduct from time remaining every second until time remaining is 0 after which you will switch mode to rest */
    func startTimer() {
        isRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in    //SCHEDULE timer on run loop unlike timer = Timer(timeInterval: 1.0, repeats: true, block: { ... }) that creates it in memory
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.switchMode()
            }
        }
    }
    
    //Stop Running and invalidate timer
    func stopTimer() {
        isRunning = false
        timer?.invalidate()
    }
    
    //Method to get time in minutes and seconds to display inside ring
    func timeString() -> String {
        let minutes = Int(timeRemaining) / 60
        let seconds = Int(timeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    ///Private methods
    private func switchMode() {
        stopTimer()
        playSound()
        //Switching to rest mode so increase count of current cycle and reset timeRemaining and totalTime to reflect rest
        if isFocusMode {
            isFocusMode = false
            timeRemaining = totalRestTime
            totalTimeForCurrentCycle = totalRestTime
                //Start timer again without having to press Start
            startTimer()
        } else {
            //Switching to focus
            currentCycle += 1   //Increment to denote a cycle completion
            isFocusMode = true
            timeRemaining = totalFocusTime
            totalTimeForCurrentCycle = totalFocusTime
            //If we have completed 4 cycles start all over again
            if currentCycle > totalCycle {
                currentCycle = 1
            } else {
                //Start timer again without having to press Start only if it is not first cycle
                startTimer()
            }
        }
    }
    
    private func playSound() {
        AudioServicesPlaySystemSound(1000)
    }
}
