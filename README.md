# Walkie Talkie iOS App

A simple iOS walkie-talkie application that allows real-time voice communication through channels using Firebase as the backend.

## Features

- 🎙️ **Push-to-Talk**: Hold the button to record, release to send
- 📻 **Multiple Channels**: Switch between different communication channels
- 🔄 **Real-time**: Instant voice message delivery and playback
- 🌐 **Cross-Platform**: Connect with friends from anywhere with internet
- 🎚️ **Audio Controls**: Automatic audio session management
- 🔒 **Privacy**: Microphone permission handling

## Screenshots

```
┌─────────────────────┐
│   Walkie Talkie     │
│ ┌─────────────────┐ │
│ │ 🌐 Connected    │ │
│ └─────────────────┘ │
│                     │
│   Current Channel   │
│ ┌─────────────────┐ │
│ │ 📻 General   ⌄  │ │
│ └─────────────────┘ │
│                     │
│        ┌───┐        │
│        │🎤 │        │
│        │ ● │        │
│        └───┘        │
│    Hold to Talk     │
│                     │
│ 🎤   🔊   📡        │
│Mic Speaker Channel  │
└─────────────────────┘
```

## Technical Architecture

### Components

1. **AudioManager**: Handles audio recording and playback using AVFoundation
2. **NetworkManager**: Manages Firebase integration for real-time communication
3. **Models**: Data structures for channels and messages
4. **ContentView**: SwiftUI interface with Push-to-Talk functionality

### Backend

- **Firebase Realtime Database**: For real-time message synchronization
- **Firebase Storage**: For audio file storage and delivery
- **Audio Format**: M4A (AAC) for optimal quality and compression

## Setup Instructions

### Prerequisites

- Xcode 15.0 or later
- iOS 16.0 or later
- Apple Developer Account (for device testing)
- Firebase Account

### Firebase Setup

1. **Create Firebase Project**
   ```
   - Go to https://firebase.google.com/
   - Click "Create a project"
   - Enter project name: "walkie-talkie-app"
   - Disable Google Analytics (optional)
   ```

2. **Add iOS App to Firebase**
   ```
   - Click "Add app" → iOS
   - Bundle ID: com.yourcompany.walkietalkie
   - App nickname: Walkie Talkie
   - Download GoogleService-Info.plist
   ```

3. **Enable Firebase Services**
   ```
   - Realtime Database: Go to "Database" → Create database → Start in test mode
   - Storage: Go to "Storage" → Get started → Start in test mode
   ```

4. **Replace Configuration**
   ```
   Replace Sources/WalkieTalkie/GoogleService-Info.plist with your downloaded file
   ```

### iOS Project Setup

1. **Open in Xcode**
   ```bash
   cd WalkieTalkie
   open Package.swift
   ```

2. **Create New iOS App Project** (Alternative method)
   ```
   - Open Xcode
   - File → New → Project
   - iOS → App
   - Product Name: WalkieTalkie
   - Bundle Identifier: com.yourcompany.walkietalkie
   - Language: Swift
   - Interface: SwiftUI
   ```

3. **Add Firebase Dependencies**
   ```
   - File → Add Package Dependencies
   - Enter: https://github.com/firebase/firebase-ios-sdk
   - Add FirebaseDatabase and FirebaseStorage
   ```

4. **Copy Source Files**
   ```
   Copy all Swift files from Sources/WalkieTalkie/ to your Xcode project
   ```

5. **Add GoogleService-Info.plist**
   ```
   Drag your GoogleService-Info.plist into the Xcode project
   Make sure "Add to target" is checked
   ```

6. **Configure Info.plist**
   ```
   Add microphone usage description and other settings from Info.plist
   ```

### Database Security Rules

Update Firebase Realtime Database rules:

```json
{
  "rules": {
    "channels": {
      "$channelId": {
        "messages": {
          ".read": true,
          ".write": true,
          "$messageId": {
            ".validate": "newData.hasChildren(['senderId', 'senderName', 'audioURL', 'timestamp', 'channelId'])"
          }
        }
      }
    }
  }
}
```

Update Firebase Storage rules:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /audio/{audioId} {
      allow read, write: if request.auth == null; // For testing - make more restrictive in production
    }
  }
}
```

## Usage

1. **Launch App**: Open the app on your iOS device
2. **Grant Permissions**: Allow microphone access when prompted
3. **Select Channel**: Tap "Select Channel" and choose a channel
4. **Start Talking**: 
   - Hold the blue button to record
   - Speak your message
   - Release to send
5. **Listen**: Incoming messages will play automatically

## Channel System

Default channels:
- **General**: Public channel for all users
- **Friends**: For friend groups
- **Family**: For family communications

You can modify the channels in `NetworkManager.swift`:

```swift
private func setupInitialChannels() {
    let defaultChannels = [
        WalkieTalkieChannel(id: "general", name: "General", isActive: true),
        WalkieTalkieChannel(id: "friends", name: "Friends", isActive: true),
        WalkieTalkieChannel(id: "family", name: "Family", isActive: true),
        WalkieTalkieChannel(id: "work", name: "Work", isActive: true) // Add custom channels
    ]
    channels = defaultChannels
}
```

## Deployment

### TestFlight Distribution

1. **Archive the App**
   ```
   - Product → Archive in Xcode
   - Upload to App Store Connect
   ```

2. **TestFlight Setup**
   ```
   - Add testers in App Store Connect
   - Share the TestFlight link with friends
   ```

### App Store Release

1. **Complete App Store Information**
2. **Submit for Review**
3. **Release to Public**

## Troubleshooting

### Common Issues

1. **Microphone Permission Denied**
   ```
   - Go to Settings → Privacy → Microphone
   - Enable permission for Walkie Talkie app
   ```

2. **Firebase Connection Issues**
   ```
   - Verify GoogleService-Info.plist is properly added
   - Check internet connection
   - Ensure Firebase project is active
   ```

3. **Audio Not Playing**
   ```
   - Check device volume
   - Ensure app has microphone permissions
   - Try switching channels
   ```

### Debug Mode

Add debug logging by modifying the print statements in:
- `AudioManager.swift`
- `NetworkManager.swift`

## Customization

### Adding New Features

1. **User Authentication**: Add Firebase Auth for user accounts
2. **Private Channels**: Implement channel passwords or invitations
3. **Message History**: Store and display recent messages
4. **Push Notifications**: Notify users of new messages when app is backgrounded
5. **Voice Effects**: Add audio filters and effects

### UI Customization

Modify `ContentView.swift` to:
- Change button colors and sizes
- Add custom animations
- Implement dark mode support
- Add channel icons

## Performance Optimization

- Audio files are compressed using AAC format
- Messages are streamed in real-time
- Old messages are automatically cleaned up (implement TTL)
- Audio sessions are properly managed

## Security Considerations

For production deployment:

1. **Update Firebase Rules**: Implement proper authentication
2. **API Keys**: Secure your Firebase configuration
3. **Audio Validation**: Validate audio file sizes and formats
4. **Rate Limiting**: Implement message rate limiting
5. **Content Moderation**: Add audio content filtering

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test on physical iOS device
5. Submit a pull request

## License

This project is open source and available under the MIT License.

## Support

For issues and questions:
1. Check the troubleshooting section
2. Review Firebase console for errors
3. Test on a physical device (not simulator for audio features)

---

**Happy Talking! 🎙️📻**
