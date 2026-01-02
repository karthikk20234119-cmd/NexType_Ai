# NexType AI Keyboard - Architecture Plan

## Overview
NexType is a revolutionary AI-powered keyboard demonstration app showcasing voice recognition with auto-stop detection, automatic grammar correction, intelligent message replies, blockchain privacy, and multilingual support (Tamil-English). This is a **DEMO APPLICATION** that simulates keyboard functionality within a Flutter app (not an actual system keyboard).

## Technical Constraints & Scope
⚠️ **IMPORTANT LIMITATIONS:**
1. **Cannot create actual system keyboard** - Flutter cannot build InputMethodService (Android) or UIInputViewController (iOS) keyboards
2. **Simulation Only** - This app will demonstrate keyboard features in a contained environment
3. **API Integration** - Will simulate Deepgram/Groq API calls with mock responses
4. **Blockchain** - Will demonstrate blockchain concepts with mock implementations
5. **No Local Storage by Default** - All data stored in memory for demo purposes

## Core Features Implementation

### 1. Voice Auto-Stop (5-7 Second Silence Detection)
- **Simulated Voice Recording**: Use `speech_to_text` package for voice recognition
- **Silence Detection**: Monitor audio levels using `sound_stream` package
- **Auto-Stop Timer**: Configurable 5-7 second countdown (3-15s range)
- **Visual Feedback**: Countdown animation with cancel button
- **Mock Transcription**: Simulate Deepgram API response with realistic delays

### 2. Automatic Grammar Correction on Period
- **Text Monitoring**: Detect period (.) insertion in text field
- **Sentence Extraction**: Parse completed sentence before period
- **Mock AI Correction**: Simulate Groq API with correction modes (Conservative/Balanced/Aggressive)
- **Smooth Replacement**: Animate text replacement with highlight
- **Undo Feature**: 3-second undo button with state management

### 3. One-Click Intelligent Message Reply
- **Context Analysis**: Parse incoming message and conversation history
- **Mock Reply Generation**: Generate 2-3 contextually appropriate replies
- **App Detection**: Simulate WhatsApp/Gmail/LinkedIn context awareness
- **Quick Selection**: Tap-to-insert functionality

### 4. AI Text Enhancement Engine
- **Tone Adjustment**: Professional, Casual, Concise, Elaborate, Empathetic, Assertive
- **Transformations**: Translate, Simplify, Formalize, Rephrase, Summarize, Expand
- **Quick Actions**: Bottom sheet with enhancement options
- **Real-time Processing**: Simulate AI processing with realistic delays

### 5. Blockchain Privacy (Simulated)
- **Mock DID**: Generate local cryptographic identity
- **Audit Trail**: Store action metadata (no actual blockchain)
- **Privacy Indicators**: Visual feedback for privacy features
- **API Key Management**: Secure storage using `flutter_secure_storage`

### 6. Multilingual Support
- **Tamil-English Code-Switching**: Detect mixed language input
- **Auto-Detection**: Identify language without manual switching
- **36+ Languages**: Mock support for multiple languages
- **Regional Accents**: Simulate Tamil dialect recognition

## Widget Hierarchy & Component Structure

### Pages (lib/pages/)
1. **HomePage** - Main entry point with feature overview
2. **KeyboardDemoPage** - Simulated keyboard interface
3. **VoiceInputPage** - Voice recording with auto-stop demo
4. **GrammarCorrectionPage** - Period-triggered correction demo
5. **SmartReplyPage** - Message reply suggestions demo
6. **SettingsPage** - API keys, preferences, features configuration
7. **PrivacyDashboardPage** - Blockchain audit trail and privacy settings
8. **OnboardingPage** - Feature introduction and setup

### Components (lib/components/)
1. **KeyboardSimulator** - Mock keyboard interface with keys
2. **VoiceRecordingButton** - Microphone with countdown animation
3. **TextInputField** - Enhanced text field with AI features
4. **GrammarCorrectionOverlay** - Highlight animation for corrections
5. **SmartReplyOptions** - Reply suggestion chips
6. **EnhancementBottomSheet** - Tone/transformation options
7. **PrivacyIndicator** - Blockchain security visual
8. **LanguageDetector** - Language identification badge
9. **UndoButton** - Temporary undo action button
10. **FeatureCard** - Home page feature showcase
11. **APIKeyInput** - Secure API key entry field
12. **AuditLogCard** - Blockchain action history item

## Data Models (lib/models/)

1. **UserModel**
   - id, email, name, createdAt, updatedAt
   - apiKeys (Deepgram, Groq, Mistral)
   - preferences (theme, language, correction mode)

2. **MessageModel**
   - id, content, sender, timestamp, appContext (WhatsApp/Gmail)
   - conversationHistory

3. **VoiceRecordingModel**
   - id, duration, filePath, transcription, timestamp
   - language, confidence

4. **GrammarCorrectionModel**
   - id, originalText, correctedText, timestamp
   - mode (Conservative/Balanced/Aggressive)
   - changes (list of modifications)

5. **SmartReplyModel**
   - id, messageId, replies (list of suggestions)
   - timestamp, appContext

6. **EnhancementModel**
   - id, originalText, enhancedText, timestamp
   - tone/transformation type

7. **BlockchainAuditModel**
   - id, action, timestamp, metadata
   - privacyLevel, encrypted

