import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yathra_care/features/demo_videos/data/demo_videos_repository.dart';
import 'package:yathra_care/features/demo_videos/data/models/demo_video_model.dart';

export 'package:yathra_care/features/demo_videos/data/demo_videos_repository.dart';
export 'package:yathra_care/features/demo_videos/data/models/demo_video_model.dart';

final demoVideosRepositoryProvider = Provider<DemoVideosRepository>((ref) {
  return DemoVideosRepository();
});

final demoVideosSearchQueryProvider = StateProvider<String>((ref) => '');
final demoVideosCategoryFilterProvider = StateProvider<String>((ref) => 'All');

final demoVideosAsyncProvider =
    FutureProvider<List<DemoVideoModel>>((ref) async {
  final repository = ref.watch(demoVideosRepositoryProvider);
  return repository.fetchDemoVideos();
});

// Backward-compatible synchronous provider
final demoVideosProvider = Provider<List<DemoVideoModel>>((ref) {
  final asyncVal = ref.watch(demoVideosAsyncProvider);
  return asyncVal.valueOrNull ?? const [];
});
