import 'package:github/github.dart' as gh;

/// Hand-written GitHub REST DTOs (no code generation).
///
/// These replace the GraphQL generated classes (`G...Data`, …):
/// field names mirror what the screens/widgets already read
/// (`author.login`, `avatarUrl`, `totalCount`-style counts become
/// plain ints), and `fromJson` parses REST v3 payloads.

DateTime? _dt(dynamic v) => v is String ? DateTime.tryParse(v) : null;

class GhUserRef {
  final String login;
  final String? avatarUrl;
  const GhUserRef({required this.login, this.avatarUrl});

  factory GhUserRef.fromJson(Map<String, dynamic> json) => GhUserRef(
        login: json['login'] as String? ?? '',
        avatarUrl: json['avatar_url'] as String?,
      );
}

class GhLabel {
  final String name;
  final String? color;
  const GhLabel({required this.name, this.color});

  factory GhLabel.fromJson(Map<String, dynamic> json) => GhLabel(
        name: json['name'] as String? ?? '',
        color: json['color'] as String?,
      );
}

/// Subscription state of the viewer regarding a repository.
/// Mirrors the old GraphQL `GSubscriptionState` values.
enum GhSubscriptionState { subscribed, ignored, unsubscribed }

/// An issue or pull request list item (REST `/issues` and `/pulls`
/// payloads share this shape; PRs are flagged via `pull_request`).
class GhIssueItem {
  final int number;
  final String title;
  final String state;
  final String htmlUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final GhUserRef? author;
  final int comments;
  final List<GhLabel> labels;
  final bool isPullRequest;

  const GhIssueItem({
    required this.number,
    required this.title,
    required this.state,
    required this.htmlUrl,
    this.createdAt,
    this.updatedAt,
    this.author,
    this.comments = 0,
    this.labels = const [],
    this.isPullRequest = false,
  });

