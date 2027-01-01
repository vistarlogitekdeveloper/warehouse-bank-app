import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:warehouse_bank_app/core/services/api_service.dart';

// The first bytes of each format: what a file is, whatever it is called.
const _jpeg = [0xFF, 0xD8, 0xFF, 0xE0, 0, 0x10, 0x4A, 0x46, 0x49, 0x46, 0, 1];
const _png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 0x0D];
const _webp = [0x52, 0x49, 0x46, 0x46, 0x24, 0, 0, 0, 0x57, 0x45, 0x42, 0x50];

PlatformFile _file(String name, List<int> bytes) =>
    PlatformFile(name: name, size: bytes.length, bytes: Uint8List.fromList(bytes));

/// Stands in for the upload route and its one rule: every part must say it is
/// an image, or the whole request is refused with 415.
class _FakeUpload {
  final sentTypes = <String>[];
  (int, String)? refuseWith;

  Future<T> run<T>(Future<T> Function(ApiService api) body) =>
      http.runWithClient(() => body(ApiService()), () => MockClient(_handle));

  Future<http.Response> _handle(http.Request request) async {
    final types = RegExp(r'content-type: ([^\r\n]+)\r\ncontent-disposition: form-data; name="photos"')
        .allMatches(latin1.decode(request.bodyBytes))
        .map((m) => m[1]!)
        .toList();
    sentTypes.addAll(types);

    final refusal = refuseWith ??
        (types.every((t) => t.startsWith('image/')) ? null : (415, 'Only image files are allowed'));
    if (refusal != null) {
      return http.Response(
        jsonEncode({'success': false, 'error': {'code': 'X', 'message': refusal.$2}}),
        refusal.$1,
      );
    }
    return http.Response(
      jsonEncode({
        'photos': [
          for (var i = 0; i < types.length; i++) {'url': 'https://files.test/photo-$i'},
        ],
      }),
      201,
    );
  }
}

void main() {
  late _FakeUpload server;

  setUp(() => server = _FakeUpload());

  test('each photo is sent as the kind of image it is', () async {
    await server.run((api) => api.uploadPhotos([
          _file('gate.jpg', _jpeg),
          _file('floor.png', _png),
          _file('dock.webp', _webp),
        ]));

    expect(server.sentTypes, ['image/jpeg', 'image/png', 'image/webp']);
  });

  test('a photo without a usable file name is still recognised', () async {
    await server.run((api) => api.uploadPhotos([_file('IMG_0001', _jpeg)]));

    expect(server.sentTypes, ['image/jpeg']);
  });

  test('returns where the server saved the files, not the pictures themselves', () async {
    final urls = await server.run((api) => api.uploadPhotos([_file('gate.jpg', _jpeg)]));

    expect(urls, ['https://files.test/photo-0']);
  });

  test('a refused upload is reported in the server\'s words', () async {
    server.refuseWith = (413, 'Each photo must be 10 MB or smaller.');

    await expectLater(
      server.run((api) => api.uploadPhotos([_file('gate.jpg', _jpeg)])),
      throwsA(predicate((e) => '$e' == 'Each photo must be 10 MB or smaller.')),
    );
  });

  test('an unreachable server is reported, not papered over', () async {
    await expectLater(
      http.runWithClient(
        () => ApiService().uploadPhotos([_file('gate.jpg', _jpeg)]),
        () => MockClient((_) async => throw http.ClientException('offline')),
      ),
      throwsA(predicate((e) => '$e'.contains('Cannot reach the server'))),
    );
  });
}
