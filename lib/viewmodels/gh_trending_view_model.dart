import 'package:git_touch/viewmodels/tab_view_model.dart';
import 'package:github_trending/github_trending.dart';

/// ViewModel for `GhTrendingScreen`: owns the per-tab fetch that
/// used to be the screen's `fetchData:` closure.
class GhTrendingViewModel extends TabViewModel<List> {
  static final trending = GithubTrending(prefix: 'https://gtrend.yapie.me');

  GhTrendingViewModel() : super(2);

  @override
  Future<List> fetchTab(int activeTab) async {
    if (activeTab == 0) {
      return trending.getTrendingRepositories();
    } else {
      return trending.getTrendingDevelopers();
    }
  }
}
