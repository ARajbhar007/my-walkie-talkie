import Foundation
import FirebaseDatabase
import FirebaseStorage
import Combine

class NetworkManager: ObservableObject {
    private let database = Database.database()
    private let storage = Storage.storage()
    
    @Published var channels: [WalkieTalkieChannel] = []
    @Published var currentChannel: WalkieTalkieChannel?
    @Published var isConnected = false
    
    private var channelListener: DatabaseHandle?
    private var messageListener: DatabaseHandle?
    
    init() {
        setupInitialChannels()
        observeConnectionStatus()
    }
    
    deinit {
        removeListeners()
    }
    
    private func setupInitialChannels() {
        // Create some default channels
        let defaultChannels = [
            WalkieTalkieChannel(id: "general", name: "General", isActive: true),
            WalkieTalkieChannel(id: "friends", name: "Friends", isActive: true),
            WalkieTalkieChannel(id: "family", name: "Family", isActive: true)
        ]
        
        channels = defaultChannels
    }
    
    private func observeConnectionStatus() {
        let connectedRef = Database.database().reference(withPath: ".info/connected")
        connectedRef.observe(.value) { [weak self] snapshot in
            if let connected = snapshot.value as? Bool {
                DispatchQueue.main.async {
                    self?.isConnected = connected
                }
            }
        }
    }
    
    func joinChannel(_ channel: WalkieTalkieChannel) {
        leaveCurrentChannel()
        currentChannel = channel
        
        // Listen for new messages in this channel
        let channelRef = database.reference().child("channels").child(channel.id).child("messages")
        
        messageListener = channelRef.observe(.childAdded) { [weak self] snapshot in
            if let messageData = snapshot.value as? [String: Any],
               let message = WalkieTalkieMessage.from(dictionary: messageData, id: snapshot.key) {
                
                DispatchQueue.main.async {
                    // Don't play our own messages
                    if message.senderId != self?.getCurrentUserId() {
                        self?.downloadAndPlayAudio(from: message.audioURL)
                    }
                }
            }
        }
    }
    
    func leaveCurrentChannel() {
        if let listener = messageListener {
            database.reference().removeObserver(withHandle: listener)
            messageListener = nil
        }
        currentChannel = nil
    }
    
    func sendAudioMessage(from audioURL: URL) {
        guard let channel = currentChannel else { return }
        
        // Upload audio to Firebase Storage
        uploadAudio(audioURL) { [weak self] uploadedURL in
            guard let uploadedURL = uploadedURL,
                  let self = self else { return }
            
            // Create message object
            let message = WalkieTalkieMessage(
                id: UUID().uuidString,
                senderId: self.getCurrentUserId(),
                senderName: self.getCurrentUserName(),
                audioURL: uploadedURL.absoluteString,
                timestamp: Date().timeIntervalSince1970,
                channelId: channel.id
            )
            
            // Save message to Firebase Database
            let messageRef = self.database.reference()
                .child("channels")
                .child(channel.id)
                .child("messages")
                .childByAutoId()
            
            messageRef.setValue(message.toDictionary()) { error, _ in
                if let error = error {
                    print("Failed to send message: \(error)")
                }
            }
        }
    }
    
    private func uploadAudio(_ audioURL: URL, completion: @escaping (URL?) -> Void) {
        let audioRef = storage.reference().child("audio/\(UUID().uuidString).m4a")
        
        audioRef.putFile(from: audioURL, metadata: nil) { _, error in
            if let error = error {
                print("Failed to upload audio: \(error)")
                completion(nil)
                return
            }
            
            audioRef.downloadURL { url, error in
                if let error = error {
                    print("Failed to get download URL: \(error)")
                    completion(nil)
                } else {
                    completion(url)
                }
            }
        }
    }
    
    private func downloadAndPlayAudio(from urlString: String) {
        guard let url = URL(string: urlString) else { return }
        
        let task = URLSession.shared.downloadTask(with: url) { localURL, _, error in
            guard let localURL = localURL, error == nil else {
                print("Failed to download audio: \(error?.localizedDescription ?? "Unknown error")")
                return
            }
            
            DispatchQueue.main.async {
                // Play the downloaded audio
                AudioManager().playAudio(from: localURL)
            }
        }
        
        task.resume()
    }
    
    private func removeListeners() {
        if let listener = channelListener {
            database.reference().removeObserver(withHandle: listener)
        }
        if let listener = messageListener {
            database.reference().removeObserver(withHandle: listener)
        }
    }
    
    private func getCurrentUserId() -> String {
        // In a real app, you'd get this from Firebase Auth or generate a unique ID
        return UIDevice.current.identifierForVendor?.uuidString ?? "anonymous"
    }
    
    private func getCurrentUserName() -> String {
        // In a real app, you'd get this from user preferences or Firebase Auth
        return "User-\(getCurrentUserId().prefix(8))"
    }
}
