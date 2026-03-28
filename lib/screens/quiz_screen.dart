import 'package:flutter/material.dart';
import 'package:language/models/language_models.dart';
import 'package:language/theme/app_theme.dart';
import 'package:lottie/lottie.dart';

class QuizScreen extends StatefulWidget {
  final LanguageCategory category;

  const QuizScreen({super.key, required this.category});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<QuizQuestion> _questions;
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _isFinished = false;
  int? _selectedOptionIndex;
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    _generateQuestions();
  }

  void _generateQuestions() {
    _questions = widget.category.lessons.map((lesson) {
      final options = [lesson.translation];
      final otherTranslations = widget.category.lessons
          .where((l) => l.id != lesson.id)
          .map((l) => l.translation)
          .toList();
      
      otherTranslations.shuffle();
      options.addAll(otherTranslations.take(3));
      options.shuffle();

      return QuizQuestion(
        id: 'q_${lesson.id}',
        question: 'What is the translation of "${lesson.original}"?',
        options: options,
        correctAnswerIndex: options.indexOf(lesson.translation),
        lessonId: lesson.id,
      );
    }).toList();
  }

  void _handleAnswer(int index) {
    if (_answered) return;

    setState(() {
      _selectedOptionIndex = index;
      _answered = true;
      if (index == _questions[_currentQuestionIndex].correctAnswerIndex) {
        _score++;
      }
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (_currentQuestionIndex < _questions.length - 1) {
        setState(() {
          _currentQuestionIndex++;
          _selectedOptionIndex = null;
          _answered = false;
        });
      } else {
        setState(() {
          _isFinished = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isFinished) {
      return _buildResults();
    }

    final question = _questions[_currentQuestionIndex];

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: (_currentQuestionIndex + 1) / _questions.length,
              backgroundColor: Colors.white10,
              valueColor: const AlwaysStoppedAnimation(AppTheme.accentColor),
            ),
            const SizedBox(height: 40),
            Text(
              'Question ${_currentQuestionIndex + 1} of ${_questions.length}',
              style: const TextStyle(color: Colors.white54),
            ),
            const SizedBox(height: 20),
            Text(
              question.question,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            ...List.generate(question.options.length, (index) {
              final isCorrect = index == question.correctAnswerIndex;
              final isSelected = index == _selectedOptionIndex;

              Color color = AppTheme.cardColor;
              if (_answered) {
                if (isCorrect) color = Colors.green.withOpacity(0.5);
                else if (isSelected) color = Colors.red.withOpacity(0.5);
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: InkWell(
                  onTap: () => _handleAnswer(index),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? AppTheme.primaryColor : Colors.white10,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          question.options[index],
                          style: const TextStyle(fontSize: 18),
                        ),
                        if (_answered && isCorrect)
                          const Icon(Icons.check_circle, color: Colors.green),
                        if (_answered && isSelected && !isCorrect)
                          const Icon(Icons.cancel, color: Colors.red),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    final bool isPassed = _score >= _questions.length / 2;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isPassed 
              ? [Colors.green.shade900, AppTheme.backgroundColor] 
              : [Colors.red.shade900, AppTheme.backgroundColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isPassed ? Icons.emoji_events : Icons.sentiment_dissatisfied,
                size: 100,
                color: isPassed ? Colors.amber : Colors.white54,
              ),
              const SizedBox(height: 30),
              Text(
                isPassed ? 'Congratulations!' : 'Keep Practicing!',
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                isPassed ? 'You are mastering this category.' : 'Review flashcards to improve.',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 40),
              Text(
                '$_score / ${_questions.length}',
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
              ),
              const Text('Correct Answers', style: TextStyle(color: Colors.white30)),
              const SizedBox(height: 60),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   OutlinedButton(
                    onPressed: () {
                      setState(() {
                         _currentQuestionIndex = 0;
                         _score = 0;
                         _isFinished = false;
                         _answered = false;
                         _selectedOptionIndex = null;
                         _generateQuestions();
                      });
                    },
                    child: const Text('Try Again'),
                  ),
                  const SizedBox(width: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Continue'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
