import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:thogai/core/themes/ThemeProvider.dart';
import 'package:thogai/features/Budget/bloc/budget_bloc.dart';
import 'package:thogai/features/Budget/bloc/budget_event.dart';
import 'package:thogai/repository/budget_repository.dart';
import 'core/themes/app_theme.dart';

import 'routes/app_routes.dart';
import 'package:thogai/models/transaction_model.dart';
import 'package:thogai/features/transactions/view/edit_transaction_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => BudgetBloc(
            budgetRepository: BudgetRepository(),
          )..add(LoadBudget()),
        ),
        BlocProvider(
          create: (_) => ThemeCubit(),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'Thogai',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            initialRoute: AppRoutes.splash,
            routes: AppRoutes.routes,
            onGenerateRoute: (settings) {
              switch (settings.name) {
                case AppRoutes.editTransaction:
                  final transaction = settings.arguments;
                  if (transaction is TransactionModel) {
                    return MaterialPageRoute(
                      builder: (context) => EditTransactionScreen(transaction: transaction),
                    );
                  }
                  return MaterialPageRoute(
                    builder: (context) => const Scaffold(
                      body: Center(
                        child: Text('Error: Missing transaction data for editing.'),
                      ),
                    ),
                  );
                default:
                  return null;
              }
            },
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
