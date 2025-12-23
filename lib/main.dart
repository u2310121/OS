import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:term_project/Socket_service/auth_provider.dart';
import 'package:term_project/Socket_service/auth_service.dart';
import 'package:term_project/config/socket_client.dart';
import 'package:term_project/login/login_page.dart';
import 'package:term_project/Screens/role_router.dart';
import 'package:term_project/config/server_config.dart'; // <-- import

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize socket client using ServerConfig
  final socketClient = SocketClient();

  await socketClient.connect(
    host: '${ServerConfig.host}',
    port: ServerConfig.port,
  );

  runApp(
    MultiProvider(
      providers: [
        Provider<SocketClient>.value(value: socketClient),
        Provider<AuthService>(create: (_) => AuthService(socketClient)),
        ChangeNotifierProvider<AuthProvider>(
          create: (context) => AuthProvider(context.read<AuthService>()),
        ),
      ],
      child: const UniversityPortalApp(),
    ),
  );
}

class UniversityPortalApp extends StatelessWidget {
  const UniversityPortalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'University Educational Portal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return auth.isLoggedIn ? const RoleRouter() : const LoginPage();
        },
      ),
    );
  }
}
