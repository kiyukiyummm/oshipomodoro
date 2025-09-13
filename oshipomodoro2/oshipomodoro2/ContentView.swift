//
//  ContentView.swift
//  oshipobo
//
//  Created by 木村美有紀 on 2025/09/03.
//

import SwiftUI
import UIKit
import PhotosUI

struct ContentView: View {
    @State private var totalTime: Int = 25 * 60   // 総時間（25分 = 1500秒）
    @State private var remainingTime: Int = 25 * 60   // 残り時間
    @State private var workMinutes = 25 {
        didSet {
            totalTime = workMinutes * 60
            remainingTime = workMinutes * 60
        }
    }
    @State private var breakMinutes = 5
    @State private var timer: Timer? = nil
    @State private var isRunning = false
    @State private var isPickerPresented = false
    @State var selectedImage: UIImage? = nil
    @State private var isWorkTime = true
    @State private var selectedItem: PhotosPickerItem? = nil
//    @State private var selectedImage: NSImage? = nil
    
    var progress: Double {
        1 - Double(remainingTime) / Double(totalTime)
    }
    
    private func timeString(from seconds: Int) -> String {
        let minutes = seconds / 60
        let seconds = seconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // 背景画像
                if let image = selectedImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()
                        .opacity(0.3) // 透明度で主張を抑える
                        .blur(radius: 2) // ぼかしでUIを見やすく
                }
                VStack {
                    VStack(spacing: 30) {
                        Text("推しぽぼ")
                            .font(.title)
                            .fontWeight(.black)
                        
                        // 作業時間と休憩時間の設定
                        VStack {
                            VStack {
                                Text("Work")
                                    .font(.title2)
                                HStack(spacing: 30) {
                                    Button(action: {
                                        if workMinutes > 1 { workMinutes -= 1 }
                                    }) {
                                        Image(systemName: "minus.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(workMinutes > 0 ? Color.gray : Color.gray)
                                    }
                                    Text("\(workMinutes) min")
                                        .font(.title2)
                                        .frame(minWidth: 60)
                                    Button(action: {
                                        if workMinutes < 60 { workMinutes += 1 }
                                    }) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(Color.gray)
                                    }
                                }
                            }
                            VStack {
                                Text("Break")
                                    .font(.title2)
                                HStack(spacing: 30) {
                                    Button(action: {
                                        if breakMinutes > 1 { breakMinutes -= 1 }
                                    }) {
                                        Image(systemName: "minus.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(Color.gray)
                                    }
                                    Text("\(breakMinutes) min")
                                        .font(.title2)
                                        .frame(minWidth: 60)
                                    Button(action: {
                                        if breakMinutes < 30 { breakMinutes += 1 }
                                    }) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(Color.gray)
                                    }
                                }
                            }
                        }
                        
                        ZStack {
                            Circle()
                                .stroke(Color.gray.opacity(0.2), lineWidth: 12)
                            Circle()
                                .trim(from: 0, to: progress)
                                .stroke(isWorkTime ? Color.cyan : Color.pink, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                                .animation(.linear(duration: 0.5), value: progress)
                            Text(timeString(from: remainingTime))
                                .font(.largeTitle)
                                .bold()
                        }
                        .frame(width: 300, height: 300)
                        
                        HStack {
                            Button("Start") {
                                if !isRunning {
                                    isRunning = true
                                    timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                                        if remainingTime > 0 {
                                            remainingTime -= 1
                                        } else {
                                            if isWorkTime {
                                                // Workタイマー終了→Breakタイマー開始
                                                isWorkTime = false
                                                totalTime = breakMinutes * 60
                                                remainingTime = breakMinutes * 60
                                            } else {
                                                // Breakタイマー終了→停止
                                                timer?.invalidate()
                                                timer = nil
                                                isRunning = false
                                                isWorkTime = true // 次回はworkから
                                                totalTime = workMinutes * 60
                                                remainingTime = workMinutes * 60
                                            }
                                        }
                                    }
                                }
                            }
                            .padding()
                            .background(isRunning ? Color.gray : Color.orange)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                            .disabled(isRunning)
                            
                            Button("Stop") {
                                timer?.invalidate()
                                timer = nil
                                isRunning = false
                            }
                            .padding()
                            .background(Color.gray)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                            
                            Button("Reset") {
                                timer?.invalidate()
                                timer = nil
                                isRunning = false
                                remainingTime = totalTime
                            }
                            .padding()
                            .background(Color.gray)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                    }
                    .navigationBarItems(
                        trailing:
                            PhotosPicker(
                            selection: $selectedItem,
                            matching: .images,
                            photoLibrary: .shared()
                            ) {
                            Image(systemName: "photo.circle.fill")
                                .font(.system(size: 35))
                                .frame(width: 48, height: 48)
                                .foregroundColor(.white)
                                .background(.cyan)
                                .cornerRadius(100)
                            })
                            .onChange(of: selectedItem) {
                                if let newItem = selectedItem {
                                    Task {
                                        if let data = try? await newItem.loadTransferable(type: Data.self),
                                            let uiImage = UIImage(data: data) {
                                                selectedImage = uiImage
                                        }
                                    }
                                }
                            }
                }
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
