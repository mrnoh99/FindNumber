//
//  ContentView.swift
//  FindingNumber
//
//  Created by Jai Sung NOH on 5/28/25.
//

import SwiftUI
import AVFoundation
import CoreText

#if os(iOS)
import UIKit

extension UIDevice {
    static var idiom: UIUserInterfaceIdiom {
        UIDevice.current.userInterfaceIdiom
    }
}
#endif

final class BackgroundMusicManager {
    static let shared = BackgroundMusicManager()
    private var player: AVAudioPlayer?

    func playBackgroundMusic(track: String) {
        guard let url = Bundle.main.url(forResource: track, withExtension: "mp3") else {
            print("Resource not found: \(track).mp3")
            return
        }
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.numberOfLoops = -1 // 무한 반복
            player?.volume = 0.04   // 볼륨 조절 (0.0 ~ 1.0)
            player?.play()
        } catch {
            print("Fail to initialize player", error)
        }
    }
    
  
    func stopBackgroundMusic() {
        player?.stop()
    }
}



class AudioPlayerDelegate: NSObject, AVAudioPlayerDelegate, ObservableObject {
    @Published var isPlayingAudio = false
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        isPlayingAudio = false
    }
    
    final class BackgroundMusicManager {
        static let shared = BackgroundMusicManager()
        private var player: AVAudioPlayer?

        func playBackgroundMusic(track: String) {
            guard let url = Bundle.main.url(forResource: track, withExtension: "mp3") else {
                print("Resource not found: \(track).mp3")
                return
            }
            do {
                player = try AVAudioPlayer(contentsOf: url)
                player?.numberOfLoops = -1 // 무한 반복
                player?.volume = 0.04   // 볼륨 조절 (0.0 ~ 1.0)
                player?.play()
            } catch {
                print("Fail to initialize player", error)
            }
        }
        
      
        func stopBackgroundMusic() {
            player?.stop()
        }
    }

    
    
}

struct ContentView: View {
    let allNumbers = Array(0...10)
    @State private var currentQuestion: Int = 0
    @State private var previousQuestion: Int? = nil
    @State private var options: [Int] = []
    @State private var showResult = false
    @State private var isCorrect = false
    @State private var selectedNumber: Int?
    @State private var score = 0
    @State private var trigger: Bool = false
    @StateObject private var audioDelegate = AudioPlayerDelegate()
    @State private var player: AVAudioPlayer?
    
    var body: some View {
        VStack {
          /*  if !showResult {
                Text("듣고 맞는 숫자를 고르세요!")
                    .font(.title2)
                    .padding()
            }
            */
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                ForEach(options, id: \.self) { number in
                    Button(action: {
                        trigger.toggle()
                        checkAnswer(selected: number)
                    }) {
                        Image(systemName: "\(number).circle")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                        
                        
#if  os(iOS)
                        
                            .frame(width:   UIDevice.idiom == .phone ? 150 : 300 , height: UIDevice.idiom == .phone ? 150 : 300)
#elseif os(macOS)
                            .frame(width: 300, height: 300)
#endif
                        
                            .foregroundColor(selectedNumber == number ? .blue : .primary)
                            .scaleEffect(selectedNumber == number ? 1.2 : 1.0)
                            .animation(.easeInOut, value: selectedNumber == number)
                    }
                    .disabled(audioDelegate.isPlayingAudio || showResult)
                    .sensoryFeedback(.impact(weight: .medium), trigger: trigger)
                }
            }
            .padding()
        }
        .disabled(audioDelegate.isPlayingAudio)
        .onAppear {
            loadNewQuestion()
            
        }
        .onAppear {
                BackgroundMusicManager.shared.playBackgroundMusic(track: "WaltzForYou") // 파일명만!
            }
            .onDisappear {
                BackgroundMusicManager.shared.stopBackgroundMusic()
            }
        .fullScreenCover(isPresented: $showResult, onDismiss: {
            loadNewQuestion()
        }) {
            ResultView(isCorrect: isCorrect, score: score) {
                showResult = false
            } .disabled(audioDelegate.isPlayingAudio)
        }
    }
    
   /* func loadNewQuestion() {
        var newQuestion: Int
        repeat {
            newQuestion = allNumbers.randomElement()!
        } while newQuestion == previousQuestion && allNumbers.count > 1
        previousQuestion = currentQuestion
        currentQuestion = newQuestion
        
        var newOptions = [currentQuestion]
        while newOptions.count < 4 {
            let random = allNumbers.randomElement()!
            if !newOptions.contains(random) {
                newOptions.append(random)
            }
        }
        options = newOptions.shuffled()
        selectedNumber = nil
        // 질문 음성 재생
        playSound(named: "\(currentQuestion)")
    }
    */
    
    func loadNewQuestion() {
        previousQuestion = currentQuestion // 현재 질문을 이전 질문으로 저장
        var newQuestion: Int
        repeat {
            newQuestion = allNumbers.randomElement()!
        } while newQuestion == previousQuestion && allNumbers.count > 1
        currentQuestion = newQuestion // 새로운 질문으로 업데이트
        
        var newOptions = [currentQuestion]
        while newOptions.count < 4 {
            let random = allNumbers.randomElement()!
            if !newOptions.contains(random) {
                newOptions.append(random)
            }
        }
        options = newOptions.shuffled()
        selectedNumber = nil
        playSound(named: "\(currentQuestion)")
    }

    
    func checkAnswer(selected: Int) {
        selectedNumber = selected
        isCorrect = (selected == currentQuestion)
        if isCorrect {
            score += 10
            playSound(named: "correctAnswer")
        } else {
            score = max(0, score - 5)
            playSound(named: "wrongAnswer")
        }
        withAnimation {
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            showResult = true
                        }
            
           
        }
    }
    
    func playSound(named: String) {
        guard let url = Bundle.main.url(forResource: named, withExtension: "mp3") else {
            print("\(named).mp3 파일을 찾을 수 없음")
            return
        }
        do {
            let newPlayer = try AVAudioPlayer(contentsOf: url)
            newPlayer.delegate = audioDelegate
            newPlayer.play()
            audioDelegate.isPlayingAudio = true
            self.player = newPlayer
        } catch {
            print("음성 재생 오류: \(error.localizedDescription)")
            audioDelegate.isPlayingAudio = false
        }
    }
}


struct ResultView: View {
    let isCorrect: Bool
    let score: Int
    let onNext: () -> Void
    @State private var trigger: Bool = false
    
    var body: some View {
        VStack(spacing: 32) {
            Image(isCorrect ? "correctAnswer" : "wrongAnswer")
        //    Text(isCorrect ? "정답입니다! 🎉" : "틀렸어요! 😢")
                .resizable()
                .scaledToFit()
            
            #if os(iOS)
                .frame(width:   UIDevice.idiom == .phone ? 250 : 400 , height: UIDevice.idiom == .phone ? 250 : 400)
            #elseif os(macOS)
                .frame(width:  400 , height: 400)
            #endif
                .cornerRadius(20)
            
            
            Button(action: {
                trigger.toggle()
                onNext()
            }) {
                Image("blueButton")
                    .resizable()
                #if os(iOS)
                    .frame(width:   UIDevice.idiom == .phone ? 100 : 200 , height: UIDevice.idiom == .phone ? 100 : 200)
            #elseif os(macOS)
                    .frame(width:  400 , height: 400)
            #endif
                  
            }
            .sensoryFeedback(.impact(weight: .medium), trigger: trigger)
        }
        
        .padding(40)
    }
}

#Preview {
    ContentView()
}
