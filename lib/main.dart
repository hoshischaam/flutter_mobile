import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'pages/login_page.dart';
import 'pages/saldo_pln_page.dart';
import 'providers/saldo_provider.dart';
import 'providers/auth_provider.dart';
import 'services/api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID');

  Intl.defaultLocale = 'id_ID';

  final apiService = await ApiService.create();
  final authProvider = AuthProvider(apiService);

  await authProvider.checkAuthStatus(); //cek login user

  runApp(MyApp(apiService: apiService, authProvider: authProvider));
}

class MyApp extends StatelessWidget {
  final ApiService apiService;
  final AuthProvider authProvider;

  const MyApp({
    super.key,
    required this.apiService,
    required this.authProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider(create: (context) => SaldoProvider(apiService)),
        Provider.value(value: apiService),
      ],
      child: MaterialApp(
        title: 'Saldo PLN Mobile',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          fontFamily: 'NunitoSans',
          visualDensity: VisualDensity.adaptivePlatformDensity,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
          ),
        ),
        home: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            if (auth.isAuthenticated) {
              return const SaldoPlnPage();
            } else {
              return const LoginPage();
            }
          },
        ),
      ),
    );
  }
}
