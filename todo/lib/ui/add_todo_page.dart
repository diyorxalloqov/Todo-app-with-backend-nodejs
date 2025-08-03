import 'package:flutter/material.dart';
import 'package:todo/model/todo_model.dart';
import 'package:todo/service/todo_service.dart';

class AddTodoPage extends StatefulWidget {
  final TodoModel? todoModel;
  const AddTodoPage({super.key, this.todoModel});

  @override
  State<AddTodoPage> createState() => _AddTodoPageState();
}

class _AddTodoPageState extends State<AddTodoPage> {
  TextEditingController titleController = TextEditingController();
  bool isComplete = false;

  @override
  void initState() {
    if (widget.todoModel != null) {
      isComplete = widget.todoModel?.completed ?? false;
      titleController.text = widget.todoModel?.title ?? '';
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.todoModel != null ? "Edit Todo" : "Add todo page"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(border: OutlineInputBorder()),
            ),
            widget.todoModel != null
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('is Compelete'),
                      Switch.adaptive(
                        value: isComplete,
                        onChanged: (v) {
                          isComplete = v;
                          setState(() {});
                        },
                      ),
                    ],
                  )
                : SizedBox.shrink(),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          widget.todoModel != null
              ? Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed: () async {
                      await TodoService().deleteTodos(
                        widget.todoModel?.id ?? 0,
                      );
                      Navigator.pop(context);
                    },
                    child: Center(
                      child: Text(
                        'Delete',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                )
              : SizedBox.shrink(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
              onPressed: () async {
                if (widget.todoModel != null) {
                  await TodoService().updateTodos(
                    TodoModel(
                      id: widget.todoModel?.id,
                      title: titleController.text,
                      completed: isComplete,
                    ),
                  );
                } else {
                  await TodoService().addTodos(
                    TodoModel(title: titleController.text),
                  );
                }
                Navigator.pop(context);
              },
              child: Center(
                child: Text(
                  widget.todoModel != null
                      ? "Edit current todo"
                      : 'add new todo',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
