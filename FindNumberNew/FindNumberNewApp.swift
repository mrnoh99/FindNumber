//
//  FindingNumberApp.swift
//  FindingNumber
//
//  Created by Jai Sung NOH on 5/28/25.
//

import SwiftUI
import AVFoundation


@main
struct FindingNumberApp: App {
    init () {
       

        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try audioSession.setActive(true)
        } catch {
            print("Failed to set audio session category.")
        }

      }
      
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
