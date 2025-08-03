import 'package:flutter/material.dart';
import 'package:todo/model/todo_model.dart';
import 'package:todo/service/todo_service.dart';
import 'package:todo/ui/add_todo_page.dart';

class TodoListPage extends StatefulWidget {
  const TodoListPage({super.key});

  @override
  State<TodoListPage> createState() => _TodoListPageState();
}

class _TodoListPageState extends State<TodoListPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Todo list page")),
      body: RefreshIndicator.adaptive(
        onRefresh: () async => setState(() {
          TodoService().getTodos();
        }),
        child: FutureBuilder(
          future: TodoService().getTodos(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator.adaptive());
            } else if (snapshot.data is String) {
              return Center(child: Text(snapshot.error.toString()));
            } else if (snapshot.hasData) {
              List<TodoModel>? todos = snapshot.data as List<TodoModel>;
              return ListView.builder(
                itemCount: todos.length,
                padding: EdgeInsets.all(20),
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            AddTodoPage(todoModel: todos[index]),
                      ),
                    ),
                    child: Row(children: [Text(todos[index].title ?? '')]),
                  );
                },
              );
            } else {
              return SizedBox.shrink();
            }
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => AddTodoPage()),
        ),
        label: Text('add new todo'),
      ),
    );
  }
}
