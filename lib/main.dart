import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get_it/get_it.dart';
import 'package:money_mate/core/localization/cubit/locale_cubit.dart';
import 'package:money_mate/core/router/app_router.dart';
import 'package:money_mate/core/theme/app_theme.dart';
import 'package:money_mate/core/theme/cubit/theme_cubit.dart';
import 'package:money_mate/features/auth/cubit/login_cubit.dart';
import 'package:money_mate/features/auth/cubit/signup_cubit.dart';
import 'package:money_mate/features/category/cubit/category_cubit.dart';
import 'package:money_mate/features/profile/cubit/profile_cubit.dart';
import 'package:money_mate/features/transactions/cubit/add_transaction_cubit.dart';
import 'package:money_mate/features/transactions/cubit/transactions_cubit.dart';
import 'package:money_mate/firebase_options.dart';
import 'package:money_mate/services/auth_service.dart';
import 'package:money_mate/services/category_service.dart';
import 'package:money_mate/services/demo_service.dart';
import 'package:money_mate/services/transaction_service.dart';
import 'package:money_mate/services/user_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sl = GetIt.instance;
Future<void> setupLocator() async {
  // Local storage
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  // Firebase
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  // Services
  sl.registerLazySingleton(
    () => UserService(
      firestore: sl<FirebaseFirestore>(),
      firebaseAuth: sl<FirebaseAuth>(),
    ),
  );
  sl.registerLazySingleton(() => AuthService(firebaseAuth: sl<FirebaseAuth>()));
  sl.registerLazySingleton<CategoryService>(
    () => CategoryService(
      auth: sl<FirebaseAuth>(),
      firestore: sl<FirebaseFirestore>(),
    ),
  );
  sl.registerLazySingleton<TransactionService>(
    () => TransactionService(
      firestore: sl<FirebaseFirestore>(),
      auth: sl<FirebaseAuth>(),
    ),
  );
  sl.registerLazySingleton<DemoDataService>(() => DemoDataService());
  // Cubit
  sl.registerLazySingleton<ThemeCubit>(
    () => ThemeCubit(sl<SharedPreferences>()),
  );
  sl.registerLazySingleton<LocaleCubit>(
    () => LocaleCubit(sl<SharedPreferences>()),
  );
  sl.registerFactory<SignUpCubit>(
    () => SignUpCubit(
      authService: sl<AuthService>(),
      userService: sl<UserService>(),
    ),
  );
  sl.registerFactory<LoginCubit>(
    () => LoginCubit(authService: sl<AuthService>()),
  );
  sl.registerFactory<CategoryCubit>(
    () =>
        CategoryCubit(categoryService: sl<CategoryService>())
          ..listenCategories(),
  );
  sl.registerFactory<AddTransactionCubit>(
    () => AddTransactionCubit(transactionService: sl<TransactionService>()),
  );
  sl.registerFactory<TransactionsCubit>(
    () => TransactionsCubit(
      transactionService: sl<TransactionService>(),
      authService: sl<AuthService>(),
    ),
  );
  sl.registerFactory<ProfileCubit>(
    () => ProfileCubit(
      userService: sl<UserService>(),
      authService: sl<AuthService>(),
    ),
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await setupLocator();
  runApp(const Main());
}

class Main extends StatelessWidget {
  const Main({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ThemeCubit>()),
        BlocProvider(create: (_) => sl<LocaleCubit>()),
        BlocProvider(lazy: false, create: (context) => sl<TransactionsCubit>()),

        BlocProvider(lazy: false, create: (_) => sl<ProfileCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return BlocBuilder<LocaleCubit, Locale>(
            builder: (context, locale) {
              return MaterialApp.router(
                routerConfig: AppRouter.router,
                title: 'Money Mate',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeMode,
                locale: locale,
                supportedLocales: const [Locale('my'), Locale('en')],
                localizationsDelegates: const [
                  GlobalMaterialLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                ],
              );
            },
          );
        },
      ),
    );
  }
}
