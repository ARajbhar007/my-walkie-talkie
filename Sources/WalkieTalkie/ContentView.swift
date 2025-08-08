import SwiftUI

struct ContentView: View {
    @StateObject private var audioManager = AudioManager()
    @StateObject private var networkManager = NetworkManager()
    @State private var currentRecordingURL: URL?
    @State private var showingChannelSheet = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                // Header with connection status
                HeaderView(networkManager: networkManager)
                
                // Current channel display
                CurrentChannelView(
                    channel: networkManager.currentChannel,
                    showingChannelSheet: $showingChannelSheet
                )
                
                Spacer()
                
                // Push-to-Talk Button
                PTTButton(
                    audioManager: audioManager,
                    networkManager: networkManager,
                    currentRecordingURL: $currentRecordingURL
                )
                
                // Status indicators
                StatusIndicators(
                    audioManager: audioManager,
                    networkManager: networkManager
                )
                
                Spacer()
            }
            .padding()
            .navigationTitle("Walkie Talkie")
            .sheet(isPresented: $showingChannelSheet) {
                ChannelSelectionView(networkManager: networkManager)
            }
        }
    }
}

struct HeaderView: View {
    @ObservedObject var networkManager: NetworkManager
    
    var body: some View {
        HStack {
            Image(systemName: networkManager.isConnected ? "wifi" : "wifi.slash")
                .foregroundColor(networkManager.isConnected ? .green : .red)
            
            Text(networkManager.isConnected ? "Connected" : "Disconnected")
                .foregroundColor(networkManager.isConnected ? .green : .red)
                .font(.caption)
            
            Spacer()
        }
        .padding(.horizontal)
    }
}

struct CurrentChannelView: View {
    let channel: WalkieTalkieChannel?
    @Binding var showingChannelSheet: Bool
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Current Channel")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Button(action: { showingChannelSheet = true }) {
                HStack {
                    Image(systemName: "radio")
                        .font(.title2)
                    
                    Text(channel?.name ?? "Select Channel")
                        .font(.title)
                        .fontWeight(.semibold)
                    
                    Image(systemName: "chevron.down")
                        .font(.caption)
                }
                .foregroundColor(channel != nil ? .primary : .secondary)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                )
            }
        }
    }
}

struct PTTButton: View {
    @ObservedObject var audioManager: AudioManager
    @ObservedObject var networkManager: NetworkManager
    @Binding var currentRecordingURL: URL?
    
    var body: some View {
        Button(action: {}) {
            ZStack {
                Circle()
                    .fill(audioManager.isRecording ? Color.red : Color.blue)
                    .frame(width: 200, height: 200)
                    .scaleEffect(audioManager.isRecording ? 1.1 : 1.0)
                
                VStack {
                    Image(systemName: audioManager.isRecording ? "mic.fill" : "mic")
                        .font(.system(size: 40))
                        .foregroundColor(.white)
                    
                    Text(audioManager.isRecording ? "Release to Send" : "Hold to Talk")
                        .font(.caption)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                }
            }
        }
        .disabled(networkManager.currentChannel == nil || !audioManager.hasPermission)
        .scaleEffect(audioManager.isRecording ? 1.05 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: audioManager.isRecording)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !audioManager.isRecording && networkManager.currentChannel != nil {
                        currentRecordingURL = audioManager.startRecording()
                    }
                }
                .onEnded { _ in
                    if audioManager.isRecording {
                        audioManager.stopRecording()
                        
                        // Send the recorded audio
                        if let recordingURL = currentRecordingURL {
                            networkManager.sendAudioMessage(from: recordingURL)
                        }
                        currentRecordingURL = nil
                    }
                }
        )
    }
}

struct StatusIndicators: View {
    @ObservedObject var audioManager: AudioManager
    @ObservedObject var networkManager: NetworkManager
    
    var body: some View {
        HStack(spacing: 30) {
            StatusIndicator(
                icon: "mic.circle",
                label: "Mic",
                isActive: audioManager.hasPermission,
                color: audioManager.hasPermission ? .green : .red
            )
            
            StatusIndicator(
                icon: "speaker.wave.2.circle",
                label: "Speaker",
                isActive: audioManager.isPlaying,
                color: audioManager.isPlaying ? .orange : .gray
            )
            
            StatusIndicator(
                icon: "antenna.radiowaves.left.and.right.circle",
                label: "Channel",
                isActive: networkManager.currentChannel != nil,
                color: networkManager.currentChannel != nil ? .blue : .gray
            )
        }
    }
}

struct StatusIndicator: View {
    let icon: String
    let label: String
    let isActive: Bool
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(label)
                .font(.caption2)
                .foregroundColor(isActive ? color : .secondary)
        }
    }
}

struct ChannelSelectionView: View {
    @ObservedObject var networkManager: NetworkManager
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            List(networkManager.channels) { channel in
                ChannelRow(
                    channel: channel,
                    isSelected: networkManager.currentChannel?.id == channel.id
                ) {
                    networkManager.joinChannel(channel)
                    presentationMode.wrappedValue.dismiss()
                }
            }
            .navigationTitle("Select Channel")
            .navigationBarItems(
                trailing: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
    }
}

struct ChannelRow: View {
    let channel: WalkieTalkieChannel
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack {
                Image(systemName: "radio")
                    .foregroundColor(.blue)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(channel.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("Channel ID: \(channel.id)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundColor(.blue)
                }
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    ContentView()
}
