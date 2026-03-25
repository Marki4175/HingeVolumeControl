import SwiftUI
import Combine

struct ContentView: View {
    // This creates an instance of our engine and links it to the UI
    @StateObject private var monitor = HingeMonitor()
    
    var body: some View {
        VStack(spacing: 20) {
            Text("MacBook Hinge Controller")
                .font(.title)
                .fontWeight(.bold)
            
            // Display the current stats
            VStack(spacing: 10) {
                Text("Current Angle: \(monitor.currentAngle)°")
                    .font(.title2)
                
                Text("Target Volume: \(monitor.currentVolume)%")
                    .font(.title2)
                    .foregroundColor(.blue)
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(10)
            
            // Start/Stop Button
            Button(action: {
                if monitor.isRunning {
                    monitor.stop()
                } else {
                    monitor.start()
                }
            }) {
                Text(monitor.isRunning ? "Stop Listening" : "Start Listening")
                    .font(.headline)
                    .padding()
                    .frame(width: 200)
                    .background(monitor.isRunning ? Color.red : Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .buttonStyle(PlainButtonStyle()) // Removes default Mac button styling
        }
        .padding(40)
        .frame(width: 400, height: 300)
    }
}
