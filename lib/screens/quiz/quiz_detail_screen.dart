import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../models/quiz.dart';
import '../../models/user.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/auth_provider.dart';
import '../../config/theme.dart';
import '../../widgets/common/custom_button.dart';

class QuizDetailScreen extends StatefulWidget {
  final int quizId;

  const QuizDetailScreen({super.key, required this.quizId});

  @override
  State<QuizDetailScreen> createState() => _QuizDetailScreenState();
}

class _QuizDetailScreenState extends State<QuizDetailScreen> {
  int _currentQuestionIndex = 0;
  int? _selectedAnswer;
  bool _showExplanation = false;
  int _score = 0;
  List<int> _userAnswers = [];

  @override
  void initState() {
    super.initState();
    // Load quiz when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuizProvider>().loadQuiz(widget.quizId);
    });
  }

  void _submitAnswer() {
    if (_selectedAnswer == null) return;

    final quizProvider = context.read<QuizProvider>();
    final quiz = quizProvider.currentQuiz;
    if (quiz == null) return;

    final currentQuestion = quiz.questions[_currentQuestionIndex];
    final isCorrect = currentQuestion.isCorrect(_selectedAnswer!);

    setState(() {
      _showExplanation = true;
      if (isCorrect) {
        _score += 10; // 10 points per correct answer
      }
      _userAnswers.add(_selectedAnswer!);
    });
  }

  void _nextQuestion() {
    final quizProvider = context.read<QuizProvider>();
    final quiz = quizProvider.currentQuiz;
    if (quiz == null) return;

    if (_currentQuestionIndex < quiz.questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _selectedAnswer = null;
        _showExplanation = false;
      });
    } else {
      // Quiz completed
      _finishQuiz();
    }
  }

  void _finishQuiz() {
    final quizProvider = context.read<QuizProvider>();
    final authProvider = context.read<AuthProvider>();
    final quiz = quizProvider.currentQuiz;
    if (quiz == null) return;

    // Submit quiz result
    quizProvider.submitQuizResult(
      authProvider.currentUser!.id,
      quiz.id,
      _score,
    );

    // Navigate to result screen
    context.go('/dashboard/quizzes/result/${quiz.id}');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quizProvider = context.watch<QuizProvider>();
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      body: quizProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : quizProvider.hasError
          ? _buildErrorWidget(context, quizProvider, theme)
          : quizProvider.currentQuiz == null
          ? _buildEmptyWidget(context, theme)
          : _buildQuizContent(context, quizProvider.currentQuiz!, theme),
    );
  }

  Widget _buildErrorWidget(
    BuildContext context,
    QuizProvider quizProvider,
    ThemeData theme,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
          const SizedBox(height: 16),
          Text(
            'Failed to load quiz',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            quizProvider.error ?? 'Unknown error occurred',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          CustomButton(
            onPressed: () => quizProvider.loadQuiz(widget.quizId),
            text: 'Retry',
            icon: Icons.refresh,
            backgroundColor: theme.colorScheme.error,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWidget(BuildContext context, ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.quiz_outlined, size: 64, color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text('Quiz not found', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'The requested quiz could not be found',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizContent(BuildContext context, Quiz quiz, ThemeData theme) {
    final currentQuestion = quiz.questions[_currentQuestionIndex];
    final progress = (_currentQuestionIndex + 1) / quiz.questions.length;

    return Column(
      children: [
        // Progress Bar
        Container(
          height: 4,
          color: theme.colorScheme.surface.withValues(alpha: 0.1),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.transparent,
            valueColor: AlwaysStoppedAnimation<Color>(
              theme.colorScheme.primary,
            ),
          ),
        ),

        // App Bar
        AppBar(
          title: Text(quiz.title),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(
                children: [
                  Icon(Icons.star, size: 20, color: Colors.amber),
                  const SizedBox(width: 4),
                  Text(
                    '$_score',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        // Question Counter
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Question ${_currentQuestionIndex + 1} of ${quiz.questions.length}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: quiz.difficultyColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  quiz.difficultyDisplayName,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: quiz.difficultyColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Question
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question Text
                Text(
                  currentQuestion.question,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),

                // Answer Options
                ...List.generate(
                  currentQuestion.options.length,
                  (index) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildAnswerOption(
                      context,
                      index,
                      currentQuestion.options[index],
                      currentQuestion,
                      theme,
                    ),
                  ),
                ),

                // Explanation (shown after answer)
                if (_showExplanation && currentQuestion.explanation != null)
                  Container(
                    margin: const EdgeInsets.only(top: 24),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.colorScheme.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.lightbulb_outline,
                              color: theme.colorScheme.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Explanation',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          currentQuestion.explanation!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.8,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Bottom Action Button
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (!_showExplanation)
                  SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      onPressed: _selectedAnswer != null ? _submitAnswer : null,
                      text: 'Submit Answer',
                      icon: Icons.check_circle,
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      onPressed: _nextQuestion,
                      text: _currentQuestionIndex < quiz.questions.length - 1
                          ? 'Next Question'
                          : 'Finish Quiz',
                      icon: _currentQuestionIndex < quiz.questions.length - 1
                          ? Icons.arrow_forward
                          : Icons.flag,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnswerOption(
    BuildContext context,
    int index,
    String option,
    Question question,
    ThemeData theme,
  ) {
    final isSelected = _selectedAnswer == index;
    final isCorrect = question.correct == index;
    final showResult = _showExplanation;

    Color getBorderColor() {
      if (!showResult) {
        return isSelected
            ? theme.colorScheme.primary
            : theme.colorScheme.outline.withValues(alpha: 0.3);
      } else {
        if (isSelected && !isCorrect) {
          return theme.colorScheme.error;
        } else if (isCorrect) {
          return theme.colorScheme.primary;
        } else {
          return theme.colorScheme.outline.withValues(alpha: 0.3);
        }
      }
    }

    Color getBackgroundColor() {
      if (!showResult) {
        return isSelected
            ? theme.colorScheme.primary.withValues(alpha: 0.1)
            : theme.colorScheme.surface;
      } else {
        if (isSelected && !isCorrect) {
          return theme.colorScheme.error.withValues(alpha: 0.1);
        } else if (isCorrect) {
          return theme.colorScheme.primary.withValues(alpha: 0.1);
        } else {
          return theme.colorScheme.surface;
        }
      }
    }

    return InkWell(
      onTap: showResult ? null : () => setState(() => _selectedAnswer = index),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: getBackgroundColor(),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: getBorderColor(), width: 2),
        ),
        child: Row(
          children: [
            // Option Letter
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: showResult && isCorrect
                    ? theme.colorScheme.primary
                    : showResult && isSelected && !isCorrect
                    ? theme.colorScheme.error
                    : theme.colorScheme.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: showResult && isCorrect
                      ? theme.colorScheme.primary
                      : showResult && isSelected && !isCorrect
                      ? theme.colorScheme.error
                      : theme.colorScheme.outline.withValues(alpha: 0.3),
                ),
              ),
              child: Center(
                child: Text(
                  String.fromCharCode(65 + index), // A, B, C, D
                  style: theme.textTheme.titleMedium?.copyWith(
                    color:
                        showResult && (isCorrect || (isSelected && !isCorrect))
                        ? Colors.white
                        : theme.colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Option Text
            Expanded(
              child: Text(
                option,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),

            // Result Icon
            if (showResult)
              Icon(
                isCorrect
                    ? Icons.check_circle
                    : isSelected && !isCorrect
                    ? Icons.cancel
                    : null,
                color: isCorrect
                    ? theme.colorScheme.primary
                    : theme.colorScheme.error,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}
