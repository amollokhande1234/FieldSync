import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'data/datasources/visit_database.dart';
import 'data/datasources/visit_api.dart';
import 'data/datasources/visit_photo_storage.dart';
import 'data/repositories/sql_visit_repository.dart';
import 'domain/usecases/visit_actions.dart';
import 'presentation/cubit/visits_cubit.dart';
import 'presentation/pages/today_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final actions = VisitActions(
    SqlVisitRepository(
      VisitDatabase(),
      FakeVisitApi(),
      photos: VisitPhotoStorage(),
    ),
  );
  runApp(
    BlocProvider(
      create: (_) => VisitsCubit(actions)..start(),
      child: const VisitsApp(),
    ),
  );
}

class VisitsApp extends StatelessWidget {
  const VisitsApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Field Visits',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff1b1b1b),
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: const Color(0xfff7f7f7),
    ),
    debugShowCheckedModeBanner: false,
    home: const TodayPage(),
  );
}
