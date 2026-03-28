import 'package:flutter/material.dart';
import 'dart:math';
import 'package:language/models/language_models.dart';
import 'package:language/theme/app_theme.dart';
import 'package:language/services/tts_service.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:language/providers/language_provider.dart';

class FlashcardWidget extends ConsumerStatefulWidget {
  final Lesson lesson;

  const FlashcardWidget({super.key, required this.lesson});

  @override
  ConsumerState<FlashcardWidget> createState() => _FlashcardWidgetState();
}

class _FlashcardWidgetState extends ConsumerState<FlashcardWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  final TTSService _ttsService = TTSService();
  bool _isFront = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flipCard() {
    if (_isFront) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    _isFront = !_isFront;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _flipCard,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final angle = _animation.value * pi;
          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            alignment: Alignment.center,
            child: angle < pi / 2
                ? _buildFront()
                : Transform(
                    transform: Matrix4.identity()..rotateY(pi),
                    alignment: Alignment.center,
                    child: _buildBack(),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildFront() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryColor, Color(0xFF8E87FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          if (widget.lesson.isCompleted)
            const Positioned(
              top: 20,
              right: 20,
              child: Icon(Icons.check_circle, color: Colors.white70, size: 30),
            ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.lesson.original,
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Tap to flip',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBack() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppTheme.secondaryColor.withOpacity(0.5), width: 2),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              widget.lesson.translation,
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: AppTheme.secondaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              '[ ${widget.lesson.pronunciation} ]',
              style: TextStyle(
                fontSize: 20,
                color: Colors.white.withOpacity(0.5),
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _ttsService.speak(widget.lesson.translation),
                  icon: const Icon(Icons.volume_up),
                  label: const Text('Listen'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.secondaryColor,
                  ),
                ),
                const SizedBox(width: 15),
                IconButton.filled(
                  onPressed: () {
                    ref.read(languageProvider.notifier).toggleLessonCompletion(
                      widget.lesson.categoryId,
                      widget.lesson.id,
                    );
                  },
                  icon: Icon(
                    widget.lesson.isCompleted ? Icons.check_circle : Icons.check_circle_outline,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: widget.lesson.isCompleted ? Colors.green : Colors.white12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
