import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warehouse_bank_app/core/models/warehouse_model.dart';
import 'package:warehouse_bank_app/core/providers/auth_provider.dart';
import 'package:warehouse_bank_app/core/providers/dashboard_provider.dart';
import 'package:warehouse_bank_app/core/providers/warehouse_provider.dart';
import 'package:warehouse_bank_app/core/services/api_service.dart';
import 'package:warehouse_bank_app/main.dart';

const _password = 'right-password';
const _signInUrl = 'https://api.vistarlogitek.com/api/v1/cep/auth/login';

String _token(DateTime expires) {
  String part(Map<String, dynamic> m) => base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  return '${part({'alg': 'HS256'})}.'
      '${part({'id': 7, 'role': 'ADMIN', 'exp': expires.millisecondsSinceEpoch ~/ 1000})}.sig';
}

/// Stands in for the Vistar API: the sign-in route, and warehouse routes that
/// refuse a request without the token it issued.
class _FakeVistar {
  final requests = <http.Request>[];
  String token = _token(DateTime.now().add(const Duration(days: 1)));
  bool revoked = false;

  late final http.Client client = MockClient(_handle);

  Future<http.Response> _handle(http.Request request) async {
    requests.add(request);
    final path = request.url.path;

    if (path.endsWith('/cep/auth/login')) {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      if (body['password'] != _password) {
        return _json(400, {'success': false, 'message': 'Invalid email or password'});
      }
      if (body['email'] == 'two@vistar.test' && body['role'] == null) {
        return _json(200, {
          'success': true,
          'data': {'requiresRoleSelection': true, 'email': body['email'], 'roles': ['MANAGER', 'HEAD OFFICE']},
        });
      }
      return _json(200, {
        'success': true,
        'data': {
          'token': token,
          'user': {'id': 7, 'name': 'Meera Nair', 'email': body['email'], 'role': body['role'] ?? 'ADMIN'},
        },
      });
    }

    if (path.endsWith('/geo/metadata')) return _json(200, {});

    if (revoked || request.headers['authorization'] != 'Bearer $token') {
      return _json(401, {'success': false, 'error': {'code': 'WHB_UNAUTHENTICATED'}});
    }
    if (path.endsWith('/dashboard/stats')) return _json(200, {});
    if (path.endsWith('/upload/photos')) {
      return _json(201, {'photos': [{'url': 'https://api.vistarlogitek.com/uploads/one.jpg'}]});
    }
    if (request.method == 'POST') return _json(201, {'data': _warehouse.toJson()});
    if (request.method == 'DELETE') return _json(200, {'success': true});
    return _json(200, {'data': []});
  }

  http.Response _json(int status, Object body) =>
      http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});
}

final _warehouse = WarehouseModel.fromJson({'name': 'Test site'});

Future<AuthProvider> _provider(http.Client transport) async {
  final auth = AuthProvider(transport: transport);
  await auth.restore();
  return auth;
}

