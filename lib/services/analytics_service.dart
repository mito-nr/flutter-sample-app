import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:newrelic_mobile/newrelic_mobile.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AnalyticsEvent {
  final String eventType;
  final String eventName;
  final Map<String, dynamic> attributes;
  final String occurredTimestamp;
  final bool isOffline;

  AnalyticsEvent({
    required this.eventType,
    required this.eventName,
    required this.attributes,
    required this.occurredTimestamp,
    required this.isOffline,
  });

  Map<String, dynamic> toJson() => {
    'eventType': eventType,
    'eventName': eventName,
    'attributes': attributes,
    'occurredTimestamp': occurredTimestamp,
    'isOffline': isOffline,
  };

  factory AnalyticsEvent.fromJson(Map<String, dynamic> json) => AnalyticsEvent(
    eventType: json['eventType'],
    eventName: json['eventName'],
    attributes: Map<String, dynamic>.from(json['attributes']),
    occurredTimestamp: json['occurredTimestamp'],
    isOffline: json['isOffline'],
  );
}

class AnalyticsService {
  static final AnalyticsService instance = AnalyticsService._();
  AnalyticsService._();

  static const String _queueKey = 'offline_events_queue';

  Future<void> setUser(String userId) async {
    await NewrelicMobile.instance.setUserId(userId);
  }

  Future<void> logEvent(
    String eventType, {
    String eventName = '',
    Map<String, dynamic>? attributes,
  }) async {
    final connectivityResult = await Connectivity().checkConnectivity();
    print('[AnalyticsService] Connectivity at logEvent: $connectivityResult');

    final isOnline =
        connectivityResult.isNotEmpty &&
        !connectivityResult.contains(ConnectivityResult.none);

    final eventAttributes = Map<String, dynamic>.from(attributes ?? {});
    final now = DateTime.now().toIso8601String();
    eventAttributes['occurredTimestamp'] = now;

    final event = AnalyticsEvent(
      eventType: eventType,
      eventName: eventName,
      attributes: eventAttributes,
      occurredTimestamp: now,
      isOffline: !isOnline,
    );

    if (isOnline) {
      print('[AnalyticsService] Online. Sending event: $eventName');
      await _sendEvent(event);
      await processQueue();
    } else {
      print('[AnalyticsService] Offline. Queuing event: $eventName');
      await _queueEvent(event);
    }
  }

  Future<void> _sendEvent(AnalyticsEvent event) async {
    final attributesWithTimestamp = Map<String, dynamic>.from(event.attributes);
    attributesWithTimestamp['occurredTimestamp'] = event.occurredTimestamp;
    attributesWithTimestamp['sentTimestamp'] = DateTime.now().toIso8601String();
    attributesWithTimestamp['offline'] = event.isOffline;

    await NewrelicMobile.instance.recordCustomEvent(
      event.eventType,
      eventName: event.eventName,
      eventAttributes: attributesWithTimestamp,
    );
    print('[AnalyticsService] Event successfully sent: ${event.eventName}');
  }

  Future<void> _queueEvent(AnalyticsEvent event) async {
    final prefs = await SharedPreferences.getInstance();
    final queueJson = prefs.getStringList(_queueKey) ?? [];
    queueJson.add(jsonEncode(event.toJson()));
    await prefs.setStringList(_queueKey, queueJson);
    print(
      '[AnalyticsService] Event saved to queue. Queue size: ${queueJson.length}',
    );
  }

  Future<void> processQueue() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    print(
      '[AnalyticsService] Connectivity at processQueue: $connectivityResult',
    );
    final isOnline =
        connectivityResult.isNotEmpty &&
        !connectivityResult.contains(ConnectivityResult.none);

    if (!isOnline) {
      print('[AnalyticsService] Still offline. Skipping queue processing.');
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final queueJson = prefs.getStringList(_queueKey) ?? [];
    if (queueJson.isEmpty) {
      print('[AnalyticsService] Queue is empty.');
      return;
    }

    print(
      '[AnalyticsService] Processing queue (${queueJson.length} events)...',
    );

    final List<String> remainingQueue = [];
    for (var item in queueJson) {
      try {
        final eventData = jsonDecode(item);
        final event = AnalyticsEvent.fromJson(eventData);
        print('[AnalyticsService] Sending queued event: ${event.eventName}');
        await _sendEvent(event);
      } catch (e) {
        print('[AnalyticsService] Failed to process queued event: $e');
        remainingQueue.add(item);
      }
    }
    await prefs.setStringList(_queueKey, remainingQueue);
    print(
      '[AnalyticsService] Queue processing finished. Remaining: ${remainingQueue.length}',
    );
  }
}
