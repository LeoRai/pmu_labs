import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../domain/models/card_data.dart';
import '../details_page/details_page.dart';

part 'card.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: const _Body(),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: mockCards
            .map(
              (data) => _Card.fromData(
            data,
            onLike: (title, isLiked) =>
                _showSnackBar(context, title, isLiked),
            onTap: () => _navToDetails(context, data),
          ),
        )
            .toList(),
      ),
    );
  }

  void _showSnackBar(BuildContext context, String title, bool isLiked) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            isLiked
                ? '«$title» теперь в избранном ❤️'
                : '«$title» больше не в избранном',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  void _navToDetails(BuildContext context, CardData data) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailsPage(data)),
    );
  }
}