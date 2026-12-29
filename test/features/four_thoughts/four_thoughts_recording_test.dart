import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/services/four_thoughts_recording.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs the real player against a stand-in for the phone's side of just_audio.
void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;
  const methods = 'com.ryanheise.just_audio.methods';
  const minutes = 60 * 1000 * 1000;

  late Set<String> open;
  late List<String> calls;
  late bool broken;
  late MockStreamHandlerEventSink events;
  late FourThoughtsRecordingPlayer recording;

  Map<String, Object?> event(int state, int position) => {
    'processingState': state,
    'updateTime': DateTime.now().millisecondsSinceEpoch,
    'updatePosition': position,
    'bufferedPosition': 0,
    'duration': 5 * minutes,
    'currentIndex': 0,
  };

  setUp(() {
    open = {};
    calls = [];
    broken = false;
    // The player copies the file out of the app before it plays it.
    final folder = Directory.systemTemp.createTempSync('four_thoughts');
    addTearDown(() => folder.deleteSync(recursive: true));
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => folder.path,
    );
    messenger.setMockMessageHandler(
      'flutter/assets',
      (message) async => ByteData(8),
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('com.ryanheise.audio_session'),
      (call) async => null,
    );
    messenger.setMockMethodCallHandler(const MethodChannel(methods), (
      call,
    ) async {
      final id = (call.arguments as Map?)?['id'] as String?;
      if (call.method == 'init') {
        open.add(id!);
        messenger.setMockStreamHandler(
          EventChannel('com.ryanheise.just_audio.events.$id'),
          MockStreamHandler.inline(onListen: (_, sink) => events = sink),
        );
        messenger.setMockStreamHandler(
          EventChannel('com.ryanheise.just_audio.data.$id'),
          MockStreamHandler.inline(onListen: (_, __) {}),
        );
        messenger.setMockMethodCallHandler(MethodChannel('$methods.$id'), (
          call,
        ) async {
          calls.add(call.method);
          if (call.method != 'load') return {};
          if (broken) throw PlatformException(code: '1', message: 'broken');
          events.success(event(3, 0)); // Ready.
          return {'duration': 5 * minutes};
        });
      } else if (call.method == 'disposePlayer') {
        open.remove(id);
      }
      return {};
    });
    recording = FourThoughtsRecordingPlayer();
  });

  Future<void> wait() =>
      Future<void>.delayed(const Duration(milliseconds: 500));

  test('plays to its end, and lets go of the audio', () async {
    recording.start('1.mp3');
    await wait();
    expect(calls, contains('play'));
    expect(open, hasLength(1));
    expect(recording.status.value, RecordingStatus.playing);

    events.success(event(3, 2 * minutes));
    await wait();
    expect(recording.progress.value, closeTo(0.4, 0.01));

    events.success(event(4, 5 * minutes)); // Completed.
    await wait();
    expect(recording.status.value, RecordingStatus.ended);
    expect(recording.progress.value, 1);
    expect(open, isEmpty);

    recording.start('2.mp3');
    await wait();
    expect(recording.status.value, RecordingStatus.playing);
    expect(recording.progress.value, lessThan(0.01));
    await recording.dispose();
    expect(open, isEmpty);
  });

  test('ends as last asked after quick taps', () async {
    recording
      ..start('1.mp3')
      ..start('2.mp3')
      ..pause();
    await wait();
    expect(open, hasLength(lessThanOrEqualTo(1)));
    expect(calls, isNot(contains('play')));
    expect(recording.status.value, RecordingStatus.stopped);

    recording.resume();
    await wait();
    expect(calls, contains('play'));
    recording.pause();
    await wait();
    expect(recording.status.value, RecordingStatus.stopped);
    await recording.dispose();
    await wait();
    expect(open, isEmpty);
  });

  test('stops when a file cannot be played, and tries again', () async {
    broken = true;
    recording.start('1.mp3');
    await wait();
    expect(recording.status.value, RecordingStatus.stopped);

    broken = false;
    recording.resume();
    await wait();
    expect(recording.status.value, RecordingStatus.playing);
    expect(calls.last, isNot('load'));
    await recording.dispose();
  });
}
