import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// --- ТОЧКА ВХОДА ---
void main() {
  runApp(
    const MaterialApp(
      home: ProjectsScreen(),
      debugShowCheckedModeBanner: false,
    ),
  );
}

// ==========================================
// ЭКРАН 1: СПИСОК ПРОЕКТОВ
// ==========================================
class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  List projects = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchProjects();
  }

  // Загрузка проектов
  Future<void> fetchProjects() async {
    final url = Uri.parse('http://127.0.0.1:8000/api/projects/');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final decodedData = json.decode(utf8.decode(response.bodyBytes));
        setState(() {
          projects = decodedData;
          isLoading = false;
        });
      }
    } catch (e) {
      print("Ошибка: $e");
      setState(() => isLoading = false);
    }
  }

  // Удаление проекта
  Future<void> deleteProject(int id) async {
    setState(() {
      projects.removeWhere((proj) => proj['id'] == id);
    });

    final url = Uri.parse('http://127.0.0.1:8000/api/projects/$id/');
    try {
      await http.delete(url);
    } catch (e) {
      print("Ошибка удаления: $e");
    }
  }

  // Переход на экран создания
  void _navigateToAddProject() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddProjectScreen()),
    );
    if (result == true) {
      fetchProjects();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gectaro Mobile'),
        backgroundColor: Colors.blueGrey[900],
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.grey[200],
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddProject,
        backgroundColor: Colors.blueGrey[900],
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: projects.length,
              itemBuilder: (context, index) {
                final project = projects[index];

                return Dismissible(
                  key: Key(project['id'].toString()),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    color: Colors.red,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) {
                    deleteProject(project['id']);
                  },
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EstimateScreen(
                              projectId: project['id'],
                              projectName: project['name'],
                            ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: SizedBox(
                          width: double.infinity,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                project['name'],
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text("📍 ${project['address']}"),
                              const SizedBox(height: 8),
                              Text(
                                "Бюджет: ${project['budget']} ₽",
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ==========================================
// ЭКРАН 2: СОЗДАНИЕ ПРОЕКТА
// ==========================================
class AddProjectScreen extends StatefulWidget {
  const AddProjectScreen({super.key});

  @override
  State<AddProjectScreen> createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends State<AddProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController budgetController = TextEditingController();
  bool isSaving = false;

  Future<void> saveProject() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isSaving = true);

    final url = Uri.parse('http://127.0.0.1:8000/api/projects/');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "name": nameController.text,
          "address": addressController.text,
          "budget": int.tryParse(budgetController.text) ?? 0,
        }),
      );

      if (response.statusCode == 201) {
        if (mounted) Navigator.pop(context, true);
      } else {
        print("Ошибка сервера: ${response.body}");
        setState(() => isSaving = false);
      }
    } catch (e) {
      print("Ошибка сети: $e");
      setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Новый проект")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Название проекта",
                ),
                validator: (value) =>
                    value!.isEmpty ? "Введите название" : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: addressController,
                decoration: const InputDecoration(labelText: "Адрес"),
                validator: (value) => value!.isEmpty ? "Введите адрес" : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: budgetController,
                decoration: const InputDecoration(labelText: "Бюджет (₽)"),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? "Введите бюджет" : null,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey[900],
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isSaving ? null : saveProject,
                  child: isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("СОЗДАТЬ", style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// ЭКРАН 3: СМЕТА (ВНУТРИ ПРОЕКТА)
// ==========================================
class EstimateScreen extends StatefulWidget {
  final int projectId;
  final String projectName;

  const EstimateScreen({
    super.key,
    required this.projectId,
    required this.projectName,
  });

  @override
  State<EstimateScreen> createState() => _EstimateScreenState();
}

class _EstimateScreenState extends State<EstimateScreen> {
  List items = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchEstimate();
  }

  Future<void> fetchEstimate() async {
    final url = Uri.parse(
      'http://127.0.0.1:8000/api/projects/${widget.projectId}/',
    );
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        setState(() {
          items = data['estimate_items'];
          isLoading = false;
        });
      }
    } catch (e) {
      print("Ошибка: $e");
      setState(() => isLoading = false);
    }
  }

  void _showAddItemDialog() {
    final nameController = TextEditingController();
    final quantityController = TextEditingController();
    final priceController = TextEditingController();
    String selectedType = 'material';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Добавить позицию'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile(
                          title: const Text("Мат."),
                          value: 'material',
                          groupValue: selectedType,
                          contentPadding: EdgeInsets.zero,
                          onChanged: (value) =>
                              setState(() => selectedType = value!),
                        ),
                      ),
                      Expanded(
                        child: RadioListTile(
                          title: const Text("Раб."),
                          value: 'work',
                          groupValue: selectedType,
                          contentPadding: EdgeInsets.zero,
                          onChanged: (value) =>
                              setState(() => selectedType = value!),
                        ),
                      ),
                    ],
                  ),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Название'),
                  ),
                  TextField(
                    controller: quantityController,
                    decoration: const InputDecoration(labelText: 'Кол-во'),
                    keyboardType: TextInputType.number,
                  ),
                  TextField(
                    controller: priceController,
                    decoration: const InputDecoration(labelText: 'Цена'),
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Отмена"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey[900],
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    _addItem(
                      nameController.text,
                      selectedType,
                      quantityController.text,
                      priceController.text,
                    );
                    Navigator.pop(context);
                  },
                  child: const Text("Добавить"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _addItem(
    String name,
    String type,
    String qty,
    String price,
  ) async {
    // ВАЖНО: Проверь, что в Django есть этот URL
    final url = Uri.parse('http://127.0.0.1:8000/api/estimate_items/');

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "project": widget.projectId,
          "name": name,
          "item_type": type,
          "quantity": int.tryParse(qty) ?? 1,
          "price": double.tryParse(price) ?? 0.0,
          "unit": "шт",
        }),
      );

      if (response.statusCode == 201) {
        fetchEstimate(); // Обновляем список
      } else {
        print("Ошибка сервера: ${response.body}");
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Ошибка добавления!")));
      }
    } catch (e) {
      print("Ошибка сети: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.projectName),
        backgroundColor: Colors.blueGrey[900],
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddItemDialog,
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
          ? const Center(child: Text("Пока пусто. Добавь что-нибудь!"))
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: items.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final item = items[index];
                final isMaterial = item['item_type'] == 'material';

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isMaterial
                        ? Colors.orange[100]
                        : Colors.blue[100],
                    child: Text(isMaterial ? '🧱' : '🔨'),
                  ),
                  title: Text(
                    item['name'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "${item['quantity']} шт. x ${item['price']} ₽",
                  ),
                  trailing: Text(
                    "${(item['quantity'] * item['price']).toStringAsFixed(0)} ₽",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
