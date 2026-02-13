import 'package:flutter/material.dart';
import 'package:out_ai_dea/widgets/summary_side_panel.dart';

class SummaryAiSidebar extends StatelessWidget {
  final List<Map<String, String>> messages;
  final TextEditingController chatController;
  final void Function(String text) onSubmitted;

  const SummaryAiSidebar({
    super.key,
    required this.messages,
    required this.chatController,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return SummarySidePanel(
      title: 'AI ?댁떆?ㅽ꽩??',
      icon: Icons.bolt,
      iconColor: Colors.blue,
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Q: ${messages[index]['question']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'A: ${messages[index]['answer']}',
                          style: const TextStyle(color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          TextField(
            controller: chatController,
            onSubmitted: onSubmitted,
            decoration: InputDecoration(
              hintText: '??? ?????...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              suffixIcon: IconButton(
                icon: const Icon(Icons.send),
                onPressed: () => onSubmitted(chatController.text),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
