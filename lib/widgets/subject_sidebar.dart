import 'package:flutter/material.dart';

class SubjectSidebar extends StatelessWidget {
  const SubjectSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(20.0),
            child: Text("2025-2학기", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          _SidebarItem(title: "HY AI-DEA", color: Colors.blue, isSelected: true),
          _SidebarItem(title: "데이터구조론", color: Colors.green),
          _SidebarItem(title: "공업경제학", color: Colors.orange),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final String title;
  final Color color;
  final bool isSelected;

  const _SidebarItem({
    required this.title,
    required this.color,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(Icons.circle, size: 10, color: color),
      title: Text(
        title,
        style: TextStyle(color: isSelected ? Colors.blue : Colors.black87, fontSize: 14),
      ),
    );
  }
}
