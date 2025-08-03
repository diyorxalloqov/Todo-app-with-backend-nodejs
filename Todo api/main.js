const express = require('express');
const mongoose = require('mongoose');
const Mongoose = require("mongoose");

require('dotenv').config();
const app = express();
const PORT = process.env["PORT"];
const HOST = process.env['HOST'] + PORT;

mongoose.connect(process.env.MONGO_URI, {
    useNewUrlParser: true, useUnifiedTopology: true
}).then(() => console.log("Connected to DB")).catch(() => console.log("Failed to connect to DB"));

app.use(express.json());


const todoSchema = new mongoose.Schema({
    id: {type: Number, unique: true}, title: {type: String, required: true}, completed: {type: Boolean, default: false},

}, {timestamps: true});

const Todo = mongoose.model("Todos", todoSchema);

async function getNextId() {
    const lastTodo = await Todo.findOne(undefined, undefined, undefined).sort({id: -1});
    return lastTodo ? lastTodo.id + 1 : 1;
}


app.get("/todos", async (req, res) => {
    const todos = await Todo.find(undefined, undefined, undefined).sort({id: 1});
    const formatted = todos.map(todo => ({
        id: todo.id, title: todo.title, completed: todo.completed, createdAt: todo.createdAt, updatedAt: todo.updatedAt
    }));
    res.json(formatted);
    // await mongoose.connection.dropDatabase();
    // console.log("Database cleared");
});

app.post("/todos", async (req, res) => {
    const {title} = req.body;
    if (!title) {
        return res.status(400).json({"error": "Title is required"});
    }

    const nextId = await getNextId();
    const newTodo = new Todo({id: nextId, title});
    await newTodo.save();

    res.status(201).json(newTodo);
});
app.put("/todos/:id", async (req, res) => {
    try {
        const {title, completed} = req.body;
        const todo = await Todo.findOneAndUpdate({id: parseInt(req.params.id)}, {title, completed}, {new: true});
        if (!todo) return res.status(404).json({"error": "Not Found"});
        res.json(todo);
    } catch (e) {
        res.status(400).json({"error": "Invalid ID format"})
    }
});

app.delete("/todos/:id", async (req, res) => {
    try {
        const todo = await Todo.findOneAndDelete({id: parseInt(req.params.id)});
        if (!todo) return res.status(404).json({"error": "Not Found"});
        res.json({"message": "Todo Deleted Successfully"});
    } catch (e) {
        res.status(400).json({"error": `Invalid ID format ${e}`})
    }
});

app.listen(PORT, () => {
    console.log(`Listening on Host ${HOST}`);
})
