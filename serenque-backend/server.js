require('dotenv').config();
const express = require('express');
const cors = require('cors');
const mongoose = require('mongoose');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');

const app = express();
const port = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());

// --------------------
// MongoDB connection
// --------------------
mongoose.connect(process.env.MONGO_URI, {
    useNewUrlParser: true,
    useUnifiedTopology: true
})
.then(() => console.log("MongoDB connected"))
.catch(err => console.error("MongoDB connection error:", err));

// --------------------
// Mongoose user schema
// --------------------
const userSchema = new mongoose.Schema({
    username: { type: String, required: true, unique: true },
    password: { type: String, required: true }
});

// Users collection from .env or default to "users"
const User = mongoose.model(process.env.USERS_COLLECTION || 'users', userSchema);

// --------------------
// JWT secret
// --------------------
const JWT_SECRET = process.env.JWT_SECRET || "my_super_secret_key";

// --------------------
// Signup endpoint
// --------------------
app.post('/signup', async (req, res) => {
    const { username, password } = req.body;

    if (!username || !password)
        return res.status(400).json({ error: "Username and password required" });

    try {
        // Check if user exists
        const existingUser = await User.findOne({ username });
        if (existingUser) {
            return res.status(400).json({ error: "Username already exists" });
        }

        // Hash password
        const hashedPassword = await bcrypt.hash(password, 10);

        // Save user
        const newUser = new User({ username, password: hashedPassword });
        await newUser.save();

        // Generate JWT
        const token = jwt.sign({ id: newUser._id, username }, JWT_SECRET, { expiresIn: '7d' });

        res.json({ message: "User created", token });
    } catch (err) {
        res.status(500).json({ error: "Internal server error" });
    }
});

// --------------------
// Login endpoint
// --------------------
app.post('/login', async (req, res) => {
    const { username, password } = req.body;

    if (!username || !password)
        return res.status(400).json({ error: "Username and password required" });

    try {
        const user = await User.findOne({ username });
        if (!user) return res.status(400).json({ error: "Invalid credentials" });

        // Compare password
        const valid = await bcrypt.compare(password, user.password);
        if (!valid) return res.status(400).json({ error: "Invalid credentials" });

        // Generate JWT
        const token = jwt.sign({ id: user._id, username }, JWT_SECRET, { expiresIn: '7d' });

        res.json({ message: "Login successful", token });
    } catch (err) {
        res.status(500).json({ error: "Internal server error" });
    }
});

// --------------------
// Sounds data
// --------------------
const sounds = {
    focus: [
        { name: "buddhist bell", url: "https://raw.githubusercontent.com/sri0681/sereneque/main/buddhist-like-singing-63340.mp3" },
        { name: "thunder", url: "https://raw.githubusercontent.com/sri0681/sereneque/main/dry-thunder-364468.mp3" },
        { name: "gentle rain", url: "https://raw.githubusercontent.com/sri0681/sereneque/main/gentle-rain-for-relaxation-and-sleep-337279.mp3" },
    ],
    meditation: [
        { name: "ocean", url: "https://raw.githubusercontent.com/sri0681/sereneque/main/ocean-75393.mp3" },
        { name: "ocean waves", url: "https://raw.githubusercontent.com/sri0681/sereneque/main/ocean-waves-250310.mp3" },
        { name: "flute", url: "https://raw.githubusercontent.com/sri0681/sereneque/main/relaxing-krishna-flute-music-deep-sleep-relaxing-music-292793.mp3" },
        { name: "glassy stone", url: "https://raw.githubusercontent.com/sri0681/sereneque/main/various-glassy-stone-windchime-sounds-48417%20-%20Copy.mp3" },
    ]
};

// --------------------
// Sounds endpoints
// --------------------
// You can restrict sounds to authenticated users by adding a middleware
app.get('/sounds', (req, res) => {
    res.json(sounds);
});

app.get('/sounds/:category', (req, res) => {
    const category = req.params.category.toLowerCase();
    if (sounds[category]) {
        res.json(sounds[category]);
    } else {
        res.status(404).json({ error: "Category not found" });
    }
});

// --------------------
// Start server
// --------------------
app.listen(port, () => {
    console.log(`Server running at http://localhost:${port}`);
});
