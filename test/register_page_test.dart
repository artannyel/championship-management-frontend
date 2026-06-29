import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:championship_management/src/features/auth/domain/entities/user.dart';
import 'package:championship_management/src/features/auth/domain/entities/player_profile.dart';
import 'package:championship_management/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:championship_management/src/features/auth/presentation/controllers/auth_state_notifier.dart';
import 'package:championship_management/src/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:championship_management/src/features/auth/presentation/pages/register_page.dart';

class MockAuthRepository implements AuthRepository {
  bool registerCalled = false;
  Completer<User>? registerCompleter;
  String? registeredRole;
  String? registeredBirthDate;

  @override
  Future<User?> getCachedUser() async => null;

  @override
  Future<String?> getCachedToken() async => null;

  @override
  Future<User> login({required String email, required String password}) async {
    throw UnimplementedError();
  }

  @override
  Future<User> register({
    required String name,
    required String email,
    required String username,
    required String birthDate,
    required String password,
    required String passwordConfirmation,
    required String role,
    String? profilePhotoPath,
  }) async {
    registerCalled = true;
    registeredRole = role;
    registeredBirthDate = birthDate;
    if (registerCompleter != null) {
      return registerCompleter!.future;
    }
    return const User(id: 1, name: 'Test', email: 'test@email.com', username: 'test', roles: ['player']);
  }

  @override
  Future<void> logout() async {}

  @override
  Future<PlayerProfile> getPlayerProfile(int id) async {
    throw UnimplementedError();
  }
}

