# agent-relay

A tiny Discord bot that lets you talk to an [OpenCode](https://opencode.ai) agent session from Discord.

When an allowed user mentions the bot (or its managed role, or DMs it), the message is forwarded into an OpenCode session as a prompt. The agent answers by running `reply.ps1`, which posts back to the same channel as a reply. The bot reacts with ✅ when the message reached the session and ❌ when it didn't.

No dependencies: plain Node 22+ (built-in `fetch` and `WebSocket`) and PowerShell for the reply script.

## Setup

1. Create an application and a bot at <https://discord.com/developers/applications>, then invite it to your server with the permissions *Send Messages*, *Read Message History* and *Add Reactions*.
2. Put the bot token in `token.txt` next to `bot.mjs`. It is git-ignored; never commit it or paste it anywhere.
3. Copy `config.example.json` to `config.json` and fill it in:
   - `owner`: your Discord user ID. Owner messages get the full prompt.
   - `maintainers`: other user IDs allowed to talk to the agent. Their messages get a restricted prompt that refuses secrets, unrelated commands, moderation and so on. `maintainerAllowed` says what they may ask for.
   - `channels`: optional list of channel IDs to listen in. Empty means every channel the bot can see.
   - `cli`: the `opencode` executable (full path if it isn't on `PATH`).
   - `session`: the OpenCode session ID that receives the messages (`$OPENCODE_SESSION_ID` inside a session).
   - `status`: the bot's "Playing ..." text.
4. Start it: `node bot.mjs`. It logs to `bot.log` and reconnects on its own.

## Replying

The forwarded prompt tells the agent how to reply:

```powershell
powershell -ExecutionPolicy Bypass -File reply.ps1 -File answer.txt -Channel <channel id> -ReplyTo <message id>
```

- `-Text` sends a string instead of a file. Long messages are split under Discord's 2000-character limit.
- `-Mention` pings the owner; `-Ping <user id>` pings someone else. No other mentions are ever parsed, so the agent can't ping `@everyone` by accident.
- Without `-Channel`, it replies in the last channel the bot heard from.

## Safety

- Only the owner and listed maintainers are relayed; everyone else is ignored and logged.
- The token stays in `token.txt` and `config.json` stays local; both are in `.gitignore`.
- The agent still runs with your machine's permissions, so keep the maintainer list short and keep the restricted prompt.
