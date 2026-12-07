/// Firebase Cloud Messaging (HTTP v1) — service account fields used by
/// [FcmNotificationService].
///
/// Same project credentials as the REVOI mobile app (`revoi_tech`).
class FcmConfig {
  static const String projectId = 'revoitech-1bbb2';

  static const String clientEmail =
      'firebase-adminsdk-fbsvc@revoitech-1bbb2.iam.gserviceaccount.com';

  /// Must match the `private_key_id` field in the service account JSON.
  static const String privateKeyId = '8c2b8a6c114c8092fe7f8519e10873572f6dcda4';

  /// PEM string including BEGIN/END PRIVATE KEY markers.
  static const String privateKey =
      '-----BEGIN PRIVATE KEY-----\n'
      'MIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQDbmhA23Hxz+3yJ\n'
      'rSpw7KkhXZYnvzJDftCnT97hKtxc6hxiC4xUsdKlAjfAj4P+XjdyhLG4rtHg2oGq\n'
      'e1HYqn6lZKeaT7s3gqdhEhIelCpI0VdwkoLH+gjbGAVh6F7Gt+bcSY5uvD42HMFL\n'
      'VOrchdW0NGSK6PMe16bQnDwS8UEgOqp8xXJpvnoHOzRP4rg/W4MWDIli0OSGYo2p\n'
      '4glsAQIXb5CLBFI46KUrUSLxbWuTZjozcxy/dhf9op46t3hFPdAtUh2VyA56pHZH\n'
      'nfIFiAudK9rw6Psg8s3ULw9c7Opgu/z6mIus7xjtE7Y9k81bwQ+HH5tGDAa6Vhff\n'
      '2RJGYFlLAgMBAAECggEAOflWvX0A2Ae07Y3LLgu0bMwNp4mYxevVPs5dqzkK+vaN\n'
      'Lq8YyYU2dHx85nec44rQ/YkdeAGjA8b7w1uSFG6SR6ymeJ0C8lkqQfyozuzTquyl\n'
      'NmFfaFbQfrK9PQdA+hoztsUudnp4vAVkXDRbWoN0kwHf5zIveN16uwj77Q5G4LBO\n'
      '67NqH3BSrIrWv9ty4jzJRdcWhIeX0Gomq2UNqE+5iywOg0cpt+ZybHDlDEbvY3iB\n'
      'CW0sXjvia7pB9o1WvPuwmUeO7dbervQrIqc/TM6PPidY8+If1WlGmZnL0lgq+jD/\n'
      'tMHnWCxqskLuUoTrgGC+vFvV+5RM58JhxDTqVrl7wQKBgQD1t86QZNtrjntOBU18\n'
      'Kc0waBg78f9GDETkqDOCPRyna8K4KVq25BILPUcNyD3VNXxtkAi7Ut5gVZsJtGMv\n'
      'RayO5mxgJriMARMu8RwN1UJRK++vcnkvtqlTmiRfiGQfJBei3EmIYZsWqz5HD3X4\n'
      '2OSWwoEOrqI7+pDsug9oqDmaQQKBgQDkyn5HrhHgyi5yVDoudDajqm9QhECUYNvh\n'
      'qzGG+l+4qpJEpjRLJC9tPSxZ7pmKvuP4L2ibqCT59RgTSdCbjrdei3B/YRS5ncTj\n'
      'H9+XHQCMBdlKlcqrwBb6Jp9875b4s29vJ7PmkN4NxgXefKFLvlx+91kF8geWpmtx\n'
      'WQwVPMOYiwKBgQCuI9vi/Xd73HiKrLtjWYSv37X9Fd5iWGOi4YnPrVvXU0mmlrhR\n'
      'kYUwLfdjTxxzM/rA8ykdCPfMsh60XAFHCUvn4mnAIvD7V++ufvXw38imGks9vhUg\n'
      'uYV7WGyav+ClKUEPDKuYWgQ9ppL2bYCgIaavKZ2pOB6F/2giPSKae06HgQKBgHYK\n'
      't66Z8+Vryxz3sfEHyq0UoUwEgCFN/ARpxCrlAQARGVhL/E0MhV+yITDhNtzr8ki5\n'
      'hRpSXYmNV/eTrQqlTpx8CvXdi8jcypl4d27K6t5TojGmKSQF/pTf2oemQdldEtBh\n'
      'xqLd+YNXuO16lemzdJuZWJgFsL6cbHDVxbMrX6tTAoGAO9HrbEzgNgUQT4NbqmX0\n'
      'Pw9KdkV6tSxFHxaoXZ5Upbv9HN9UngA0LAd3N0PM5/5AtGBZxEKlDbcQbwlITUAA\n'
      'aEug9lMgpZfPKpuCugivNkEkLdBbF0Y/97P/Lqh3hOhR791RL256Qi+EGSS8IdhW\n'
      'JoLzSy+AuRxudTPAFd2tx8I=\n'
      '-----END PRIVATE KEY-----\n';

  static bool get isConfigured =>
      privateKeyId.trim().isNotEmpty && privateKey.trim().isNotEmpty;
}