  factory GhIssueItem.fromJson(Map<String, dynamic> json) => GhIssueItem(
        number: json['number'] as int? ?? 0,
        title: json['title'] as String? ?? '',
        state: json['state'] as String? ?? 'open',
        htmlUrl: json['html_url'] as String? ?? '',
        createdAt: _dt(json['created_at']),
        updatedAt: _dt(json['updated_at']),
        author: json['user'] == null
            ? null
            : GhUserRef.fromJson(json['user'] as Map<String, dynamic>),
        comments: json['comments'] as int? ?? 0,
        labels: (json['labels'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(GhLabel.fromJson)
            .toList(),
        isPullRequest: json['pull_request'] != null,
      );
}

/// Issue/PR detail header (REST issue object, enriched from the
/// pull object for PRs: merged/additions/deletions/changedFiles).
class GhIssueDetail {
  final int number;
  final String title;
  final String state;
  final bool isPullRequest;
  final bool merged;
  final GhUserRef? author;
  final String? body;
  final DateTime? createdAt;
  final String htmlUrl;
  final bool viewerCanUpdate;
  final int changedFiles;
  final int additions;
  final int deletions;
  final Map<String, int> reactions;

  const GhIssueDetail({
    required this.number,
    required this.title,
    required this.state,
    required this.isPullRequest,
    this.merged = false,
    this.author,
    this.body,
    this.createdAt,
    required this.htmlUrl,
    this.viewerCanUpdate = false,
    this.changedFiles = 0,
    this.additions = 0,
    this.deletions = 0,
    this.reactions = const {},
  });

  bool get closed => state == 'closed';

  factory GhIssueDetail.fromIssueJson(
    Map<String, dynamic> json, {
    Map<String, dynamic>? pullJson,
    bool viewerCanUpdate = false,
  }) {
    final reactions = <String, int>{};
    final r = json['reactions'] as Map<String, dynamic>?;
    if (r != null) {
      r.forEach((key, value) {
        if (value is int) reactions[key] = value;
      });
    }
    return GhIssueDetail(
      number: json['number'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      state: json['state'] as String? ?? 'open',
      isPullRequest: json['pull_request'] != null,
      merged: pullJson?['merged'] as bool? ?? false,
      author: json['user'] == null
          ? null
          : GhUserRef.fromJson(json['user'] as Map<String, dynamic>),
      body: json['body'] as String?,
      createdAt: _dt(json['created_at']),
      htmlUrl: json['html_url'] as String? ?? '',
      viewerCanUpdate: viewerCanUpdate,
      changedFiles: pullJson?['changed_files'] as int? ?? 0,
      additions: pullJson?['additions'] as int? ?? 0,
      deletions: pullJson?['deletions'] as int? ?? 0,
      reactions: reactions,
    );
  }

  GhComment asComment() => GhComment(
        author: author,
        body: body,
        createdAt: createdAt,
        reactions: reactions,
        issueNumber: number,
      );
}

/// A timeline event (REST `/issues/{n}/timeline` payload).
/// Extra fields are populated only for the relevant event kinds.
class GhTimelineEvent {
  final String event;
  final GhUserRef? actor;
  final DateTime? createdAt;
  final GhLabel? label;
  final GhUserRef? assignee;
  final String? milestoneTitle;
  final String? renameFrom;
  final String? renameTo;
  final String? commitId;
  final String? commitRepositoryName;
  final bool isCrossRepository;
  final int? sourceNumber;
  final String? sourceOwner;
  final String? sourceName;
  final bool sourceIsPullRequest;
  final String? body;
  final int? commentId;
  final bool isReviewComment;
  final Map<String, int> reactions;
  final String? requestedReviewerLogin;
  final String? headRefName;
  final String? baseRefName;
  final String? beforeSha;
  final String? afterSha;
  final String? deploymentEnvironment;
  final String? reviewRequestedByLogin;

  const GhTimelineEvent({
    required this.event,
    this.actor,
    this.createdAt,
    this.label,
    this.assignee,
    this.milestoneTitle,
    this.renameFrom,
    this.renameTo,
    this.commitId,
    this.commitRepositoryName,
    this.isCrossRepository = false,
    this.sourceNumber,
    this.sourceOwner,
    this.sourceName,
    this.sourceIsPullRequest = false,
    this.body,
    this.commentId,
    this.isReviewComment = false,
    this.reactions = const {},
    this.requestedReviewerLogin,
    this.headRefName,
    this.baseRefName,
    this.beforeSha,
    this.afterSha,
    this.deploymentEnvironment,
    this.reviewRequestedByLogin,
  });

  factory GhTimelineEvent.fromJson(Map<String, dynamic> json) {
    final reactions = <String, int>{};
    final r = json['reactions'] as Map<String, dynamic>?;
    if (r != null) {
      r.forEach((key, value) {
        if (value is int) reactions[key] = value;
      });
    }
    // Cross-referenced source: parse owner/name/number from html_url.
    int? sourceNumber;
    String? sourceOwner;
    String? sourceName;
    var sourceIsPr = false;
    final srcIssue = (json['source'] as Map<String, dynamic>?)?['issue']
        as Map<String, dynamic>?;
    if (srcIssue != null) {
      sourceNumber = srcIssue['number'] as int?;
      sourceIsPr = srcIssue['pull_request'] != null;
      final html = srcIssue['html_url'] as String?;
      if (html != null) {
        final segs = html.split('/');
        // https://github.com/{owner}/{name}/{issues|pull}/{n}
        if (segs.length >= 7) {
          sourceOwner = segs[3];
          sourceName = segs[4];
        }
      }
    }
    // Comment id for reactions: timeline events do not carry the
    // comment id directly; parse it from the comment html_url.
    int? commentId = json['comment_id'] as int?;
    final htmlUrl = json['html_url'] as String?;
    if (commentId == null && htmlUrl != null) {
      final m = RegExp(r'#issuecomment-(\d+)').firstMatch(htmlUrl);
      commentId = m == null ? null : int.tryParse(m.group(1)!);
    }
    final pullReq = json['pull_request'] as Map<String, dynamic>?;
    return GhTimelineEvent(
      event: json['event'] as String? ?? '',
      actor: json['actor'] == null
          ? null
          : GhUserRef.fromJson(json['actor'] as Map<String, dynamic>),
      createdAt: _dt(json['created_at']),
      label: json['label'] == null
          ? null
          : GhLabel.fromJson(json['label'] as Map<String, dynamic>),
      assignee: json['assignee'] == null
          ? null
          : GhUserRef.fromJson(json['assignee'] as Map<String, dynamic>),
      milestoneTitle:
          (json['milestone'] as Map<String, dynamic>?)?['title'] as String?,
      renameFrom:
          (json['rename'] as Map<String, dynamic>?)?['from'] as String?,
      renameTo: (json['rename'] as Map<String, dynamic>?)?['to'] as String?,
      commitId: json['commit_id'] as String?,
      commitRepositoryName:
          (json['commit_repository'] as Map<String, dynamic>?)?['name']
              as String?,
      isCrossRepository: json['is_cross_repository'] as bool? ?? false,
      sourceNumber: sourceNumber,
      sourceOwner: sourceOwner,
      sourceName: sourceName,
      sourceIsPullRequest: sourceIsPr,
      body: json['body'] as String?,
      commentId: commentId,
      isReviewComment: json['pull_request_review_id'] != null,
      reactions: reactions,
      requestedReviewerLogin:
          ((json['requested_reviewer'] as Map<String, dynamic>?)?['login'] ??
              (json['requested_reviewer'] as Map<String, dynamic>?)?['name'])
                  as String?,
      headRefName: json['head_ref_name'] as String? ??
          ((pullReq?['head'] as Map<String, dynamic>?)?['ref'] as String?),
      baseRefName:
          (pullReq?['base'] as Map<String, dynamic>?)?['ref'] as String?,
      beforeSha: json['before'] as String?,
      afterSha: json['after'] as String?,
      deploymentEnvironment:
          (((json['deployment_status'] as Map<String, dynamic>?)?['deployment']
                  as Map<String, dynamic>?)?['environment'] ??
              (json['deployment'] as Map<String, dynamic>?)?['environment'])
                  as String?,
      reviewRequestedByLogin:
          (json['review_requested_by'] as Map<String, dynamic>?)?['login']
              as String?,
    );
  }
}

/// A comment (issue body, timeline comment, review comment).
/// [issueNumber] is set for issue/PR body comments (reactions go
/// to `/issues/{n}/reactions`); [id] for actual comments
/// (`/issues/comments/{id}/reactions` or `/pulls/comments/{id}/reactions`).
class GhComment {
  final GhUserRef? author;
  final String? body;
  final DateTime? createdAt;
  final Map<String, int> reactions;
  final int? id;
  final int? issueNumber;
  final bool isReviewComment;

  const GhComment({
    this.author,
    this.body,
    this.createdAt,
    this.reactions = const {},
    this.id,
    this.issueNumber,
    this.isReviewComment = false,
  });

  factory GhComment.fromTimelineEvent(GhTimelineEvent e) => GhComment(
        author: e.actor,
        body: e.body,
        createdAt: e.createdAt,
        reactions: e.reactions,
        id: e.commentId,
        isReviewComment: e.isReviewComment,
      );
}

class GhReleaseAsset {
  final String name;
  final String downloadUrl;
  final int size;
  const GhReleaseAsset(
      {required this.name, required this.downloadUrl, this.size = 0});

  factory GhReleaseAsset.fromJson(Map<String, dynamic> json) =>
      GhReleaseAsset(
        name: json['name'] as String? ?? '',
        downloadUrl: json['browser_download_url'] as String? ?? '',
        size: json['size'] as int? ?? 0,
      );
}

class GhReleaseItem {
  final String? name;
  final String tagName;
  final String? body;
  final DateTime? publishedAt;
  final String htmlUrl;
  final GhUserRef? author;
  final List<GhReleaseAsset> assets;

  const GhReleaseItem({
    this.name,
    required this.tagName,
    this.body,
    this.publishedAt,
    required this.htmlUrl,
    this.author,
    this.assets = const [],
  });

  factory GhReleaseItem.fromJson(Map<String, dynamic> json) => GhReleaseItem(
        name: json['name'] as String?,
        tagName: json['tag_name'] as String? ?? '',
        body: json['body'] as String?,
        publishedAt: _dt(json['published_at'] ?? json['created_at']),
        htmlUrl: json['html_url'] as String? ?? '',
        author: json['author'] == null
            ? null
            : GhUserRef.fromJson(json['author'] as Map<String, dynamic>),
        assets: (json['assets'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(GhReleaseAsset.fromJson)
            .toList(),
      );
}

class GhCommitItem {
  final String sha;
  final String message;
  final String? authorName;
  final DateTime? date;
  final GhUserRef? author;
  final String htmlUrl;

  const GhCommitItem({
    required this.sha,
    required this.message,
    this.authorName,
    this.date,
    this.author,
    required this.htmlUrl,
  });

  factory GhCommitItem.fromJson(Map<String, dynamic> json) {
    final commit = json['commit'] as Map<String, dynamic>? ?? const {};
    final commitAuthor = commit['author'] as Map<String, dynamic>? ?? const {};
    return GhCommitItem(
      sha: json['sha'] as String? ?? '',
      message: commit['message'] as String? ?? '',
      authorName: commitAuthor['name'] as String?,
      date: _dt(commitAuthor['date']),
      author: json['author'] == null
          ? null
          : GhUserRef.fromJson(json['author'] as Map<String, dynamic>),
      htmlUrl: json['html_url'] as String? ?? '',
    );
  }
}

class GhRepoItem {
  final String name;
  final String fullName;
  final GhUserRef owner;
  final String? description;
  final int starCount;
  final int forkCount;
  final String? languageName;
  final bool isPrivate;
  final bool isFork;
  final DateTime? updatedAt;
  final String htmlUrl;

  const GhRepoItem({
    required this.name,
    required this.fullName,
    required this.owner,
    this.description,
    this.starCount = 0,
    this.forkCount = 0,
    this.languageName,
    this.isPrivate = false,
    this.isFork = false,
    this.updatedAt,
    required this.htmlUrl,
  });

  String? get languageColor =>
      languageName == null ? null : gh.languageColors[languageName];

  factory GhRepoItem.fromJson(Map<String, dynamic> json) => GhRepoItem(
        name: json['name'] as String? ?? '',
        fullName: json['full_name'] as String? ?? '',
        owner: GhUserRef.fromJson(
            json['owner'] as Map<String, dynamic>? ?? const {}),
        description: json['description'] as String?,
        starCount: json['stargazers_count'] as int? ?? 0,
        forkCount: json['forks_count'] as int? ?? 0,
        languageName: json['language'] as String?,
        isPrivate: json['private'] as bool? ?? false,
        isFork: json['fork'] as bool? ?? false,
        updatedAt: _dt(json['updated_at']),
        htmlUrl: json['html_url'] as String? ?? '',
      );
}

class GhUserItem {
  final String login;
  final String? name;
  final String? avatarUrl;
  final String? bio;
  final String? company;
  final String? location;
  final DateTime? createdAt;
  final String htmlUrl;

  const GhUserItem({
    required this.login,
    this.name,
    this.avatarUrl,
    this.bio,
    this.company,
    this.location,
    this.createdAt,
    required this.htmlUrl,
  });

  factory GhUserItem.fromJson(Map<String, dynamic> json) => GhUserItem(
        login: json['login'] as String? ?? '',
        name: json['name'] as String?,
        avatarUrl: json['avatar_url'] as String?,
        bio: (json['bio'] ?? json['description']) as String?,
        company: json['company'] as String?,
        location: json['location'] as String?,
        createdAt: _dt(json['created_at']),
        htmlUrl: json['html_url'] as String? ?? '',
      );
}

/// User or organization profile (REST `/users/{login}` and `/user`).
/// [displayRepos] and [starredCount]/[viewerIsFollowing] are filled
/// in by the ViewModel (extra calls); [pinnedRepos] stays empty on
/// REST (there is no pinned-items endpoint) so the UI falls back
/// to popular repositories.
class GhUserProfile {
  final String login;
  final String? name;
  final String? avatarUrl;
  final String? bio;
  final String? company;
  final String? location;
  final String? email;
  final String? websiteUrl;
  final DateTime? createdAt;
  final String htmlUrl;
  final String type;
  final int publicRepos;
  final int followers;
  final int following;
  final int publicMembers;
  final int starredCount;
  final bool viewerIsFollowing;
  final bool viewerCanFollow;
  final List<GhRepoItem> displayRepos;

  const GhUserProfile({
    required this.login,
    this.name,
    this.avatarUrl,
    this.bio,
    this.company,
    this.location,
    this.email,
    this.websiteUrl,
    this.createdAt,
    required this.htmlUrl,
    this.type = 'User',
    this.publicRepos = 0,
    this.followers = 0,
    this.following = 0,
    this.publicMembers = 0,
    this.starredCount = 0,
    this.viewerIsFollowing = false,
    this.viewerCanFollow = false,
    this.displayRepos = const [],
  });

  bool get isOrganization => type == 'Organization';

  factory GhUserProfile.fromJson(Map<String, dynamic> json) => GhUserProfile(
        login: json['login'] as String? ?? '',
        name: json['name'] as String?,
        avatarUrl: json['avatar_url'] as String?,
        bio: (json['bio'] ?? json['description']) as String?,
        company: json['company'] as String?,
        location: json['location'] as String?,
        email: json['email'] as String?,
        websiteUrl: json['blog'] as String?,
        createdAt: _dt(json['created_at']),
        htmlUrl: json['html_url'] as String? ?? '',
        type: json['type'] as String? ?? 'User',
        publicRepos: json['public_repos'] as int? ?? 0,
        followers: json['followers'] as int? ?? 0,
        following: json['following'] as int? ?? 0,
        publicMembers: json['public_members'] as int? ?? 0,
      );

  GhUserProfile copyWith({bool? viewerIsFollowing}) => GhUserProfile(
        login: login,
        name: name,
        avatarUrl: avatarUrl,
        bio: bio,
        company: company,
        location: location,
        email: email,
        websiteUrl: websiteUrl,
        createdAt: createdAt,
        htmlUrl: htmlUrl,
        type: type,
        publicRepos: publicRepos,
        followers: followers,
        following: following,
        publicMembers: publicMembers,
        starredCount: starredCount,
        viewerIsFollowing: viewerIsFollowing ?? this.viewerIsFollowing,
        viewerCanFollow: viewerCanFollow,
        displayRepos: displayRepos,
      );
}

class GhLanguageSlice {
  final String name;
  final int size;
  const GhLanguageSlice({required this.name, required this.size});

  String? get color => gh.languageColors[name];
}

/// Repository detail (REST `/repos/{owner}/{name}` plus the extra
/// calls the ViewModel makes for counts/viewer state).
class GhRepoDetail {
  final GhUserRef owner;
  final String name;
  final String fullName;
  final String? description;
  final String? homepageUrl;
  final String defaultBranch;
  final String? licenseName;
  final String? licenseSpdxId;
  final bool hasIssuesEnabled;
  final bool isPrivate;
  final int watchersCount;
  final int stargazersCount;
  final int forksCount;
  final int issuesCount;
  final int pullRequestsCount;
  final int releasesCount;
  final int projectsCount;
  final List<String> topics;
  final String? primaryLanguage;
  final int sizeKb;
  final String htmlUrl;
  final String refName;
  final int commitsCount;
  final int refsCount;
  final List<String> branchNames;
  final List<GhLanguageSlice> languages;
  final int languagesTotal;
  GhSubscriptionState viewerSubscription;
  bool viewerHasStarred;

  GhRepoDetail({
    required this.owner,
    required this.name,
    required this.fullName,
    this.description,
    this.homepageUrl,
    required this.defaultBranch,
    this.licenseName,
    this.licenseSpdxId,
    this.hasIssuesEnabled = false,
    this.isPrivate = false,
    this.watchersCount = 0,
    this.stargazersCount = 0,
    this.forksCount = 0,
    this.issuesCount = 0,
    this.pullRequestsCount = 0,
    this.releasesCount = 0,
    this.projectsCount = 0,
    this.topics = const [],
    this.primaryLanguage,
    this.sizeKb = 0,
    required this.htmlUrl,
    String? refName,
    this.commitsCount = 0,
    this.refsCount = 0,
    this.branchNames = const [],
    this.languages = const [],
    this.languagesTotal = 0,
    this.viewerSubscription = GhSubscriptionState.unsubscribed,
    this.viewerHasStarred = false,
  }) : refName = refName ?? defaultBranch;

  factory GhRepoDetail.fromJson(Map<String, dynamic> json) {
    final license = json['license'] as Map<String, dynamic>?;
    return GhRepoDetail(
      owner: GhUserRef.fromJson(
          json['owner'] as Map<String, dynamic>? ?? const {}),
      name: json['name'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      description: json['description'] as String?,
      homepageUrl: json['homepage'] as String?,
      defaultBranch: json['default_branch'] as String? ?? 'main',
      licenseName: license?['name'] as String?,
      licenseSpdxId: license?['spdx_id'] as String?,
      hasIssuesEnabled: json['has_issues'] as bool? ?? false,
      isPrivate: json['private'] as bool? ?? false,
      watchersCount: json['watchers_count'] as int? ?? 0,
      stargazersCount: json['stargazers_count'] as int? ?? 0,
      forksCount: json['forks_count'] as int? ?? 0,
      topics: (json['topics'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
      primaryLanguage: json['language'] as String?,
      sizeKb: json['size'] as int? ?? 0,
      htmlUrl: json['html_url'] as String? ?? '',
    );
  }
}

class GhGistFile {
  final String filename;
  final String? language;
  final String? type;
  final int? size;
  final String? rawUrl;
  final String? content;

  const GhGistFile({
    required this.filename,
    this.language,
    this.type,
    this.size,
    this.rawUrl,
    this.content,
  });

  factory GhGistFile.fromJson(Map<String, dynamic> json) => GhGistFile(
        filename: json['filename'] as String? ?? '',
        language: json['language'] as String?,
        type: json['type'] as String?,
        size: json['size'] as int?,
        rawUrl: json['raw_url'] as String?,
        content: json['content'] as String?,
      );
}

class GhGistItem {
  final String id;
  final String? description;
  final Map<String, GhGistFile> files;
  final GhUserRef? owner;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String htmlUrl;

  const GhGistItem({
    required this.id,
    this.description,
    this.files = const {},
    this.owner,
    this.createdAt,
    this.updatedAt,
    required this.htmlUrl,
  });

  factory GhGistItem.fromJson(Map<String, dynamic> json) {
    final files = <String, GhGistFile>{};
    final rawFiles = json['files'] as Map<String, dynamic>? ?? const {};
    rawFiles.forEach((key, value) {
      if (value is Map<String, dynamic>) files[key] = GhGistFile.fromJson(value);
    });
    return GhGistItem(
      id: json['id'] as String? ?? '',
      description: json['description'] as String?,
      files: files,
      owner: json['owner'] == null
          ? null
          : GhUserRef.fromJson(json['owner'] as Map<String, dynamic>),
      createdAt: _dt(json['created_at']),
      updatedAt: _dt(json['updated_at']),
      htmlUrl: json['html_url'] as String? ?? '',
    );
  }
}
