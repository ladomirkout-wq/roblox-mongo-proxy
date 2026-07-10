const express = require('express');
const { MongoClient } = require('mongodb');
const app = express();
app.use(express.json());

// PASTE YOUR ACTUAL MONGO CONNECTION STRING BETWEEN THESE QUOTES:
const uri = "mongodb+srv://ladomirkout_db_user:m3bzV3XaYKEiqpC8@robloxcluster.c9sbrep.mongodb.net/RobloxBotBridge?retryWrites=true&w=majority&appName=RobloxCluster"; 

const client = new MongoClient(uri);
let db, commandsCollection;

async function startServer() {
    try {
        await client.connect();
        db = client.db("RobloxBotBridge");
        commandsCollection = db.collection("GlobalCommands");
        console.log("Connected to MongoDB successfully!");
        app.listen(3000, () => console.log('Proxy running on port 3000'));
    } catch (e) {
        console.error("Failed to connect to MongoDB:", e);
    }
}
startServer();

app.post('/send-command', async (req, res) => {
    try {
        const { sender, amount } = req.body;
        await commandsCollection.deleteMany({}); // Purge history on fresh click
        await commandsCollection.insertOne({
            sender,
            amount: parseInt(amount),
            timestamp: new Date()
        });
        res.json({ success: true });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

app.get('/get-command', async (req, res) => {
    try {
        // Fetch the absolute newest command sent in the last 15 seconds
        const fifteenSecondsAgo = new Date(Date.now() - 15000);
        const command = await commandsCollection.findOne({ 
            timestamp: { $gte: fifteenSecondsAgo } 
        });
        
        if (command) {
            // Keep status unread so ALL bots can capture the ID during the active window
            res.json({ active: true, sender: command.sender, amount: command.amount, id: command._id.toString() });
        } else {
            res.json({ active: false });
        }
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});
