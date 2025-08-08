import Foundation

struct WalkieTalkieChannel: Identifiable, Hashable {
    let id: String
    let name: String
    var isActive: Bool
    var participantCount: Int = 0
    
    init(id: String, name: String, isActive: Bool = false) {
        self.id = id
        self.name = name
        self.isActive = isActive
    }
}

struct WalkieTalkieMessage: Identifiable {
    let id: String
    let senderId: String
    let senderName: String
    let audioURL: String
    let timestamp: TimeInterval
    let channelId: String
    
    var date: Date {
        Date(timeIntervalSince1970: timestamp)
    }
    
    func toDictionary() -> [String: Any] {
        return [
            "senderId": senderId,
            "senderName": senderName,
            "audioURL": audioURL,
            "timestamp": timestamp,
            "channelId": channelId
        ]
    }
    
    static func from(dictionary: [String: Any], id: String) -> WalkieTalkieMessage? {
        guard let senderId = dictionary["senderId"] as? String,
              let senderName = dictionary["senderName"] as? String,
              let audioURL = dictionary["audioURL"] as? String,
              let timestamp = dictionary["timestamp"] as? TimeInterval,
              let channelId = dictionary["channelId"] as? String else {
            return nil
        }
        
        return WalkieTalkieMessage(
            id: id,
            senderId: senderId,
            senderName: senderName,
            audioURL: audioURL,
            timestamp: timestamp,
            channelId: channelId
        )
    }
}
