import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:flutter_application_peliculas202601/screens/login_screen.dart';
import 'package:flutter_application_peliculas202601/services/auth_service.dart';
import 'package:flutter_application_peliculas202601/services/fcm_service.dart';
import 'package:flutter_application_peliculas202601/main.dart';

class _FakeAuthService extends AuthService {
  @override
  Future<bool> isLoggedIn() async => false;
}

void main() {
  testWidgets('MyApp shows login when user is not authenticated', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthService>(
        create: (_) => _FakeAuthService(),
        child: MyApp(fcmService: FcmService()),
      ),
    );

    await tester.pump();

    expect(find.byType(MyApp), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
