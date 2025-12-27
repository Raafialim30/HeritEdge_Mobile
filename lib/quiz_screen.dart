import 'dart:async'; 
import 'package:flutter/material.dart';
import 'api_service.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  // State Variables
  List<dynamic> _questions = [];
  int _currentIndex = 0;
  int _score = 0;
  bool _isLoading = true;
  bool _isFinished = false;
  String? _error; // <<< REVISI: Tambahkan state untuk error

  // Timer Variables
  Timer? _timer;
  int _timeLeft = 10; 
  final int _totalQuestionsLimit = 30; 

  @override
  void initState() {
    super.initState();
    _startQuiz();
  }

  @override
  void dispose() {
    _timer?.cancel(); 
    super.dispose();
  }

  // Fungsi Memulai/Reset Kuis
  void _startQuiz() async {
    _timer?.cancel();
    setState(() {
      _isLoading = true;
      _error = null; // Reset error saat memulai
    });

    List<dynamic> allQuestions = [];
    try {
      // 1. Ambil semua data
      allQuestions = await ApiService.getQuiz(); 
      
      // 2. Acak Soal (Shuffle)
      allQuestions.shuffle();

      // 3. Batasi hanya 30 soal (atau kurang jika data sedikit)
      if (allQuestions.length > _totalQuestionsLimit) {
        allQuestions = allQuestions.take(_totalQuestionsLimit).toList();
      }

    } catch (e) {
      // Tangani error API/Network
      if (mounted) {
        setState(() {
          _error = "Gagal memuat soal. Pastikan server aktif. Detail: $e";
          _isLoading = false;
        });
      }
      return; // Berhenti jika ada error
    }

    if (mounted) {
      setState(() {
        _questions = allQuestions;
        _currentIndex = 0;
        _score = 0;
        _isFinished = false;
        _isLoading = false;
        
        // JIKA list tetap kosong, pastikan tidak ada error
        if (_questions.isEmpty && _error == null) {
          _error = "Tidak ada soal yang tersedia dari server.";
        }
      });
      
      // Mulai timer jika ada soal
      if (_questions.isNotEmpty) {
        _startTimer();
      }
    }
  }

  // Fungsi Menjalankan Timer (Tidak ada perubahan)
  void _startTimer() {
    _timer?.cancel();
    setState(() => _timeLeft = 10); 

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        // Waktu Habis -> Lanjut soal berikutnya (Salah)
        _nextQuestion(isTimeOut: true);
      }
    });
  }

  // Logika Pindah Soal (Hanya penambahan check `mounted`)
  void _nextQuestion({bool isCorrect = false, bool isTimeOut = false}) {
    _timer?.cancel(); 

    if (isCorrect) {
      _score++;
    }

    if (isTimeOut) {
      if (!mounted) return;
      // Opsional: Tampilkan snackbar jika waktu habis (bisa dihapus jika mengganggu)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Waktu habis!", textAlign: TextAlign.center),
          duration: Duration(milliseconds: 500),
          backgroundColor: Colors.red,
        )
      );
    }

    // Delay sebentar untuk efek visual (opsional, saya set 0 agar cepat)
    Future.delayed(const Duration(milliseconds: 200), () {
      if (!mounted) return;

      if (_currentIndex < _questions.length - 1) {
        setState(() {
          _currentIndex++;
        });
        _startTimer(); // Mulai timer lagi untuk soal baru
      } else {
        setState(() {
          _isFinished = true;
        });
      }
    });
  }

  // <<< REVISI: Fungsi baru untuk menampilkan Error/Kosong >>>
  Widget _buildErrorContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(_questions.isEmpty ? Icons.quiz_outlined : Icons.cloud_off, size: 60, color: Colors.grey),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30.0),
          child: Text(
            // Pesan disesuaikan berdasarkan variabel _error
            _error ?? "Terjadi kesalahan yang tidak diketahui.", 
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _startQuiz, 
          child: const Text("Coba Muat Ulang"),
        )
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text("Kuis Budaya"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        // REVISI: Prioritaskan menampilkan error jika ada
        : _error != null 
          ? Center(child: _buildErrorContent())
          : _buildQuizContent(), // Jika tidak loading dan tidak ada error, tampilkan konten kuis
    );
  }

  Widget _buildQuizContent() {
    // Tampilan Selesai
    if (_isFinished) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(30),
          margin: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white, 
            borderRadius: BorderRadius.circular(20), 
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)]
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.emoji_events, size: 60, color: Colors.amber),
              const SizedBox(height: 20),
              Text("Kuis Selesai!", style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
              const SizedBox(height: 10),
              Text(
                "$_score / ${_questions.length}", 
                style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Color(0xFF5D4037))
              ),
              const SizedBox(height: 10),
              Text(
                _score > (_questions.length / 2) ? "Hebat Sekali!" : "Coba Lagi Ya!",
                style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _startQuiz, // Panggil _startQuiz agar diacak lagi
                  child: const Text("Ulangi Kuis (Acak Soal)")
                ),
              )
            ],
          ),
        ),
      );
    }

    // Tampilan Soal Aktif
    final question = _questions[_currentIndex];
    final options = {
      'A': question['option_a'], 
      'B': question['option_b'],
      'C': question['option_c'], 
      'D': question['option_d'],
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: Progress & Timer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Soal ${_currentIndex + 1}/${_questions.length}", 
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _timeLeft <= 3 ? Colors.red.shade100 : Colors.green.shade100,
                  borderRadius: BorderRadius.circular(20)
                ),
                child: Row(
                  children: [
                    Icon(Icons.timer, size: 16, color: _timeLeft <= 3 ? Colors.red : Colors.green.shade800),
                    const SizedBox(width: 5),
                    Text(
                      "$_timeLeft s", 
                      style: TextStyle(
                        fontWeight: FontWeight.bold, 
                        color: _timeLeft <= 3 ? Colors.red : Colors.green.shade800
                      )
                    ),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 10),
          
          // Progress Bar Linear
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (_currentIndex + 1) / _questions.length, 
              minHeight: 8,
              backgroundColor: Colors.grey.shade200,
              color: Theme.of(context).primaryColor,
            ),
          ),
          
          const SizedBox(height: 30),
          
          // Kartu Pertanyaan
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]
            ),
            child: Text(
              question['question'] ?? '', 
              style: const TextStyle(fontSize: 18, height: 1.4),
              textAlign: TextAlign.center,
            ),
          ),
          
          const SizedBox(height: 30),
          
          // Pilihan Jawaban
          ...options.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white, 
                  foregroundColor: Colors.black87,
                  elevation: 2, 
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  alignment: Alignment.centerLeft,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                ),
                onPressed: () {
                  final isCorrect = (entry.value == question['correct_answer']);
                  _nextQuestion(isCorrect: isCorrect);
                },
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                      child: Text(entry.key, style: TextStyle(fontSize: 12, color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Text(
                        "${entry.value}", 
                        style: const TextStyle(fontSize: 15)
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}