class UserModel {
  final String id;
  final String email;
  final String name;
  final APIKeys apiKeys;
  final UserPreferences preferences;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.apiKeys,
    required this.preferences,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'name': name,
        'apiKeys': apiKeys.toJson(),
        'preferences': preferences.toJson(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        email: json['email'] as String,
        name: json['name'] as String,
        apiKeys: APIKeys.fromJson(json['apiKeys'] as Map<String, dynamic>),
        preferences: UserPreferences.fromJson(json['preferences'] as Map<String, dynamic>),
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    APIKeys? apiKeys,
    UserPreferences? preferences,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      UserModel(
        id: id ?? this.id,
        email: email ?? this.email,
        name: name ?? this.name,
        apiKeys: apiKeys ?? this.apiKeys,
        preferences: preferences ?? this.preferences,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}

class APIKeys {
  final String? deepgramKey;
  final String? groqKey;
  final String? mistralKey;

  APIKeys({
    this.deepgramKey,
    this.groqKey,
    this.mistralKey,
  });

  Map<String, dynamic> toJson() => {
        'deepgramKey': deepgramKey,
        'groqKey': groqKey,
        'mistralKey': mistralKey,
      };

  factory APIKeys.fromJson(Map<String, dynamic> json) => APIKeys(
        deepgramKey: json['deepgramKey'] as String?,
        groqKey: json['groqKey'] as String?,
        mistralKey: json['mistralKey'] as String?,
      );

  APIKeys copyWith({
    String? deepgramKey,
    String? groqKey,
    String? mistralKey,
  }) =>
      APIKeys(
        deepgramKey: deepgramKey ?? this.deepgramKey,
        groqKey: groqKey ?? this.groqKey,
        mistralKey: mistralKey ?? this.mistralKey,
      );
}

class UserPreferences {
  final String theme;
  final String language;
  final String correctionMode;
  final int autoStopDuration;
  final bool privacyMode;
  final bool onboardingCompleted;
  final bool e2eEnabled;
  
  // Keyboard Settings
  final int hapticIntensity; // 0=off, 1=light, 2=medium, 3=strong
  final bool autoPunctuation;
  final bool autoCapitalize;
  final bool keySound;
  final bool showNumberRow;
  
  // AI Settings
  final bool autoTranslate;
  final String defaultLanguage;
  final String defaultTone;
  final bool contextAwareReplies;

  UserPreferences({
    this.theme = 'system',
    this.language = 'en',
    this.correctionMode = 'balanced',
    this.autoStopDuration = 15,
    this.privacyMode = false,
    this.onboardingCompleted = false,
    this.e2eEnabled = false,
    // Keyboard defaults
    this.hapticIntensity = 2,
    this.autoPunctuation = true,
    this.autoCapitalize = true,
    this.keySound = false,
    this.showNumberRow = false,
    // AI defaults
    this.autoTranslate = true,
    this.defaultLanguage = 'Tamil',
    this.defaultTone = 'Auto',
    this.contextAwareReplies = true,
  });

  Map<String, dynamic> toJson() => {
        'theme': theme,
        'language': language,
        'correctionMode': correctionMode,
        'autoStopDuration': autoStopDuration,
        'privacyMode': privacyMode,
        'onboardingCompleted': onboardingCompleted,
        'e2eEnabled': e2eEnabled,
        'hapticIntensity': hapticIntensity,
        'autoPunctuation': autoPunctuation,
        'autoCapitalize': autoCapitalize,
        'keySound': keySound,
        'showNumberRow': showNumberRow,
        'autoTranslate': autoTranslate,
        'defaultLanguage': defaultLanguage,
        'defaultTone': defaultTone,
        'contextAwareReplies': contextAwareReplies,
      };

  factory UserPreferences.fromJson(Map<String, dynamic> json) => UserPreferences(
        theme: json['theme'] as String? ?? 'system',
        language: json['language'] as String? ?? 'en',
        correctionMode: json['correctionMode'] as String? ?? 'balanced',
        autoStopDuration: json['autoStopDuration'] as int? ?? 6,
        privacyMode: json['privacyMode'] as bool? ?? false,
        onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
        e2eEnabled: json['e2eEnabled'] as bool? ?? false,
        hapticIntensity: json['hapticIntensity'] as int? ?? 2,
        autoPunctuation: json['autoPunctuation'] as bool? ?? true,
        autoCapitalize: json['autoCapitalize'] as bool? ?? true,
        keySound: json['keySound'] as bool? ?? false,
        showNumberRow: json['showNumberRow'] as bool? ?? false,
        autoTranslate: json['autoTranslate'] as bool? ?? true,
        defaultLanguage: json['defaultLanguage'] as String? ?? 'Tamil',
        defaultTone: json['defaultTone'] as String? ?? 'Auto',
        contextAwareReplies: json['contextAwareReplies'] as bool? ?? true,
      );

  UserPreferences copyWith({
    String? theme,
    String? language,
    String? correctionMode,
    int? autoStopDuration,
    bool? privacyMode,
    bool? onboardingCompleted,
    bool? e2eEnabled,
    int? hapticIntensity,
    bool? autoPunctuation,
    bool? autoCapitalize,
    bool? keySound,
    bool? showNumberRow,
    bool? autoTranslate,
    String? defaultLanguage,
    String? defaultTone,
    bool? contextAwareReplies,
  }) =>
      UserPreferences(
        theme: theme ?? this.theme,
        language: language ?? this.language,
        correctionMode: correctionMode ?? this.correctionMode,
        autoStopDuration: autoStopDuration ?? this.autoStopDuration,
        privacyMode: privacyMode ?? this.privacyMode,
        onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
        e2eEnabled: e2eEnabled ?? this.e2eEnabled,
        hapticIntensity: hapticIntensity ?? this.hapticIntensity,
        autoPunctuation: autoPunctuation ?? this.autoPunctuation,
        autoCapitalize: autoCapitalize ?? this.autoCapitalize,
        keySound: keySound ?? this.keySound,
        showNumberRow: showNumberRow ?? this.showNumberRow,
        autoTranslate: autoTranslate ?? this.autoTranslate,
        defaultLanguage: defaultLanguage ?? this.defaultLanguage,
        defaultTone: defaultTone ?? this.defaultTone,
        contextAwareReplies: contextAwareReplies ?? this.contextAwareReplies,
      );
}

