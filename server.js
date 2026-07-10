const express = require('express');
const { MongoClient } = require('mongodb');
const app = express();
app.use(express.json());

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
        await commandsCollection.deleteMany({ status: "unread" });
        await commandsCollection.insertOne({
            sender,
            amount: parseInt(amount),
            status: "unread",
            timestamp: new Date()
        });
        res.json({ success: true });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

app.get('/get-command', async (req, res) => {
    try {
        const command = await commandsCollection.findOne({ status: "unread" });
        if (command) {
            await commandsCollection.updateOne({ _id: command._id }, { $set: { status: "processed" } });
            res.json({ active: true, sender: command.sender, amount: command.amount });
        } else {
            res.json({ active: false });
        }
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});
