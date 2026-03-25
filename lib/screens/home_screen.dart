import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _auth = AuthService();
  final FirestoreService _firestore = FirestoreService();
  final TextEditingController _taskController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: Text(
          'Tareas de ${user.email}',
          style: const TextStyle(color: Color(0xFFf5f5f5)),
        ),
        backgroundColor: const Color(0xFF4169e1),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFFf5f5f5)),
            tooltip: 'Cerrar sesión',
            onPressed: () => _auth.logout(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taskController,
                    style: const TextStyle(color: Color(0xFFf5f5f5)),
                    decoration: InputDecoration(
                      hintText: 'Nueva tarea...',
                      hintStyle: const TextStyle(color: Color(0xFF696969)),
                      filled: true,
                      fillColor: const Color(0xFF1e1e1e),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF2c2c2c)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF2c2c2c)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF4169e1)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.add_circle, size: 36, color: Color(0xFF32cd32)),
                  onPressed: () {
                    if (_taskController.text.trim().isNotEmpty) {
                      _firestore.agregarTarea(_taskController.text.trim());
                      _taskController.clear();
                    }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore.obtenerTareas(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF4169e1),
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 64,
                          color: const Color(0xFF696969),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No tienes tareas pendientes',
                          style: const TextStyle(
                            color: Color(0xFF696969),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final tasks = snapshot.data!.docs;
                return ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final doc = tasks[index];
                    final title = doc['titulo'] as String;
                    final completed = doc['completada'] as bool;

                    return ListTile(
                      title: Text(
                        title,
                        style: TextStyle(
                          color: const Color(0xFFf5f5f5),
                          decoration: completed
                              ? TextDecoration.lineThrough
                              : null,
                          decorationColor: completed
                              ? const Color(0xFFf5f5f5)
                              : null,
                        ),
                      ),
                      leading: Transform.scale(
                        scale: 1.2,
                        child: Checkbox(
                          value: completed,
                          activeColor: const Color(0xFF4169e1),
                          checkColor: const Color(0xFFf5f5f5),
                          side: const BorderSide(color: Color(0xFF2c2c2c), width: 1.5),
                          onChanged: (_) => _firestore.cambiarEstado(
                            doc.id,
                            completed,
                          ),
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Color(0xFFb22222)),
                        onPressed: () => _firestore.eliminarTarea(doc.id),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}