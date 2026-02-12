import 'package:flutter/material.dart';
import 'package:out_ai_dea/colors.dart';
import 'subject_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(

      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: HanyangColor.blue,
          primary: HanyangColor.blue,
        ),
      ),
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String selectedSemester = "2025-2학기";

  final List<String> semesters = ["2025-2학기","2025-1학기", "2024-2학기", "2024-1학기", "2023-2학기"];

  final List<Map<String, dynamic>> courses = [
    {"title": "HY AI-DEA", "color": Colors.blue, "semester": "2025-2학기"},
    {"title": "데이터베이스", "color": Colors.green, "semester": "2025-2학기"},
    {"title": "공업경제학", "color": Colors.orange, "semester": "2025-2학기"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: HanyangColor.blue,
        title: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            children: [
              SizedBox(height: 15),
              const Text("HY-Rchive", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold,color: Colors.white)),
              const SizedBox(height: 10),
            ],
          ),
        ),
        actions: [
          const CircleAvatar(child: Text("HY")),
          SizedBox(width: 10)
        ],
      ),
      body: Row(
        children: [
          // --- 좌측 사이드바 ---
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(right: BorderSide(color: Colors.grey.shade200)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 25,),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text("학기 선택", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                  ),
                  const SizedBox(height: 10),
                  ...semesters.map((s) => _buildSidebarItem(s, s == selectedSemester)),
                ],
              ),
            ),
          ),

          // --- 우측 메인 영역 ---
          Expanded(
            flex: 7,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 상단 헤더 부분
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(selectedSemester, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                // 카드 그리드
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        childAspectRatio: 1.2,
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 20,
                      ),
                      itemCount: courses.length,
                      itemBuilder: (context, index) {
                        return _buildCourseCard(courses[index]);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 사이드바 아이템 위젯
  Widget _buildSidebarItem(String title, bool isSelected) {
    return GestureDetector(
      onTap: () => setState(() => selectedSemester = title),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF003C71) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            color: isSelected ? Colors.white : Colors.black54,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // 과목 카드 위젯
  Widget _buildCourseCard(Map<String, dynamic> course) {
    return GestureDetector(
      onTap: (){
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => SubjectPage(subjectName: course['title'])),
        );
      },
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(color: course['color'], borderRadius: BorderRadius.circular(8)),
                  child: Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: FittedBox(
                      fit: BoxFit.contain, child: const Icon(Icons.menu_book_rounded, color: Colors.white, size: 48)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(course['title'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold,)),
              const SizedBox(height: 4),
              Text(course['semester'], style: const TextStyle(color: Colors.grey, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}