import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const LoFiTasksApp());
}

// ==========================================
// 1. CONFIGURAÇÃO PRINCIPAL DO APP
// ==========================================
class LoFiTasksApp extends StatelessWidget {
  const LoFiTasksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lo-Fi Tasks',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.transparent, 
      ),
      home: const HomePage(),
    );
  }
}

// ==========================================
// 2. WIDGET DE FUNDO (O GIF DA CHUVA)
// ==========================================
class LoFiBackground extends StatelessWidget {
  final Widget child;

  const LoFiBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/background.gif',
            fit: BoxFit.cover,
          ),
        ),
        Positioned.fill(
          child: Container(
            color: const Color(0xFF0F172A).withValues(alpha: 0.65), 
          ),
        ),
        child,
      ],
    );
  }
}

// ==========================================
// 3. MODELO DE DADOS
// ==========================================
class Task {
  String id;
  String title;
  String category;
  bool isCompleted;

  Task({required this.id, required this.title, required this.category, this.isCompleted = false});

  Map<String, dynamic> toMap() => {'id': id, 'title': title, 'category': category, 'isCompleted': isCompleted};

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(id: map['id'], title: map['title'], category: map['category'], isCompleted: map['isCompleted']);
  }
}

// ==========================================
// 4. TELA HOME: OS BLOCOS DE CATEGORIA (AGORA COM PROGRESSO)
// ==========================================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Task> allTasks = [];

  final List<Map<String, dynamic>> categories = const [
    {'name': 'Casa', 'icon': Icons.home_rounded, 'color': Color(0xFF94A3B8)},
    {'name': 'Estudos', 'icon': Icons.menu_book_rounded, 'color': Color(0xFF7DD3FC)},
    {'name': 'Trabalho', 'icon': Icons.computer_rounded, 'color': Color(0xFFCBD5E1)},
    {'name': 'Mercado', 'icon': Icons.shopping_basket_rounded, 'color': Color(0xFF818CF8)},
  ];

  @override
  void initState() {
    super.initState();
    _loadTasks(); // Carrega as tarefas logo ao abrir o app
  }

  // Função para ler as tarefas e calcular as barrinhas
  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tasksString = prefs.getString('lofi_tasks');
    if (tasksString != null) {
      final List<dynamic> decoded = jsonDecode(tasksString);
      setState(() {
        allTasks = decoded.map((item) => Task.fromMap(item)).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoFiBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center, 
                children: [
                  const SizedBox(height: 50), 
                  Text(
                    'GERENCIADOR',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.vt323(fontSize: 52, color: const Color(0xFFE2E8F0), letterSpacing: 2),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'O que vamos esquecer hoje?',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.spaceMono(fontSize: 14, color: Colors.white70),
                  ),
                  const SizedBox(height: 50), 
                  
                  Expanded(
                    child: GridView.builder(
                      physics: const BouncingScrollPhysics(), 
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, 
                        crossAxisSpacing: 20, 
                        mainAxisSpacing: 20,  
                        childAspectRatio: 1.0, 
                      ),
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        
                        // Lógica de cálculo da barrinha
                        final catTasks = allTasks.where((t) => t.category == cat['name']).toList();
                        final total = catTasks.length;
                        final completed = catTasks.where((t) => t.isCompleted).length;
                        final progress = total == 0 ? 0.0 : (completed / total);

                        return GestureDetector(
                          onTap: () async {
                            // O 'await' faz a Home esperar você sair da tela de tarefas...
                            await Navigator.push(context, MaterialPageRoute(
                              builder: (context) => TaskListPage(category: cat['name'], color: cat['color']),
                            ));
                            // ...e quando você volta, ele atualiza as barrinhas!
                            _loadTasks();
                          },
                          child: GlassContainer(
                            borderColor: cat['color'],
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center, 
                                children: [
                                  Icon(cat['icon'], size: 38, color: cat['color']), 
                                  const SizedBox(height: 10),
                                  Text(
                                    cat['name'].toUpperCase(),
                                    style: GoogleFonts.spaceMono(fontSize: 15, fontWeight: FontWeight.bold, color: cat['color']),
                                  ),
                                  const SizedBox(height: 14),
                                  
                                  // --- A BARRINHA DE PROGRESSO AQUI ---
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Container(
                                          height: 6, // Espessura da barra
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.1), // Fundo da barra (vazio)
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          // FractionallySizedBox preenche a barra baseado na porcentagem
                                          child: FractionallySizedBox(
                                            alignment: Alignment.centerLeft,
                                            widthFactor: progress,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: cat['color'], // Cor de preenchimento
                                                borderRadius: BorderRadius.circular(10),
                                                boxShadow: [ // Efeitinho de brilho/neon na barra
                                                  BoxShadow(
                                                    color: cat['color'].withValues(alpha: 0.5),
                                                    blurRadius: 4,
                                                    offset: const Offset(0, 1),
                                                  )
                                                ]
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '$completed/$total', // Contador
                                        style: GoogleFonts.spaceMono(fontSize: 11, color: Colors.white70),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 5. TELA DE TAREFAS (A LISTA)
// ==========================================
class TaskListPage extends StatefulWidget {
  final String category;
  final Color color;

  const TaskListPage({super.key, required this.category, required this.color});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  List<Task> allTasks = [];
  final TextEditingController _taskController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTasks(); 
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tasksString = prefs.getString('lofi_tasks');
    if (tasksString != null) {
      final List<dynamic> decoded = jsonDecode(tasksString);
      setState(() {
        allTasks = decoded.map((item) => Task.fromMap(item)).toList();
      });
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(allTasks.map((t) => t.toMap()).toList());
    await prefs.setString('lofi_tasks', encoded);
  }

  void _addTask(String title) async {
    if (title.isEmpty) return;
    setState(() {
      allTasks.add(Task(id: DateTime.now().toString(), title: title, category: widget.category));
    });
    await _saveTasks();
    _taskController.clear();
    if (mounted) Navigator.pop(context); 
  }

  void _toggleTask(String id) {
    setState(() {
      final task = allTasks.firstWhere((t) => t.id == id);
      task.isCompleted = !task.isCompleted;
    });
    _saveTasks();
  }

  void _deleteTask(String id) {
    setState(() {
      allTasks.removeWhere((t) => t.id == id);
    });
    _saveTasks();
  }

  void _showAddTaskDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(color: widget.color.withValues(alpha: 0.5)),
        ),
        title: Text('Nova Tarefa', style: GoogleFonts.vt323(fontSize: 30, color: widget.color)),
        content: TextField(
          controller: _taskController,
          style: GoogleFonts.spaceMono(color: Colors.white),
          cursorColor: widget.color,
          decoration: InputDecoration(
            hintText: 'Ex: Comprar pão...',
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)), 
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: widget.color.withValues(alpha: 0.3))), 
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: widget.color)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('CANCELAR', style: GoogleFonts.spaceMono(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () => _addTask(_taskController.text),
            child: Text('SALVAR', style: GoogleFonts.spaceMono(color: widget.color, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryTasks = allTasks.where((t) => t.category == widget.category).toList();

    return LoFiBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent, 
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: widget.color),
          title: Text(widget.category.toUpperCase(), style: GoogleFonts.vt323(fontSize: 32, color: widget.color)),
        ),
        body: categoryTasks.isEmpty
            ? Center(
                child: Text(
                  'Nada para fazer aqui... chill.', 
                  textAlign: TextAlign.center, 
                  style: GoogleFonts.spaceMono(color: Colors.white54)
                )
              )
            : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: categoryTasks.length,
                itemBuilder: (context, index) {
                  final task = categoryTasks[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: GlassContainer(
                      borderColor: task.isCompleted ? Colors.white12 : widget.color.withValues(alpha: 0.4), 
                      child: ListTile(
                        leading: IconButton(
                          icon: Icon(
                            task.isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                            color: task.isCompleted ? Colors.white30 : widget.color,
                          ),
                          onPressed: () => _toggleTask(task.id),
                        ),
                        title: Text(
                          task.title,
                          style: GoogleFonts.spaceMono(
                            fontSize: 15,
                            color: task.isCompleted ? Colors.white30 : Colors.white,
                            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, color: Colors.white30),
                          onPressed: () => _deleteTask(task.id),
                        ),
                      ),
                    ),
                  );
                },
              ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: const Color(0xFF0F172A).withValues(alpha: 0.8), 
          elevation: 0,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: widget.color, width: 1.5),
            borderRadius: BorderRadius.circular(15),
          ),
          onPressed: _showAddTaskDialog,
          child: Icon(Icons.add, color: widget.color),
        ),
      ),
    );
  }
}

// ==========================================
// 6. WIDGET PERSONALIZADO (Efeito Vidro)
// ==========================================
class GlassContainer extends StatelessWidget {
  final Widget child;
  final Color borderColor;

  const GlassContainer({super.key, required this.child, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8), 
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A).withValues(alpha: 0.3), 
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: borderColor.withValues(alpha: 0.5), width: 1.5), 
          ),
          child: child,
        ),
      ),
    );
  }
}