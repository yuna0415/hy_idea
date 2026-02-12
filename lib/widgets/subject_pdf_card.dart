import 'package:flutter/material.dart';
import 'package:out_ai_dea/file_page.dart';

class SubjectPdfCard extends StatelessWidget {
  final int index;
  final String name;
  final String date;
  final bool isSelected;
  final bool isUsed;
  final bool showCheckbox;
  final VoidCallback? onCheckboxTap;

  const SubjectPdfCard({
    super.key,
    required this.index,
    required this.name,
    required this.date,
    required this.isSelected,
    required this.isUsed,
    required this.showCheckbox,
    this.onCheckboxTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => const FilePage()));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUsed ? Colors.grey.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? Colors.blue : Colors.grey.shade100),
        ),
        child: Row(
          children: [
            if (showCheckbox)
              GestureDetector(
                onTap: isUsed ? null : onCheckboxTap,
                child: Icon(
                  isUsed ? Icons.check_circle : (isSelected ? Icons.check_circle : Icons.radio_button_off),
                  color: isUsed ? Colors.green.shade200 : (isSelected ? Colors.blue : Colors.grey),
                  size: 20,
                ),
              ),
            if (showCheckbox) const SizedBox(width: 12),
            const Icon(Icons.picture_as_pdf, color: Colors.redAccent, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: TextStyle(fontWeight: FontWeight.w600, color: isUsed ? Colors.grey : Colors.black)),
                  Text(date, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
