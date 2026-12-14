import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podcast_ai/data/music/audius_music_repository.dart';
import 'package:podcast_ai/domain/catalog/catalog.dart';
import 'package:podcast_ai/presentation/search/search_model.dart';

/// Checks full-stream mapping and suppression of stale music results.
void main() {
  test(
    'Audius search maps only eligible public tracks to full streams',
    () async {
      final client = Dio();
      addTearDown(client.close);
      client.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            expect(request.uri.queryParameters['query'], 'jazz');
            final public = {
              'id': 'a1B2',
              'title': 'A track',
              'is_streamable': true,
              'genre': 'Jazz',
              'user': {'name': 'Artist'},
            };
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: request,
                statusCode: 200,
                data: jsonDecode(
                  jsonEncode({
                    'data': [
                      public,
                      {...public, 'id': 'private', 'is_stream_gated': true},
                      {
                        ...public,
                        'id': 'explicit',
                        'parental_warning_type': 'Explicit',
                      },
                      {
                        ...public,
                        'id': 'unavailable',
                        'access': {'stream': false},
                      },
                    ],
                  }),
                ) as Map<String, dynamic>,
              ),
            );
          },
        ),
      );

      final tracks = await AudiusMusicRepository(client).search('jazz');
      expect(tracks, hasLength(1));
      expect(tracks.single.genre, 'Jazz');
      expect(tracks.single.creator, 'Artist');
      expect(
        tracks.single.audioUrl.toString(),
        'https://api.audius.co/v1/tracks/a1B2/stream',
      );
    },
  );

  testWidgets('a changed filter discards pending music search results', (
    tester,
  ) async {
    final client = Dio();
    addTearDown(client.close);
    var requests = 0;
    client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          requests++;
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: request,
              statusCode: 200,
              data: {'data': []},
            ),
          );
        },
      ),
    );
    final model = SearchModel(
      Catalog([]),
      music: AudiusMusicRepository(client),
    );
    addTearDown(model.dispose);
    model.setQuery('jazz');
    expect(model.musicLoading, isTrue);
    model.select(SearchFilter.podcasts);
    await tester.pump(const Duration(milliseconds: 400));
    expect(requests, 0);
    expect(model.musicLoading, isFalse);
    model.select(SearchFilter.music);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(requests, 1);
    expect(model.musicLoading, isFalse);
  });
}
