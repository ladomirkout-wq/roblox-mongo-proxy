import asyncio
import os
import discord
from discord.ext import commands
from discord.ui import Button, View

intents = discord.Intents.default()
intents.message_content = True
bot = commands.Bot(command_prefix="$", intents=intents)

# Put your numeric Discord User ID here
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

        await interaction.response.send_message("Type the delay in seconds:", ephemeral=True)

        def check(m):
            return m.author.id == ALLOWED_USER_ID and m.channel.id == channel_id

        try:
            msg = await bot.wait_for("message", check=check, timeout=30.0)
            delay = float(msg.content)
            await msg.delete()

            task = asyncio.create_task(self.nuke_loop(interaction.channel, delay))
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

            await interaction.followup.send(f"Nuke activated. Sending hi every {delay} seconds.", view=stop_view, ephemeral=True)

        except ValueError:
            await interaction.followup.send("Error: Invalid number.", ephemeral=True)
        except asyncio.TimeoutError:
            await interaction.followup.send("Error: Timed out.", ephemeral=True)

    async def nuke_loop(self, channel, delay):
        try:
            while True:
                await channel.send("hi")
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

bot.run(os.environ.get("MTU0MjM2OTk4MzMxNTU3NDc5NA.G__AJX.ETfkz9c0d4eJaGRnILwqUcodveTWj4XwMgXC2A"))
