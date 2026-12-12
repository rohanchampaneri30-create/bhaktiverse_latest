import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bhaktiverse/controllers/devotional_audio_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global'),
      (MethodCall methodCall) async => 1,
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers'),
      (MethodCall methodCall) async => 1,
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (MethodCall methodCall) async => 1,
    );
  });

  group('DevotionalAudioController Tests', () {
    late DevotionalAudioController controller;

    setUp(() {
      SharedPreferences.setMockInitialValues({'favorite_bhajans': ['track_1', 'track_2']});
      controller = DevotionalAudioController();
    });

    tearDown(() {
      controller.stopAudio();
    });

    test('Initializes with curated local asset tracks', () {
      expect(controller.tracks.isNotEmpty, isTrue);
      expect(controller.tracks.length, equals(7));
      for (final track in controller.tracks) {
        expect((track['audioAsset'] as String?)?.isNotEmpty, isTrue);
        expect(track.containsKey('audioUrl'), isFalse);
      }
      expect(controller.categories.contains('All Sacred'), isTrue);
      expect(controller.categories.contains('Mantras'), isTrue);
    });

    test('Category filtering works correctly', () {
      // 0 is All Sacred
      controller.activeCategoryIndex.value = 0;
      expect(controller.filteredTracks.length, equals(controller.tracks.length));

      // Filter by Mantras
      final mantraIndex = controller.categories.indexOf('Mantras');
      if (mantraIndex != -1) {
        controller.activeCategoryIndex.value = mantraIndex;
        for (var t in controller.filteredTracks) {
          expect(t['category'], equals('Mantras'));
        }
      }
    });

    test('Search query filter matches title, deity, or artist', () {
      controller.activeCategoryIndex.value = 0;
      controller.searchQuery.value = 'Gayatri';
      expect(controller.filteredTracks.isNotEmpty, isTrue);
      expect(controller.filteredTracks.first['title'].toString().contains('ગાયત્રી'), isTrue);

      controller.searchQuery.value = 'Hanuman';
      expect(controller.filteredTracks.isNotEmpty, isTrue);
      expect(controller.filteredTracks.first['deity'], equals('Hanuman'));
    });

    test('Favorites toggling functions properly', () {
      expect(controller.isFavorite('track_1'), isTrue);

      controller.toggleFavorite('track_1');
      expect(controller.isFavorite('track_1'), isFalse);

      controller.toggleFavorite('track_1');
      expect(controller.isFavorite('track_1'), isTrue);
    });

    test('Playback controls cycle and transition properly', () {
      final firstTrack = controller.tracks.first;
      controller.playTrack(firstTrack);

      expect(controller.isPlaying.value, isTrue);
      expect(controller.currentTrack.value?['id'], equals(firstTrack['id']));

      // Toggle pause
      controller.togglePlayPause();
      expect(controller.isPlaying.value, isFalse);

      // Play Next
      controller.playNext();
      expect(controller.currentTrack.value?['id'], equals(controller.tracks[1]['id']));

      // Play Previous
      controller.playPrevious();
      expect(controller.currentTrack.value?['id'], equals(controller.tracks.first['id']));

      // Seeking
      controller.seekTo(0.5);
      expect(controller.playbackProgress.value, equals(0.5));

      // Stop
      controller.stopAudio();
      expect(controller.isPlaying.value, isFalse);
      expect(controller.playbackProgress.value, equals(0.0));
    });
  });
}
