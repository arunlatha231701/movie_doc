import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:moviedoc/features/movie/data/models/movie_model.dart';
import 'package:moviedoc/features/movie/presentation/pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();


  await Hive.initFlutter();


  Hive.registerAdapter(MovieModelAdapter());
  Hive.registerAdapter(MovieDetailModelAdapter());

  await Hive.openBox<MovieModel>('movies');
  await Hive.openBox<MovieDetailModel>('movieDetails');
  await Hive.openBox<String>('bookmarks');

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Movie Explorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: Colors.amber),
        ),
        colorScheme: ColorScheme.dark(
          primary: Colors.amber,
          secondary: Colors.amberAccent,
        ),
      ),
      home: const HomePage(),
    );
  }
}