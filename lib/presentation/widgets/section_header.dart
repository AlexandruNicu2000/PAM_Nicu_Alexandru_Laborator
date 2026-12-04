import 'package:flutter/material.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onShowAll;

  const SectionHeader({
    Key? key,
    required this.title,
    required this.onShowAll,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        TextButton(
          onPressed: onShowAll,
          child: const Text('Show all', style: TextStyle(color: Colors.grey)),
        ),
      ],
    );
  }
}