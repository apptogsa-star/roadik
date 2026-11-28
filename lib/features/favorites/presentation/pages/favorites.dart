import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/features/favorites/presentation/widgets/favorit_body.dart';

import '../cubit/favorites_cubit.dart';


class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  bool _hasLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Load favorites only once when page is first built
    if (!_hasLoaded) {
      context.read<FavoritesCubit>().loadFavorites();
      _hasLoaded = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MainAppbar(
        title: AppStringsCatalog02.fav.tr(context),
        backBtn: false,
        showBottomBorder: true,
      ),
      body: const FavoritesBody(),
    );
  }
}
