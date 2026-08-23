import 'package:flutter/material.dart';
import 'screens/typing_test_screen.dart';
import 'widgets/app_sidebar.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  int _timerDuration = 30;
  String _selectedCategory = 'english_common';
  String _selectedFont = 'Courier';
  double _selectedMaxWidth = 1000.0;
  bool _isSidebarOpen = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "RatTyping Desktop",
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF323437),
        textTheme: ThemeData.dark().textTheme.apply(
              fontFamily: _selectedFont,
            ),
      ),
      home: Scaffold(
        body: Stack(
          children: [
            // Main Content Area
            TypingTestScreen(
              initialTime: _timerDuration,
              selectedCategory: _selectedCategory,
              maxWidth: _selectedMaxWidth,
            ),

            // Toggle Settings Button
            if (!_isSidebarOpen)
              Positioned(
                top: 16,
                left: 16,
                child: Material(
                  color: const Color(0xFF2C2E31),
                  borderRadius: BorderRadius.circular(8),
                  child: IconButton(
                    icon: const Icon(
                      Icons.tune_rounded,
                      color: Color(0xFF646669),
                    ),
                    onPressed: () => setState(() => _isSidebarOpen = true),
                    tooltip: 'Open Settings',
                  ),
                ),
              ),

            // Floating Overlay Sidebar
            if (_isSidebarOpen)
              Positioned(
                top: 16,
                left: 16,
                bottom: 16,
                child: AppSidebar(
                  selectedTimer: _timerDuration,
                  onTimerChanged: (time) => setState(() => _timerDuration = time),
                  selectedCategory: _selectedCategory,
                  onCategoryChanged: (cat) => setState(() => _selectedCategory = cat),
                  selectedFont: _selectedFont,
                  onFontChanged: (font) => setState(() => _selectedFont = font),
                  selectedMaxWidth: _selectedMaxWidth, // Added required argument
                  onMaxWidthChanged: (w) => setState(() => _selectedMaxWidth = w), // Added required argument
                  onClose: () => setState(() => _isSidebarOpen = false),
                ),
              ),
          ],
        ),
      ),
    );
  }
}