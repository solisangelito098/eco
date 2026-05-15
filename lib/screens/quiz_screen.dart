import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/insect_service.dart';
import '../services/inaturalist_service.dart';
import '../models/insect_model.dart';
import '../utils/app_theme.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<QuizQuestion> _questions = [];
  int _currentIndex = 0;
  int _score = 0;
  int? _selectedAnswer;
  bool _answered = false;
  bool _loading = true;
  bool _finished = false;
  String _quizSource = 'database'; // 'database' or 'api'

  // Static fallback quiz questions about common insects
  final List<QuizQuestion> _staticQuestions = [
    QuizQuestion(
      question: 'Which insect is the world\'s most important pollinator?',
      options: ['Ant', 'Honeybee', 'Grasshopper', 'Housefly'],
      correctIndex: 1,
      explanation: 'Honeybees (Apis mellifera) are the most important pollinators, responsible for pollinating about one-third of the world\'s food crops.',
    ),
    QuizQuestion(
      question: 'What is the scientific order that includes all butterflies and moths?',
      options: ['Coleoptera', 'Diptera', 'Lepidoptera', 'Hymenoptera'],
      correctIndex: 2,
      explanation: 'Lepidoptera includes all butterflies and moths. The name comes from Greek words meaning "scale-winged."',
    ),
    QuizQuestion(
      question: 'Which insect is known to be the strongest relative to its body size?',
      options: ['Beetle', 'Ant', 'Dragonfly', 'Termite'],
      correctIndex: 1,
      explanation: 'Ants can carry 10–50 times their own body weight, making them one of the strongest animals relative to size.',
    ),
    QuizQuestion(
      question: 'Which insect has the longest lifespan?',
      options: ['Mayfly', 'Termite Queen', 'Housefly', 'Mosquito'],
      correctIndex: 1,
      explanation: 'Termite queens can live 25–50 years, making them the longest-lived insects known.',
    ),
    QuizQuestion(
      question: 'Which of these insects is classified as a pest?',
      options: ['Ladybug', 'Honeybee', 'Aphid', 'Dragonfly'],
      correctIndex: 2,
      explanation: 'Aphids are common garden pests that suck sap from plants, weakening them and spreading plant diseases.',
    ),
    QuizQuestion(
      question: 'What is the scientific name of the common housefly?',
      options: ['Aedes aegypti', 'Musca domestica', 'Apis mellifera', 'Bombyx mori'],
      correctIndex: 1,
      explanation: 'Musca domestica is the scientific name for the common housefly, found on every continent except Antarctica.',
    ),
    QuizQuestion(
      question: 'Which insect produces silk?',
      options: ['Silkworm moth larva', 'Beetle larva', 'Ant larva', 'Bee larva'],
      correctIndex: 0,
      explanation: 'Silkworm moth larvae (Bombyx mori) produce silk threads to spin their cocoons, which are harvested for silk fabric.',
    ),
    QuizQuestion(
      question: 'Dragonflies belong to which insect order?',
      options: ['Odonata', 'Hemiptera', 'Orthoptera', 'Neuroptera'],
      correctIndex: 0,
      explanation: 'Dragonflies and damselflies belong to the order Odonata. They are ancient insects, with fossils dating back 300 million years.',
    ),
    QuizQuestion(
      question: 'Which mosquito gender bites humans?',
      options: ['Male', 'Female', 'Both', 'Neither'],
      correctIndex: 1,
      explanation: 'Only female mosquitoes bite humans. They need blood protein to produce eggs. Males feed on plant nectar.',
    ),
    QuizQuestion(
      question: 'What is a group of ants called?',
      options: ['Herd', 'Colony', 'Pack', 'Swarm'],
      correctIndex: 1,
      explanation: 'A group of ants is called a colony. Ant colonies can range from a few dozen individuals to millions.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  Future<void> _loadQuiz() async {
    setState(() => _loading = true);

    // Try database questions first
    final insectService = context.read<InsectService>();
    final dbQuestions = insectService.generateQuizFromDatabase();

    if (dbQuestions.length >= 5) {
      setState(() {
        _questions = dbQuestions..shuffle();
        _quizSource = 'database';
        _loading = false;
      });
    } else {
      // Fall back to static questions
      setState(() {
        _questions = List.from(_staticQuestions)..shuffle();
        _quizSource = 'static';
        _loading = false;
      });
    }
  }

  void _selectAnswer(int index) {
    if (_answered) return;
    setState(() {
      _selectedAnswer = index;
      _answered = true;
      if (index == _questions[_currentIndex].correctIndex) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _answered = false;
      });
    } else {
      setState(() => _finished = true);
    }
  }

  void _restartQuiz() {
    setState(() {
      _currentIndex = 0;
      _score = 0;
      _selectedAnswer = null;
      _answered = false;
      _finished = false;
      _questions.shuffle();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.softCream,
      appBar: AppBar(
        title: const Text('Insect Quiz'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          if (!_loading && !_finished)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${_currentIndex + 1}/${_questions.length}',
                  style: GoogleFonts.nunito(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _finished
              ? _buildResultScreen()
              : _buildQuizBody(),
    );
  }

  Widget _buildQuizBody() {
    final question = _questions[_currentIndex];
    final progress = (_currentIndex + 1) / _questions.length;

    return Column(
      children: [
        // Progress bar
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey.shade200,
          valueColor:
              const AlwaysStoppedAnimation<Color>(AppTheme.primaryGreen),
          minHeight: 6,
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Score display
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '🏆 Score: $_score',
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                    Text(
                      _quizSource == 'database'
                          ? '📚 From your database'
                          : '🌐 Standard quiz',
                      style: GoogleFonts.nunito(
                          fontSize: 12, color: Colors.black45),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Question image if available
                if (question.imageUrl != null)
                  Container(
                    height: 160,
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        question.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: AppTheme.primaryGreen.withOpacity(0.1),
                          child: const Center(
                              child: Text('🐛',
                                  style: TextStyle(fontSize: 60))),
                        ),
                      ),
                    ),
                  ),

                // Question card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryGreen.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Question ${_currentIndex + 1}',
                        style: GoogleFonts.nunito(
                          color: Colors.white60,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        question.question,
                        style: GoogleFonts.nunito(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Answer options
                ...question.options.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final opt = entry.value;
                  return _AnswerOption(
                    label: opt,
                    index: idx,
                    selectedIndex: _selectedAnswer,
                    correctIndex: question.correctIndex,
                    answered: _answered,
                    onTap: () => _selectAnswer(idx),
                  );
                }),

                const SizedBox(height: 16),

                // Explanation (shown after answer)
                if (_answered)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _selectedAnswer == question.correctIndex
                          ? Colors.green.shade50
                          : Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _selectedAnswer == question.correctIndex
                            ? Colors.green.shade200
                            : Colors.orange.shade200,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedAnswer == question.correctIndex
                              ? '✅'
                              : '💡',
                          style: const TextStyle(fontSize: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            question.explanation,
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              height: 1.4,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 24),

                if (_answered)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _nextQuestion,
                      icon: Icon(
                        _currentIndex < _questions.length - 1
                            ? Icons.arrow_forward_rounded
                            : Icons.flag_rounded,
                      ),
                      label: Text(
                        _currentIndex < _questions.length - 1
                            ? 'Next Question'
                            : 'See Results',
                        style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen,
                        foregroundColor: Colors.white,
                        padding:
                            const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultScreen() {
    final total = _questions.length;
    final pct = (_score / total * 100).round();
    final emoji = pct >= 80 ? '🏆' : pct >= 60 ? '🌟' : pct >= 40 ? '📚' : '🌱';
    final message = pct >= 80
        ? 'Excellent! You\'re an Insect Expert!'
        : pct >= 60
            ? 'Great job! Keep learning!'
            : pct >= 40
                ? 'Good effort! Practice more.'
                : 'Keep exploring the insect world!';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 80)),
            const SizedBox(height: 16),
            Text(
              'Quiz Complete!',
              style: GoogleFonts.playfairDisplay(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkBrown,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: GoogleFonts.nunito(
                  fontSize: 16, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // Score circle
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: pct >= 60
                      ? [AppTheme.primaryGreen, AppTheme.lightGreen]
                      : [Colors.orange, Colors.orangeAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (pct >= 60 ? AppTheme.primaryGreen : Colors.orange)
                        .withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$_score/$total',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '$pct%',
                    style: GoogleFonts.nunito(
                        color: Colors.white70, fontSize: 18),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 36),

            // Breakdown
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _statItem('✅ Correct', '$_score', Colors.green),
                  _statItem('❌ Wrong', '${total - _score}', Colors.red),
                  _statItem('📊 Total', '$total', Colors.blue),
                ],
              ),
            ),
            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _restartQuiz,
                icon: const Icon(Icons.replay_rounded),
                label: Text('Try Again',
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w700, fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value,
            style: GoogleFonts.playfairDisplay(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color)),
        Text(label,
            style: GoogleFonts.nunito(fontSize: 12, color: Colors.black54)),
      ],
    );
  }
}

class _AnswerOption extends StatelessWidget {
  final String label;
  final int index;
  final int? selectedIndex;
  final int correctIndex;
  final bool answered;
  final VoidCallback onTap;

  const _AnswerOption({
    required this.label,
    required this.index,
    required this.selectedIndex,
    required this.correctIndex,
    required this.answered,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color borderColor = Colors.grey.shade300;
    Color bgColor = Colors.white;
    Color textColor = Colors.black87;
    Widget? trailing;

    if (answered) {
      if (index == correctIndex) {
        borderColor = Colors.green;
        bgColor = Colors.green.shade50;
        textColor = Colors.green.shade800;
        trailing = const Icon(Icons.check_circle_rounded,
            color: Colors.green, size: 22);
      } else if (index == selectedIndex) {
        borderColor = Colors.red;
        bgColor = Colors.red.shade50;
        textColor = Colors.red.shade800;
        trailing = const Icon(Icons.cancel_rounded,
            color: Colors.red, size: 22);
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: answered ? null : onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: borderColor.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    ['A', 'B', 'C', 'D'][index],
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w800,
                        color: borderColor == Colors.grey.shade300
                            ? Colors.black54
                            : borderColor,
                        fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(label,
                    style: GoogleFonts.nunito(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: textColor)),
              ),
              if (trailing != null) trailing,
            ],
          ),
        ),
      ),
    );
  }
}