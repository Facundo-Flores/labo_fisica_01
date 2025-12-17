import 'package:flutter/material.dart';

import '../../incline/presentation/incline_page.dart';
import '../../kinematics/presentation/kinematics_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Labo Física 1'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'MRU / MRUV'),
              Tab(text: 'Plano inclinado'),
            ],
          ),
        ),
        body: const TabBarView(children: [KinematicsPage(), InclinePage()]),
      ),
    );
  }
}
