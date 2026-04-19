import 'package:flutter/material.dart';
import '../core/constants.dart';
import 'users_list_page.dart';

class GestionPage extends StatelessWidget {
  const GestionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: kBg,
        appBar: AppBar(
          backgroundColor: Colors.white, elevation: 0,
          automaticallyImplyLeading: false,
          title: const Text('Gestion des utilisateurs',
              style: TextStyle(fontWeight: FontWeight.bold, color: kText, fontSize: 20)),
          bottom: TabBar(
            indicatorColor: Colors.deepPurple,
            labelColor: Colors.deepPurple,
            unselectedLabelColor: kSubText,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            tabs: const [
              Tab(icon: Icon(Icons.engineering), text: 'Ouvriers'),
              Tab(icon: Icon(Icons.manage_accounts), text: 'Responsables'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            UsersListPage(targetRole: 'ouvrier'),
            UsersListPage(targetRole: 'responsable'),
          ],
        ),
      ),
    );
  }
}