void main() {
  testWidgets('RegisterPage renders all inputs, validates them, and registers defaulting to player role', (WidgetTester tester) async {
    // Set viewport to avoid overflow and off-screen button issues
    tester.binding.window.physicalSizeTestValue = const Size(1200, 2000);
    tester.binding.window.devicePixelRatioTestValue = 1.0;
    
    addTearDown(() {
      tester.binding.window.clearPhysicalSizeTestValue();
      tester.binding.window.clearDevicePixelRatioTestValue();
    });

    final mockRepo = MockAuthRepository();
    final router = GoRouter(
      initialLocation: '/register',
      routes: [
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterPage(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(0.8),
            ),
            child: child!,
          ),
        ),
      ),
    );

    // Verify Title and photo selector exists in pt_BR
    expect(find.text('Criar Conta'), findsOneWidget);
    expect(find.text('Selecionar foto de perfil'), findsOneWidget);

    // Verify Fields exist (6 fields: name, email, username, birth date, password, confirm password)
    expect(find.byType(TextFormField), findsNWidgets(6));

    final registerBtn = find.widgetWithText(ElevatedButton, 'Cadastrar');
    await tester.ensureVisible(registerBtn);
    await tester.tap(registerBtn);
    await tester.pumpAndSettle();

    // Verify error validators are triggered in pt_BR
    expect(find.text('Este campo é obrigatório.'), findsNWidgets(6));

    // Fill in invalid email, invalid username and short password
    await tester.enterText(find.byType(TextFormField).at(0), 'Cristiano');
    await tester.enterText(find.byType(TextFormField).at(1), 'invalidemail');
    await tester.enterText(find.byType(TextFormField).at(2), 'invalid user');
    await tester.enterText(find.byType(TextFormField).at(4), 'short');
    await tester.enterText(find.byType(TextFormField).at(5), 'diffpwd');

    await tester.ensureVisible(registerBtn);
    await tester.tap(registerBtn);
    await tester.pumpAndSettle();

    expect(find.text('Por favor, insira um e-mail válido.'), findsOneWidget);
    expect(find.text('O nome de usuário deve conter apenas letras, números, hífen ou underline (sem espaços).'), findsOneWidget);
    expect(find.text('A senha deve ter pelo menos 8 caracteres.'), findsOneWidget);
    expect(find.text('As senhas não coincidem.'), findsOneWidget);

    // Verify Role Selector is NOT present in UI anymore
    expect(find.text('Player'), findsNothing);
    expect(find.text('Manager'), findsNothing);
    expect(find.text('Select Desired Role'), findsNothing);
  });

  testWidgets('RegisterPage shows loading indicator and disables fields while loading', (WidgetTester tester) async {
    tester.binding.window.physicalSizeTestValue = const Size(1200, 2000);
    tester.binding.window.devicePixelRatioTestValue = 1.0;
    
    addTearDown(() {
      tester.binding.window.clearPhysicalSizeTestValue();
      tester.binding.window.clearDevicePixelRatioTestValue();
    });

    final mockRepo = MockAuthRepository();
    mockRepo.registerCompleter = Completer<User>();

    final router = GoRouter(
      initialLocation: '/register',
      routes: [
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterPage(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(0.8),
            ),
            child: child!,
          ),
        ),
      ),
    );

    // Fill in valid details
    await tester.enterText(find.byType(TextFormField).at(0), 'Cristiano Ronaldo');
    await tester.enterText(find.byType(TextFormField).at(1), 'cr7@real.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'cr7_official');
    
    // Pre-fill birth date directly
    final birthDateField = tester.widget<TextFormField>(find.byType(TextFormField).at(3));
    birthDateField.controller?.text = '05/02/1985';
    
    await tester.enterText(find.byType(TextFormField).at(4), 'password123');
    await tester.enterText(find.byType(TextFormField).at(5), 'password123');

    final registerBtn = find.widgetWithText(ElevatedButton, 'Cadastrar');
    await tester.ensureVisible(registerBtn);
    await tester.tap(registerBtn);
    await tester.pump(); // Start request

    // Verify loading indicator is displayed in the register button
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Verify text fields are disabled
    final nameField = tester.widget<TextFormField>(find.byType(TextFormField).at(0));
    expect(nameField.enabled, isFalse);

    // Resolve the registration request
    mockRepo.registerCompleter!.complete(const User(id: 1, name: 'Cristiano', email: 'cr7@real.com', username: 'cr7_official', roles: ['player']));
    await tester.pumpAndSettle();

    // Loading should be finished
    expect(find.byType(CircularProgressIndicator), findsNothing);

    // Verify it submitted defaulting to player role
    expect(mockRepo.registerCalled, isTrue);
    expect(mockRepo.registeredRole, 'player');
    expect(mockRepo.registeredBirthDate, '1985-02-05');
  });

  testWidgets('RegisterPage profile photo validation allows up to 10MB and validates file extension case-insensitively', (WidgetTester tester) async {
    tester.binding.window.physicalSizeTestValue = const Size(1200, 2000);
    tester.binding.window.devicePixelRatioTestValue = 1.0;
    
    addTearDown(() {
      tester.binding.window.clearPhysicalSizeTestValue();
      tester.binding.window.clearDevicePixelRatioTestValue();
    });

    final mockRepo = MockAuthRepository();
    final mockPicker = MockImagePickerPlatform();
    ImagePickerPlatform.instance = mockPicker;

    final router = GoRouter(
      initialLocation: '/register',
      routes: [
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterPage(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: MaterialApp.router(
          routerConfig: router,
        ),
      ),
    );

    // 1. Test picker allows up to 10MB (9.9MB should succeed)
    mockPicker.pickedFile = MockXFile('photo.jpg', length: 9900000);
    await tester.tap(find.text('Selecionar foto de perfil'));
    await tester.pumpAndSettle();

    expect(find.text('Foto selecionada com sucesso.'), findsOneWidget);

    // 2. Test picker rejects over 10MB (10.1MB should fail)
    ScaffoldMessenger.of(tester.element(find.byType(RegisterPage))).clearSnackBars();
    await tester.pump();
    mockPicker.pickedFile = MockXFile('too_large.jpg', length: 11000000);
    await tester.tap(find.text('Alterar foto'));
    await tester.pumpAndSettle();

    expect(find.text('Não foi possível carregar a imagem. Certifique-se de que é um formato válido (JPG, PNG, HEIC) e menor que 10MB.'), findsOneWidget);

    // 3. Test case-insensitive HEIC extension (.HEIC) and preview safety check
    ScaffoldMessenger.of(tester.element(find.byType(RegisterPage))).clearSnackBars();
    await tester.pump();
    mockPicker.pickedFile = MockXFile('photo.HEIC', length: 5 * 1024 * 1024);
    await tester.tap(find.text('Alterar foto'));
    await tester.pumpAndSettle();

    expect(find.text('Foto selecionada com sucesso.'), findsOneWidget);

    // Since we now dynamically attempt to render the image, verify that the Image widget is present
    final imageFinder = find.byType(Image);
    expect(imageFinder, findsOneWidget);

    // Verify the errorBuilder returns the fallback Icon
    final imageWidget = tester.widget<Image>(imageFinder);
    expect(imageWidget.errorBuilder, isNotNull);
    final fallbackWidget = imageWidget.errorBuilder!(
      tester.element(imageFinder),
      Exception('Failed to decode HEIC'),
      StackTrace.empty,
    );
    expect(fallbackWidget, isA<Icon>());
    expect((fallbackWidget as Icon).icon, Icons.image);
  });
}

class MockImagePickerPlatform extends ImagePickerPlatform {
  XFile? pickedFile;
  bool shouldThrow = false;

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions? options,
  }) async {
    if (shouldThrow) throw Exception('Picker error');
    return pickedFile;
  }

  @override
  Future<XFile?> getImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
  }) async {
    if (shouldThrow) throw Exception('Picker error');
    return pickedFile;
  }
}

class MockXFile extends XFile {
  final int _length;
  MockXFile(super.path, {required int length}) : _length = length;

  @override
  Future<int> length() async => _length;
}