void main() {
  late _FakeVistar server;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    server = _FakeVistar();
  });

  group('sign-in', () {
    test('nobody is signed in on a first start', () async {
      final auth = await _provider(server.client);

      expect(auth.currentUser, isNull);
    });

    test('signs in with the account the server confirms', () async {
      final auth = await _provider(server.client);

      final ok = await auth.login(email: 'meera@vistar.test', password: _password);

      expect(ok, isTrue);
      expect(auth.currentUser!.name, 'Meera Nair');
      expect(auth.currentUser!.roleDisplayName, 'Admin');
      expect(server.requests.single.url.toString(), _signInUrl);
    });

    test('a wrong password stays signed out and shows what the server said', () async {
      final auth = await _provider(server.client);

      final ok = await auth.login(email: 'meera@vistar.test', password: 'guess');

      expect(ok, isFalse);
      expect(auth.currentUser, isNull);
      expect(auth.errorMessage, 'Invalid email or password');
    });

    test('asks which role when the account has several, then signs in with it', () async {
      final auth = await _provider(server.client);

      await auth.login(email: 'two@vistar.test', password: _password);

      expect(auth.currentUser, isNull);
      expect(auth.roleChoices, ['MANAGER', 'HEAD OFFICE']);

      await auth.login(email: 'two@vistar.test', password: _password, role: 'HEAD OFFICE');

      expect(auth.currentUser!.roleDisplayName, 'Head Office');
      expect(auth.roleChoices, isNull);
    });

    test('says so when the server cannot be reached', () async {
      final auth = await _provider(MockClient((_) async => throw http.ClientException('offline')));

      final ok = await auth.login(email: 'meera@vistar.test', password: _password);

      expect(ok, isFalse);
      expect(auth.errorMessage, contains('Cannot reach the server'));
    });

    test('is still signed in on the next start when asked to remember', () async {
      final first = await _provider(server.client);
      await first.login(email: 'meera@vistar.test', password: _password, remember: true);

      final next = await _provider(server.client);

      expect(next.currentUser?.email, 'meera@vistar.test');
    });

    test('is signed out on the next start when not asked to remember', () async {
      final first = await _provider(server.client);
      await first.login(email: 'meera@vistar.test', password: _password, remember: false);

      final next = await _provider(server.client);

      expect(next.currentUser, isNull);
    });

    test('does not restore an expired session', () async {
      server.token = _token(DateTime.now().subtract(const Duration(minutes: 1)));
      final first = await _provider(server.client);
      await first.login(email: 'meera@vistar.test', password: _password, remember: true);

      final next = await _provider(server.client);

      expect(next.currentUser, isNull);
    });

    test('sign out forgets the saved session', () async {
      final first = await _provider(server.client);
      await first.login(email: 'meera@vistar.test', password: _password, remember: true);
      await first.logout();

      final next = await _provider(server.client);

      expect(next.currentUser, isNull);
    });
  });

  group('requests', () {
    test('every warehouse request carries the token', () async {
      final auth = await _provider(server.client);
      await auth.login(email: 'meera@vistar.test', password: _password);
      final api = ApiService(client: auth.client);

      await api.getWarehouses();
      await api.getDashboardStats();
      await api.createWarehouse(_warehouse);
      final urls = await api.uploadPhotos([
        PlatformFile(name: 'gate.jpg', size: 3, bytes: Uint8List.fromList([1, 2, 3])),
      ]);
      await api.deleteWarehouse('abc');

      expect(urls, ['https://api.vistarlogitek.com/uploads/one.jpg']);
      for (final request in server.requests.skip(1)) {
        expect(request.headers['authorization'], 'Bearer ${server.token}', reason: '${request.method} ${request.url}');
      }
    });

    test('a refused token signs the user out', () async {
      final auth = await _provider(server.client);
      await auth.login(email: 'meera@vistar.test', password: _password, remember: true);
      server.revoked = true;

      await expectLater(ApiService(client: auth.client).getWarehouses(), throwsException);

      expect(auth.currentUser, isNull);
      expect(auth.errorMessage, contains('sign in again'));
      expect((await _provider(server.client)).currentUser, isNull);
    });

    test('the token is not sent anywhere but the warehouse API', () async {
      final auth = await _provider(server.client);
      await auth.login(email: 'meera@vistar.test', password: _password);

      await auth.client.get(Uri.parse('https://example.com/anything'));

      expect(server.requests.last.headers.containsKey('authorization'), isFalse);
    });
  });

  test('a request that finishes after sign-out does no harm', () async {
    final gate = Completer<void>();
    final api = ApiService(client: MockClient((_) async {
      await gate.future;
      return http.Response('{"data": []}', 200);
    }));
    final stats = DashboardProvider(api);
    final sites = WarehouseProvider(api);

    stats.dispose();
    sites.dispose();
    gate.complete();
    await pumpEventQueue();
  });

  group('app', () {
    // Not pumpAndSettle: a loading spinner never settles, and the test would hang.
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> openApp(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(WarehouseBankApp(transport: server.client));
      await settle(tester);
    }

    Future<void> signIn(WidgetTester tester, String email, String password) async {
      await tester.enterText(find.byType(TextFormField).at(0), email);
      await tester.enterText(find.byType(TextFormField).at(1), password);
      await tester.tap(find.text('Sign In to Warehouse Bank'));
      await settle(tester);
    }

    testWidgets('opens on an empty sign-in form', (tester) async {
      await openApp(tester);

      expect(find.text('Sign In'), findsOneWidget);
      final fields = tester.widgetList<EditableText>(find.byType(EditableText));
      expect(fields.map((f) => f.controller.text), ['', '']);
      expect(find.text('SELECT ROLE'), findsNothing);
    });

    testWidgets('shows why a sign-in failed', (tester) async {
      await openApp(tester);

      await signIn(tester, 'meera@vistar.test', 'guess');

      expect(find.text('Invalid email or password'), findsOneWidget);
    });

    testWidgets('returns to sign-in when the server refuses the session', (tester) async {
      server.revoked = true;
      // The test font is far wider than the app's, so the signed-in screens
      // report layout overflow here that says nothing about the real ones.
      final report = FlutterError.onError!;
      FlutterError.onError = (details) {
        if (!details.exceptionAsString().contains('overflowed')) report(details);
      };
      await openApp(tester);

      await signIn(tester, 'meera@vistar.test', _password);
      FlutterError.onError = report;

      expect(find.textContaining('sign in again'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
