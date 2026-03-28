import 'package:flutter/material.dart';
import 'package:language/models/language_models.dart';
import 'package:language/theme/app_theme.dart';
import 'package:language/widgets/flashcard_widget.dart';
import 'package:language/screens/quiz_screen.dart';

class LessonScreen extends StatefulWidget {
  final LanguageCategory category;

  const LessonScreen({super.key, required this.category});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name),
        actions: [
          IconButton(
            onPressed: () {
              // Jump to quiz
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => QuizScreen(category: widget.category),
                ),
              );
            },
            icon: const Icon(Icons.quiz_outlined),
            tooltip: 'Take Quiz',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: LinearProgressIndicator(
              value: (_currentIndex + 1) / widget.category.lessons.length,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentColor),
              borderRadius: BorderRadius.circular(10),
              minHeight: 8,
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.category.lessons.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final lesson = widget.category.lessons[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 50),
                  child: FlashcardWidget(lesson: lesson),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(30.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_currentIndex > 0)
                  IconButton.filled(
                    onPressed: () {
                      _pageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    icon: const Icon(Icons.arrow_back_ios_new),
                    style: IconButton.styleFrom(backgroundColor: AppTheme.cardColor),
                  )
                else
                  const SizedBox(width: 48),
                Text(
                  '${_currentIndex + 1} / ${widget.category.lessons.length}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (_currentIndex < widget.category.lessons.length - 1)
                  IconButton.filled(
                    onPressed: () {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    icon: const Icon(Icons.arrow_forward_ios),
                  )
                else
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => QuizScreen(category: widget.category),
                        ),
                      );
                    },
                    child: const Text('Start Quiz'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
