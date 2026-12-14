import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/research_models.dart';
import '../mock_data/mock_clinical_data.dart';

class NeonDbService {
  static String get apiBaseUrl {
    const fromEnv = String.fromEnvironment('API_BASE_URL');
    if (fromEnv.isNotEmpty) return fromEnv;
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:5000';
    }
    return 'http://localhost:5000';
  }

  static bool get isTestEnvironment {
    try {
      if (kIsWeb) return false;
      return Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }

  static final List<ResearchProject> _inMemoryProjects = [];
  static final List<AuditEvent> _inMemoryAudits = [];

  static Future<void> close() async {}

  // ---------------------------------------------------------------------------
  // USERS
  // ---------------------------------------------------------------------------

  static Future<List<UserProfile>> fetchUsers() async {
    if (isTestEnvironment) {
      return MockClinicalData.specialistDirectory;
    }

    try {
      final res = await http
          .get(Uri.parse('$apiBaseUrl/api/users'))
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is List) {
          final users = decoded
              .map((u) => _parseUserFromMap(Map<String, dynamic>.from(u as Map)))
              .toList();
          if (users.isNotEmpty) return users;
        }
      } else {
        debugPrint('NeonDbService.fetchUsers returned ${res.statusCode}: ${res.body}');
      }
    } catch (e) {
      debugPrint('NeonDbService.fetchUsers error: $e');
    }

    return MockClinicalData.specialistDirectory;
  }

  static UserProfile _parseUserFromMap(Map<String, dynamic> u) {
    final rawKeywords = u['research_keywords'] ?? u['researchKeywords'];
    List<String> keywords = [];
    if (rawKeywords is List) {
      keywords = rawKeywords.map((e) => e.toString()).toList();
    } else if (rawKeywords is String && rawKeywords.isNotEmpty) {
      try {
        final parsed = jsonDecode(rawKeywords);
        if (parsed is List) keywords = parsed.map((e) => e.toString()).toList();
      } catch (_) {}
    }

    return UserProfile(
      id: (u['id'] as String?) ?? '',
      name: (u['name'] as String?) ?? '',
      title: (u['title'] as String?) ?? '',
      institution: (u['institution'] as String?) ?? '',
      department: (u['department'] as String?) ?? '',
      specialty: (u['specialty'] as String?) ?? '',
      email: (u['email'] as String?) ?? '',
      avatarInitials: (u['avatar_initials'] as String?) ?? 'MD',
      bio: (u['bio'] as String?) ?? '',
      isVerified: (u['is_verified'] as bool?) ?? true,
      role: u['role'] as String?,
      researchKeywords: keywords,
      activeProjects: (u['active_projects'] as int?) ?? 0,
    );
  }

  static Future<UserProfile?> insertUser(
    UserProfile user, {
    String password = '••••••••••••',
  }) async {
    if (isTestEnvironment) return user;

    try {
      final res = await http
          .post(
            Uri.parse('$apiBaseUrl/api/users'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id': user.id,
              'name': user.name,
              'title': user.title,
              'institution': user.institution,
              'department': user.department,
              'specialty': user.specialty,
              'email': user.email.toLowerCase(),
              'password': password,
              'role': user.role ?? 'researcher',
              'bio': user.bio,
              'researchKeywords': user.researchKeywords,
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200 || res.statusCode == 201) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map && decoded['user'] is Map) {
          return _parseUserFromMap(Map<String, dynamic>.from(decoded['user'] as Map));
        }
      } else {
        debugPrint('NeonDbService.insertUser returned ${res.statusCode}: ${res.body}');
      }
    } catch (e) {
      debugPrint('NeonDbService.insertUser error: $e');
    }

    return user;
  }

  static Future<UserProfile?> authenticateUser({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    try {
      final res = await http
          .post(
            Uri.parse('$apiBaseUrl/api/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'identifier': email.trim(),
              'email': email.trim(),
              'password': password.trim(),
              'role': role.name,
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map && decoded['user'] is Map) {
          return _parseUserFromMap(Map<String, dynamic>.from(decoded['user'] as Map));
        }
      } else {
        debugPrint('NeonDbService.authenticateUser returned ${res.statusCode}: ${res.body}');
      }
    } catch (e) {
      debugPrint('NeonDbService.authenticateUser error: $e');
    }

    return null;
  }

  static Future<Map<String, String>?> initGoogleAuth(UserRole role) async {
    try {
      final res = await http
          .post(
            Uri.parse('$apiBaseUrl/api/auth/google/init'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'role': role.name}),
          )
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map && decoded['attemptId'] != null && decoded['authStartUrl'] != null) {
          return {
            'attemptId': decoded['attemptId'].toString(),
            'authStartUrl': decoded['authStartUrl'].toString(),
          };
        }
      } else {
        debugPrint('NeonDbService.initGoogleAuth returned ${res.statusCode}: ${res.body}');
      }
    } catch (e) {
      debugPrint('NeonDbService.initGoogleAuth error: $e');
    }
    return null;
  }

  static Future<Map<String, dynamic>> pollGoogleAuthStatus(String attemptId) async {
    try {
      final res = await http
          .get(Uri.parse('$apiBaseUrl/api/auth/google/status/$attemptId'))
          .timeout(const Duration(seconds: 8));

      final decoded = jsonDecode(res.body);
      if (decoded is Map) {
        final status = (decoded['status'] as String?) ?? 'pending';
        UserProfile? user;
        if (status == 'completed' && decoded['user'] is Map) {
          user = _parseUserFromMap(Map<String, dynamic>.from(decoded['user'] as Map));
        }
        return {
          'status': status,
          'user': user,
          'error': decoded['error']?.toString(),
        };
      }
    } catch (e) {
      debugPrint('NeonDbService.pollGoogleAuthStatus error: $e');
    }
    return {'status': 'pending'};
  }

  // ---------------------------------------------------------------------------
  // AUDIT EVENTS
  // ---------------------------------------------------------------------------

  static Future<List<AuditEvent>> fetchAuditEvents() async {
    if (isTestEnvironment) {
      return _inMemoryAudits;
    }

    try {
      final res = await http
          .get(Uri.parse('$apiBaseUrl/api/audit-events'))
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is List) {
          return decoded.map((item) {
            final row = Map<String, dynamic>.from(item as Map);
            final rawTs = row['timestamp'];
            final ts = rawTs != null ? (DateTime.tryParse(rawTs.toString()) ?? DateTime.now()) : DateTime.now();
            return AuditEvent(
              id: (row['id'] as String?) ?? '',
              title: (row['title'] as String?) ?? '',
              description: (row['description'] as String?) ?? '',
              performedBy: (row['performed_by'] as String?) ?? 'System',
              severity: (row['severity'] as String?) ?? 'INFO',
              timestamp: ts,
            );
          }).toList();
        }
      }
    } catch (e) {
      debugPrint('NeonDbService.fetchAuditEvents error: $e');
    }

    return [];
  }

  static Future<void> insertAuditEvent(AuditEvent event) async {
    if (isTestEnvironment) {
      _inMemoryAudits.removeWhere((a) => a.id == event.id);
      _inMemoryAudits.insert(0, event);
      return;
    }

    try {
      await http
          .post(
            Uri.parse('$apiBaseUrl/api/audit-events'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id': event.id,
              'title': event.title,
              'description': event.description,
              'performedBy': event.performedBy,
              'severity': event.severity,
              'timestamp': event.timestamp.toIso8601String(),
            }),
          )
          .timeout(const Duration(seconds: 12));
    } catch (e) {
      debugPrint('NeonDbService.insertAuditEvent error: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // PROJECTS
  // ---------------------------------------------------------------------------

  static ResearchProject? _parseProjectFromMap(
    Map<String, dynamic> row,
    List<UserProfile> availableSpecialists,
  ) {
    try {
      final id = (row['id'] as String?) ?? '';
      if (id.isEmpty) return null;
      final title = (row['title'] as String?) ?? '';
      final clinicalArea = (row['clinical_area'] as String?) ?? '';
      final observationText = (row['observation_text'] as String?) ?? '';
      final aiClarifiedQuestion = (row['ai_clarified_question'] as String?) ?? '';
      final clarityScore = (row['clarity_score'] as num?)?.toDouble() ?? 80.0;

      final rawKeywords = row['mesh_keywords'];
      List<String> meshKeywords = [];
      if (rawKeywords is List) {
        meshKeywords = rawKeywords.map((e) => e.toString()).toList();
      } else if (rawKeywords is String && rawKeywords.isNotEmpty) {
        try {
          final parsed = jsonDecode(rawKeywords);
          if (parsed is List) {
            meshKeywords = parsed.map((e) => e.toString()).toList();
          }
        } catch (_) {}
      }

      final currentStageNum = (row['current_stage'] as int?) ?? 1;
      final currentStage = ProjectStage.values.firstWhere(
        (s) => s.stepNumber == currentStageNum,
        orElse: () => ProjectStage.idea,
      );

      final ownerId = (row['owner_id'] as String?) ?? 'user_res_01';
      final ownerName = (row['owner_name'] as String?) ?? '';
      final assignedSpecialistId = row['assigned_specialist_id'] as String?;
      final assignedSpecialistName = row['assigned_specialist_name'] as String?;

      UserProfile? assignedSpecialist;
      if (assignedSpecialistId != null && assignedSpecialistId.isNotEmpty) {
        try {
          assignedSpecialist = availableSpecialists.firstWhere(
            (s) => s.id == assignedSpecialistId,
          );
        } catch (_) {
          final docName = (assignedSpecialistName != null && assignedSpecialistName.isNotEmpty)
              ? assignedSpecialistName
              : 'Specialist Mentor';
          final initials = docName
              .split(' ')
              .where((s) => s.isNotEmpty)
              .take(2)
              .map((s) => s[0])
              .join()
              .toUpperCase();
          assignedSpecialist = UserProfile(
            id: assignedSpecialistId,
            name: docName,
            title: 'Clinical Specialist',
            institution: 'Medical Center',
            department: clinicalArea.isNotEmpty ? clinicalArea : 'Clinical Medicine',
            specialty: clinicalArea.isNotEmpty ? clinicalArea : 'Clinical Research',
            email: '',
            avatarInitials: initials.isNotEmpty ? initials : 'MD',
            bio: 'Clinical Specialist Consultant and Research Mentor.',
            isVerified: true,
            role: 'specialist',
            researchKeywords: [clinicalArea.isNotEmpty ? clinicalArea : 'Clinical Research'],
            activeProjects: 1,
          );
        }
      }

      Map<String, dynamic> decodeMap(dynamic raw) {
        if (raw is Map) return Map<String, dynamic>.from(raw);
        if (raw is String && raw.isNotEmpty) {
          try {
            final parsed = jsonDecode(raw);
            if (parsed is Map) return Map<String, dynamic>.from(parsed);
          } catch (_) {}
        }
        return {};
      }

      final picoMap = decodeMap(row['pico']);
      final pico = PicoData(
        population: (picoMap['population'] as String?) ?? '',
        intervention: (picoMap['intervention'] as String?) ?? '',
        comparison: (picoMap['comparison'] as String?) ?? '',
        outcome: (picoMap['outcome'] as String?) ?? '',
        timeframe: (picoMap['timeframe'] as String?) ?? '',
        setting: (picoMap['setting'] as String?) ?? '',
        isConfirmed: (picoMap['isConfirmed'] as bool?) ?? false,
      );

      final feasMap = decodeMap(row['feasibility']);
      final feasibility = FeasibilityChecklist(
        sampleAccessConfirmed: (feasMap['sampleAccessConfirmed'] as bool?) ?? false,
        ethicalClearanceFeasible: (feasMap['ethicalClearanceFeasible'] as bool?) ?? false,
        measurementToolsAvailable: (feasMap['measurementToolsAvailable'] as bool?) ?? false,
        timelineRealistic: (feasMap['timelineRealistic'] as bool?) ?? false,
        specialistEndorsed: (feasMap['specialistEndorsed'] as bool?) ?? false,
      );

      final studyMap = decodeMap(row['study_plan']);
      final studyPlan = StudyPlanData(
        studyDesign: (studyMap['studyDesign'] as String?) ?? 'Prospective Observational Cohort Study',
        settingDescription: (studyMap['settingDescription'] as String?) ?? 'Tertiary Academic Medical Center',
        inclusionCriteria: (studyMap['inclusionCriteria'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        exclusionCriteria: (studyMap['exclusionCriteria'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        primaryEndpoint: (studyMap['primaryEndpoint'] as String?) ?? '',
        secondaryEndpoint: (studyMap['secondaryEndpoint'] as String?) ?? '',
        sampleSizeTarget: (studyMap['sampleSizeTarget'] as int?) ?? 120,
        sampleSizeRationale: (studyMap['sampleSizeRationale'] as String?) ?? '',
        statisticalAnalysisPlan: (studyMap['statisticalAnalysisPlan'] as String?) ?? '',
        proposedDurationMonths: (studyMap['proposedDurationMonths'] as String?) ?? '12',
      );

      SpecialistRequest? specialistRequest;
      final specMap = decodeMap(row['specialist_request']);
      if (specMap.isNotEmpty) {
        final statusStr = (specMap['status'] as String?) ?? 'pending';
        RequestStatus reqStatus = RequestStatus.pending;
        if (statusStr == 'accepted') reqStatus = RequestStatus.accepted;
        if (statusStr == 'declined') reqStatus = RequestStatus.declined;

        final reqAt = specMap['requestedAt'] != null
            ? (DateTime.tryParse(specMap['requestedAt'].toString()) ?? DateTime.now())
            : DateTime.now();

        specialistRequest = SpecialistRequest(
          specialistId: (specMap['specialistId'] as String?) ?? '',
          specialistName: (specMap['specialistName'] as String?) ?? '',
          specialty: (specMap['specialty'] as String?) ?? '',
          requestedAt: reqAt,
          status: reqStatus,
          coverNote: (specMap['coverNote'] as String?) ?? '',
        );
      }

      final rawUpdated = row['last_updated'];
      final lastUpdated = rawUpdated != null
          ? (DateTime.tryParse(rawUpdated.toString()) ?? DateTime.now())
          : DateTime.now();

      return ResearchProject(
        id: id,
        title: title,
        clinicalArea: clinicalArea,
        observationText: observationText,
        aiClarifiedQuestion: aiClarifiedQuestion,
        clarityScore: clarityScore,
        meshKeywords: meshKeywords,
        currentStage: currentStage,
        ownerId: ownerId,
        ownerName: ownerName,
        assignedSpecialist: assignedSpecialist,
        pico: pico,
        specialistRequest: specialistRequest,
        feasibility: feasibility,
        studyPlan: studyPlan,
        protocolVersions: const [],
        iecItems: MockClinicalData.getDefaultIecChecklist(),
        lastUpdated: lastUpdated,
      );
    } catch (e) {
      debugPrint('NeonDbService._parseProjectFromMap error: $e');
      return null;
    }
  }

  static Future<List<ResearchProject>> fetchProjects(
    List<UserProfile> availableSpecialists,
  ) async {
    if (isTestEnvironment) {
      return _inMemoryProjects;
    }

    try {
      final res = await http
          .get(Uri.parse('$apiBaseUrl/api/projects'))
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is List) {
          final List<ResearchProject> projects = [];
          for (final item in decoded) {
            final row = Map<String, dynamic>.from(item as Map);
            final p = _parseProjectFromMap(row, availableSpecialists);
            if (p != null) {
              final chats = await fetchChatMessages(p.id);
              final versions = await fetchProtocolVersions(p.id);
              final iec = await fetchIecItems(p.id);
              projects.add(
                p.copyWith(
                  chatMessages: chats,
                  protocolVersions: versions,
                  iecItems: iec.isNotEmpty ? iec : p.iecItems,
                ),
              );
            }
          }
          return projects;
        }
      }
    } catch (e) {
      debugPrint('NeonDbService.fetchProjects error: $e');
    }

    return [];
  }

  static Future<void> upsertProject(ResearchProject project) async {
    if (isTestEnvironment) {
      _inMemoryProjects.removeWhere((p) => p.id == project.id);
      _inMemoryProjects.insert(0, project);
      return;
    }

    final payload = {
      'id': project.id,
      'title': project.title,
      'clinicalArea': project.clinicalArea,
      'observationText': project.observationText,
      'aiClarifiedQuestion': project.aiClarifiedQuestion,
      'clarityScore': project.clarityScore,
      'meshKeywords': project.meshKeywords,
      'currentStage': project.currentStage.stepNumber,
      'ownerId': project.ownerId,
      'ownerName': project.ownerName,
      'assignedSpecialistId': project.assignedSpecialist?.id,
      'assignedSpecialistName': project.assignedSpecialist?.name,
      'pico': {
        'population': project.pico.population,
        'intervention': project.pico.intervention,
        'comparison': project.pico.comparison,
        'outcome': project.pico.outcome,
        'timeframe': project.pico.timeframe,
        'setting': project.pico.setting,
        'isConfirmed': project.pico.isConfirmed,
      },
      'feasibility': {
        'sampleAccessConfirmed': project.feasibility.sampleAccessConfirmed,
        'ethicalClearanceFeasible': project.feasibility.ethicalClearanceFeasible,
        'measurementToolsAvailable': project.feasibility.measurementToolsAvailable,
        'timelineRealistic': project.feasibility.timelineRealistic,
        'specialistEndorsed': project.feasibility.specialistEndorsed,
      },
      'studyPlan': {
        'studyDesign': project.studyPlan.studyDesign,
        'settingDescription': project.studyPlan.settingDescription,
        'inclusionCriteria': project.studyPlan.inclusionCriteria,
        'exclusionCriteria': project.studyPlan.exclusionCriteria,
        'primaryEndpoint': project.studyPlan.primaryEndpoint,
        'secondaryEndpoint': project.studyPlan.secondaryEndpoint,
        'sampleSizeTarget': project.studyPlan.sampleSizeTarget,
        'sampleSizeRationale': project.studyPlan.sampleSizeRationale,
        'statisticalAnalysisPlan': project.studyPlan.statisticalAnalysisPlan,
        'proposedDurationMonths': project.studyPlan.proposedDurationMonths,
      },
      'specialistRequest': project.specialistRequest != null
          ? {
              'specialistId': project.specialistRequest!.specialistId,
              'specialistName': project.specialistRequest!.specialistName,
              'specialty': project.specialistRequest!.specialty,
              'requestedAt': project.specialistRequest!.requestedAt.toIso8601String(),
              'status': project.specialistRequest!.status.name,
              'coverNote': project.specialistRequest!.coverNote,
            }
          : null,
      'lastUpdated': project.lastUpdated.toIso8601String(),
    };

    try {
      await http
          .post(
            Uri.parse('$apiBaseUrl/api/projects'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 12));

      for (final item in project.iecItems) {
        await upsertIecItem(project.id, item);
      }
    } catch (e) {
      debugPrint('NeonDbService.upsertProject error: $e');
    }
  }

  static Future<void> deleteProject(String projectId) async {
    if (isTestEnvironment) {
      _inMemoryProjects.removeWhere((p) => p.id == projectId);
      return;
    }

    try {
      await http
          .delete(Uri.parse('$apiBaseUrl/api/projects/$projectId'))
          .timeout(const Duration(seconds: 12));
    } catch (e) {
      debugPrint('NeonDbService.deleteProject error: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // CHAT MESSAGES
  // ---------------------------------------------------------------------------

  static Future<List<ChatMessage>> fetchChatMessages(String projectId) async {
    if (isTestEnvironment) return [];

    try {
      final res = await http
          .get(Uri.parse('$apiBaseUrl/api/chat/$projectId'))
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is List) {
          return decoded.map((item) {
            final row = Map<String, dynamic>.from(item as Map);
            final roleStr = (row['sender_role'] as String?) ?? 'researcher';
            UserRole role = UserRole.researcher;
            if (roleStr == 'specialist') role = UserRole.specialist;
            if (roleStr == 'admin') role = UserRole.admin;

            final rawTs = row['timestamp'];
            final ts = rawTs != null ? (DateTime.tryParse(rawTs.toString()) ?? DateTime.now()) : DateTime.now();

            return ChatMessage(
              id: (row['id'] as String?) ?? 'msg_${DateTime.now().millisecondsSinceEpoch}',
              senderId: (row['sender_id'] as String?) ?? '',
              senderName: (row['sender_name'] as String?) ?? 'Collaborator',
              senderRole: role,
              text: (row['text'] as String?) ?? '',
              isVoiceNote: (row['is_voice_note'] as bool?) ?? false,
              voiceDurationSeconds: row['voice_duration_seconds'] as int?,
              timestamp: ts,
            );
          }).toList();
        }
      }
    } catch (e) {
      debugPrint('NeonDbService.fetchChatMessages error: $e');
    }

    return [];
  }

  static Future<void> insertChatMessage(String projectId, ChatMessage msg) async {
    if (isTestEnvironment) return;

    try {
      await http
          .post(
            Uri.parse('$apiBaseUrl/api/chat/$projectId'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id': msg.id,
              'senderId': msg.senderId,
              'senderName': msg.senderName,
              'senderRole': msg.senderRole.name,
              'text': msg.text,
              'isVoiceNote': msg.isVoiceNote,
              'voiceDurationSeconds': msg.voiceDurationSeconds,
              'timestamp': msg.timestamp.toIso8601String(),
            }),
          )
          .timeout(const Duration(seconds: 12));
    } catch (e) {
      debugPrint('NeonDbService.insertChatMessage error: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // PROTOCOL VERSIONS
  // ---------------------------------------------------------------------------

  static Future<List<ProtocolVersion>> fetchProtocolVersions(String projectId) async {
    if (isTestEnvironment) return [];

    try {
      final res = await http
          .get(Uri.parse('$apiBaseUrl/api/projects/$projectId/protocol-versions'))
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is List) {
          return decoded.map((item) {
            final row = Map<String, dynamic>.from(item as Map);
            final rawTs = row['created_at'];
            final ts = rawTs != null ? (DateTime.tryParse(rawTs.toString()) ?? DateTime.now()) : DateTime.now();
            final statusStr = (row['status'] as String?) ?? 'inReview';
            final status = ProtocolStatus.values.firstWhere(
              (s) => s.name == statusStr,
              orElse: () => ProtocolStatus.inReview,
            );
            return ProtocolVersion(
              versionTag: (row['version_tag'] as String?) ?? 'v1.0',
              createdAt: ts,
              status: status,
              reviewerFeedback: (row['reviewer_feedback'] as String?) ?? '',
              protocolTitle: (row['title'] as String?) ?? '',
              synopsis: (row['synopsis'] as String?) ?? '',
            );
          }).toList();
        }
      }
    } catch (e) {
      debugPrint('NeonDbService.fetchProtocolVersions error: $e');
    }

    return [];
  }

  static Future<void> insertProtocolVersion(String projectId, ProtocolVersion version) async {
    if (isTestEnvironment) return;

    try {
      await http
          .post(
            Uri.parse('$apiBaseUrl/api/projects/$projectId/protocol-versions'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id': 'ver_${projectId}_${version.versionTag}',
              'versionTag': version.versionTag,
              'protocolTitle': version.protocolTitle,
              'synopsis': version.synopsis,
              'status': version.status.name,
              'reviewerFeedback': version.reviewerFeedback,
              'createdAt': version.createdAt.toIso8601String(),
            }),
          )
          .timeout(const Duration(seconds: 12));
    } catch (e) {
      debugPrint('NeonDbService.insertProtocolVersion error: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // IEC CHECKLIST ITEMS
  // ---------------------------------------------------------------------------

  static Future<List<IecChecklistItem>> fetchIecItems(String projectId) async {
    if (isTestEnvironment) return [];

    try {
      final res = await http
          .get(Uri.parse('$apiBaseUrl/api/projects/$projectId/iec-items'))
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is List) {
          return decoded.map((item) {
            final row = Map<String, dynamic>.from(item as Map);
            final rawId = (row['id'] as String?) ?? '';
            final normalizedId = rawId.startsWith('${projectId}_')
                ? rawId.substring(projectId.length + 1)
                : rawId;
            return IecChecklistItem(
              id: normalizedId,
              title: (row['label'] as String?) ?? '',
              description: (row['description'] as String?) ?? '',
              isChecked: (row['is_checked'] as bool?) ?? false,
              category: (row['category'] as String?) ?? 'Ethics & Safety',
            );
          }).toList();
        }
      }
    } catch (e) {
      debugPrint('NeonDbService.fetchIecItems error: $e');
    }

    return [];
  }

  static Future<void> upsertIecItem(String projectId, IecChecklistItem item) async {
    if (isTestEnvironment) return;

    try {
      await http
          .post(
            Uri.parse('$apiBaseUrl/api/projects/$projectId/iec-items'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id': item.id,
              'label': item.title,
              'description': item.description,
              'isChecked': item.isChecked,
              'category': item.category,
            }),
          )
          .timeout(const Duration(seconds: 12));
    } catch (e) {
      debugPrint('NeonDbService.upsertIecItem error: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // WIPE TEST DATA / INITIALIZE CLEAN STATE
  // ---------------------------------------------------------------------------

  static Future<void> wipeAllTestData() async {
    if (isTestEnvironment) {
      _inMemoryProjects.clear();
      _inMemoryAudits.clear();
      return;
    }

    try {
      await http
          .post(Uri.parse('$apiBaseUrl/api/clean-database'))
          .timeout(const Duration(seconds: 12));
    } catch (e) {
      debugPrint('NeonDbService.wipeAllTestData error: $e');
    }
  }
}