8. **SettingsModel**
   - userId, apiKeys, theme, language
   - correctionMode, autoStopDuration
   - privacySettings

## Service Classes (lib/services/)

1. **VoiceRecognitionService**
   - startRecording(), stopRecording()
   - detectSilence(duration), getAudioLevel()
   - mockTranscription(audioData)

2. **GrammarCorrectionService**
   - correctSentence(text, mode)
   - detectPeriod(text)
   - mockGroqAPI(sentence)

3. **SmartReplyService**
   - generateReplies(message, context, appType)
   - analyzeConversation(history)
   - mockReplyGeneration()

4. **EnhancementService**
   - enhanceText(text, tone/transformation)
   - mockAIEnhancement()

5. **BlockchainService**
   - createDID(), logAction(action)
   - getAuditTrail(), verifyPrivacy()

6. **LanguageDetectionService**
   - detectLanguage(text)
   - supportCodeSwitching(text)
   - mockLanguageAPI()

7. **APIKeyService**
   - storeAPIKey(service, key)
   - getAPIKey(service)
   - validateAPIKey(service, key)

8. **SettingsService**
   - saveSettings(settings)
   - loadSettings()
   - updatePreference(key, value)

## UI/UX Design Direction

### Color Palette (Vibrant & Energetic)
- **Primary**: Deep Purple (#6C63FF) - Modern, tech-forward
- **Secondary**: Cyan Blue (#00D4FF) - AI, futuristic
- **Accent**: Vibrant Magenta (#FF6BB5) - Actions, highlights
- **Success**: Green (#00E676)
- **Error**: Red (#FF5252)
- **Background Light**: White (#FFFFFF) with soft cards (#F8FAFC)
- **Background Dark**: Rich dark (#1A1A2E) with elevated surfaces (#252541)

### Typography
- **Primary Font**: Inter (modern, clean)
- **Display Font**: Poppins (headings, bold statements)
- **Code Font**: JetBrains Mono (technical elements)

### Visual Style
- **Modern glassmorphism effects** for key UI elements
- **Smooth animations** for all interactions (200-300ms)
- **Gradient accents** for premium features
- **Rounded corners** (16-24px) throughout
- **Generous spacing** (24-32px between sections)
- **Floating action buttons** for primary actions
- **Bottom sheets** for secondary options
- **Haptic feedback** for key interactions

## Implementation Steps

### Phase 1: Foundation (Models & Services)
1. Create all data models with proper serialization
2. Implement mock service classes with realistic delays
3. Set up local state management with Provider
4. Configure API key secure storage

### Phase 2: Core UI Components
5. Build KeyboardSimulator with functional keys
6. Create VoiceRecordingButton with countdown animation
7. Implement TextInputField with enhancement features
8. Design SmartReplyOptions chip layout
9. Build EnhancementBottomSheet with all options

### Phase 3: Feature Pages
10. Implement HomePage with feature showcase
11. Create KeyboardDemoPage with integrated components
12. Build VoiceInputPage with auto-stop demo
13. Implement GrammarCorrectionPage with period detection
14. Create SmartReplyPage with context-aware suggestions
15. Design SettingsPage with API key management
16. Build PrivacyDashboardPage with audit trail

### Phase 4: Advanced Features
17. Implement language detection and multilingual support
18. Add blockchain privacy simulation
19. Create onboarding flow
20. Implement theme customization
21. Add analytics and usage tracking (mock)

### Phase 5: Polish & Testing
22. Add animations and transitions throughout
23. Implement error handling and loading states
24. Create comprehensive settings panel
25. Add help tooltips and documentation
26. Run compile_project and fix all errors
27. Final UI polish and accessibility improvements

## Technical Dependencies

```yaml
dependencies:
  # Core
  flutter_secure_storage: ^9.0.0  # Secure API key storage
  shared_preferences: ^2.2.2      # User preferences
  provider: ^6.1.2                # State management
  
  # Voice & Audio
  speech_to_text: ^7.0.0          # Voice recognition
  permission_handler: ^11.3.0     # Microphone permissions
  
  # UI/UX
  flutter_animate: ^4.5.0         # Smooth animations
  shimmer: ^3.0.0                 # Loading effects
  lottie: ^3.1.0                  # Complex animations
  
  # Utilities
  intl: ^0.19.0                   # Internationalization
  uuid: ^4.3.3                    # Unique IDs
  crypto: ^3.0.3                  # Encryption utilities
```

## Success Criteria
- ✅ Smooth voice recording with visual countdown
- ✅ Realistic grammar correction on period insertion
- ✅ Context-aware smart reply generation
- ✅ Functional text enhancement with tone adjustment
- ✅ Privacy dashboard with audit trail
- ✅ Tamil-English code-switching demonstration
- ✅ Secure API key management
- ✅ Beautiful, modern UI with animations
- ✅ No overflow errors, all features working
- ✅ Passes `compile_project` with zero errors

## Future Enhancements (Out of Scope)
- Actual keyboard implementation (requires native development)
- Real blockchain integration (requires backend infrastructure)
- Production API integration (requires paid API keys)
- Machine learning model training (requires ML infrastructure)
- Multi-device synchronization (requires backend)

---

**Note**: This is a comprehensive demonstration app that showcases the UX/UI and features of the NexType AI Keyboard concept. It cannot function as an actual system keyboard due to Flutter's technical limitations, but it effectively demonstrates all core features in a beautiful, functional interface.
