import 'package:flutter/material.dart';

// AppBar personnalisée, réutilisable dans toutes les pages de l'application
class AppBarPrincipal extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget> actions;

  const AppBarPrincipal({
    super.key,
    this.title = 'ResaChev client',
    this.actions = const [],
  });

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);

  @override
  State<AppBarPrincipal> createState() => _AppBarPrincipalState();
}

class _AppBarPrincipalState extends State<AppBarPrincipal> {
  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(widget.title),
      actions: <Widget>[...widget.actions],
    );
  }
}
