import asyncio
import os
import discord
from discord.ext import commands
from discord.ui import Button, View
from flask import Flask
from threading import Thread

# 1. Setup the Web Server natively
app = Flask('')

@app.route('/')
def home():
    return "Bot is online"

def run_web_server():
    port = int(os.environ.get("PORT", 8080))
    app.run(host='0.0.0.0', port=port)

# 2. Setup the Discord Bot (Prefix fixed to clean \$)
intents = discord.Intents.default()
intents.message_content = True
bot = commands.Bot(command_prefix="\$", intents=intents)

# YOUR INSTALLED USER ID CONFIGURATION
ALLOWED_USER_ID = 1099276591797911572  

nuke_tasks = {}

class NukeControlView(discord.ui.View):
    def __init__(self):
        super().__init__(timeout=None)

    @discord.ui.button(label="Nuke Em", style=discord.ButtonStyle.danger, custom_id="nuke_em")
    async def nuke_callback(self, interaction: discord.Interaction, button: Button):
        if interaction.user.id != ALLOWED_USER_ID:
            await interaction.response.send_message("Error: No permission.", ephemeral=True)
            return

        channel_id = interaction.channel_id

        if channel_id in nuke_tasks and not nuke_tasks[channel_id].done():
            await interaction.response.send_message("Warning: Loop already running.", ephemeral=True)
            return

        await interaction.response.send_message("Step 1/3: Type your custom message:", ephemeral=True)
        
        def check(m):
            return m.author.id == ALLOWED_USER_ID and m.channel.id == channel_id

        try:
            msg_text = await bot.wait_for("message", check=check, timeout=30.0)
            custom_message = msg_text.content
            await msg_text.delete()

            await interaction.followup.send("Step 2/3: Paste your image/GIF link (or type `none` to skip):", ephemeral=True)
            msg_img = await bot.wait_for("message", check=check, timeout=30.0)
            img_url = msg_img.content if msg_img.content.lower() != "none" else None
            await msg_img.delete()

            await interaction.followup.send("Step 3/3: Type the delay in seconds:", ephemeral=True)
            msg_delay = await bot.wait_for("message", check=check, timeout=30.0)
            delay = float(msg_delay.content)
            await msg_delay.delete()

            task = asyncio.create_task(self.nuke_loop(interaction.channel, delay, custom_message, img_url))
            nuke_tasks[channel_id] = task

            stop_view = View(timeout=None)
            stop_btn = Button(label="Stop Nuke", style=discord.ButtonStyle.success, custom_id="stop_nuke")

            async def stop_callback(stop_inter: discord.Interaction):
                if stop_inter.user.id != ALLOWED_USER_ID:
                    await stop_inter.response.send_message("Error: No permission.", ephemeral=True)
                    return
                if channel_id in nuke_tasks:
                    nuke_tasks[channel_id].cancel()
                    del nuke_tasks[channel_id]
                await stop_inter.response.send_message("Nuke stopped.", ephemeral=True)
                await stop_inter.message.delete()

            stop_btn.callback = stop_callback
            stop_view.add_item(stop_btn)

            await interaction.followup.send(f"Nuke activated. Looping message every {delay} seconds.", view=stop_view, ephemeral=True)

        except ValueError:
            await interaction.followup.send("Error: Invalid input. Trigger button again.", ephemeral=True)
        except asyncio.TimeoutError:
            await interaction.followup.send("Error: Timed out waiting for input.", ephemeral=True)

    async def nuke_loop(self, channel, delay, text, img_url):
        try:
            while True:
                if img_url:
                    await channel.send(f"{text}\n{img_url}")
                else:
                    await channel.send(text)
                await asyncio.sleep(delay)
        except asyncio.CancelledError:
            pass

@bot.event
async def on_ready():
    print(f"Logged in as {bot.user}")

@bot.command()
async def setup_nuke(ctx):
    if ctx.author.id != ALLOWED_USER_ID:
        await ctx.message.delete()
        return

    await ctx.send("Private Control Panel Initialized.", view=NukeControlView(), ephemeral=True)
    await ctx.message.delete()

def run_bot():
    asyncio.run(bot.start("MTU0MjM2OTk4MzMxNTU3NDc5NA.G__AJX.ETfkz9c0d4eJaGRnILwqUcodveTWj4XwMgXC2A"))

if __name__ == "__main__":
    Thread(target=run_bot).start()
    port = int(os.environ.get("PORT", 8080))
    app.run(host='0.0.0.0', port=port)

