import 'package:flutter/material.dart';

class SubjectContentCard extends StatelessWidget {
  final String title;
  final String date;
  final String sub;
  final bool isFiltering;
  final VoidCallback onCardTap;
  final VoidCallback onIconTap;

  const SubjectContentCard({
    super.key,
    required this.title,
    required this.date,
    required this.sub,
    required this.isFiltering,
    required this.onCardTap,
    required this.onIconTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFiltering ? Colors.blue : Colors.grey.shade100,
          width: isFiltering ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onCardTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      "$date  |  $sub",
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  isFiltering ? Icons.arrow_circle_right : Icons.chevron_right,
                  color: isFiltering ? Colors.blue : Colors.grey,
                ),
                onPressed: onIconTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
