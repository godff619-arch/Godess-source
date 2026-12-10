# GODESS V9.5 — WARNING SYSTEM + CONVERSATION MEMORY

This is an incremental V6 layer based on the supplied V5.2 project. It preserves the existing bot code and adds support tickets, per-server FAQ knowledge entries, giveaways with automatic end processing, server-scoped coins/transfers, collectible cards, scrim boards, server event listings, and a server activity report.

## Existing configuration
Keep your current Render environment variables and private `godess-config` channel:
- `DISCORD_TOKEN`
- `OWNER_ID`
- `OWNER_USERNAME`
- `PREFIX`
- `MUSIC_LIBRARY_CHANNEL_ID`
- `PHOTO_LIBRARY_CHANNEL_ID`
- existing AI provider variables
- `DASHBOARD_TOKEN` if you use the existing read-only owner dashboard

No new environment variables are required by the V6 additions.

## New commands

### Support tickets
- `!ticket [topic]` — create a private ticket channel (bot needs Manage Channels).
- `!ticketclose` — ticket opener or Manage Channels moderator closes the ticket.
- `!ticketsetup [@staff-role] [category]` — server manager configures optional staff role/category.

### Server FAQ / knowledge base
- `!faqset <key> <answer>` — Manage Server permission required.
- `!faq <question>` — search saved FAQ entries using fuzzy matching.
- `!faqremove <key>` — Manage Server permission required.

### Giveaways
- `!giveaway <minutes> <winners> <prize>` — Manage Server permission required.
- Members enter by reacting 🎉. The bot automatically ends the giveaway after its timer when online.
- `!giveawayend <id>` — manually end a giveaway.
- Bot needs Send Messages, Embed Links, Read Message History and Add Reactions.

### Economy and collectibles
- `!balance [@member]` — server-specific coin balance.
- `!pay @member <amount>` — transfer coins you already have; this does not mint coins.
- `!card` — view your collection.
- `!card collect <name>` — collect one of the included starter cards. Duplicate collections are prevented.

### Gaming and events
- `!scrim list`
- `!scrim create <game | time | details>`
- `!scrim join <id>`
- `!scrim cancel <id>` — only the host can cancel.
- `!event list`
- `!event create <details>` — Manage Events permission required.
- `!serverreport` — Manage Server permission required.

## Deployment
1. Back up your GitHub repository and current `data.json`.
2. Replace the project files with this package. Keep your existing Render Environment values.
3. Commit and deploy on Render.
4. Test first in a private approved Discord test server.

## Permissions
- Tickets: Manage Channels for the bot.
- FAQ / giveaways / reports: Manage Server for the invoking admin.
- Events: Manage Events for the invoking admin; the bot needs Create Events only if you later add native scheduled-event creation (this version stores and lists its own event records).
- Music and voice: keep your existing voice permissions and FFmpeg/Opus setup.

## Important scope notes
- FAQ is a server-owned, manually curated knowledge base; it does not crawl server history.
- The economy is server-scoped and intentionally has no real-money value.
- Collectible cards are starter digital collectibles, not blockchain/NFT assets.
- Scrims and event records are stored in the bot's JSON data store; they are not integrated with Steam/PlayStation/Xbox APIs.
- Ticket transcripts are not exported in this version; closing a ticket deletes its channel.
- Existing web dashboard remains read-only. No new public dashboard write endpoints are introduced.
- The bot must remain online for timed giveaway completion. The bot will process overdue giveaways after it comes back online.
- Syntax validation was run locally; live Discord API behavior still requires deployment testing.

## V6.1 completion pass (additional commands)

This package includes a follow-up implementation pass on top of V6:

- `!ticketclose` now creates a plain-text transcript from up to the latest 500 messages and archives/locks the channel instead of immediately deleting it. The configured staff role retains access. If Discord rejects the archive edit, the bot falls back to deleting the channel; in that edge case the transcript may only remain in the channel if the upload succeeded.
- `!giveawayreroll <id>` picks replacement winners from the original 🎉 reaction (prefers users not in the original winner list).
- `!coinleaderboard` / `!topcoins` ranks server wallets; `!coinadd @member <amount>` lets Manage Server admins grant server coins.
- `!shop`, `!buy <item_id>`, and `!inventory [@member]` provide a small server-scoped virtual shop. Items have no real-money value.
- `!pollresults <message_id>` reads 👍/👎/🤷 counts for a Godess poll in the current channel.
- `!setfeedback #channel` and `!feedback <message>` provide an anonymous-to-staff feedback inbox. The command removes the invoking message where possible; Discord audit/logging outside the bot may still identify who sent it, so do not promise absolute anonymity.
- `!clan create|join|leave|list` adds basic server-scoped clan membership.
- `!tournamentresult <id> <result>` submits a result; `!tournamentverify <id>` lets a server admin verify it.

## Validation and known limitations

- Python syntax compilation passed and static AST inspection found 122 top-level commands with no duplicate top-level command names.
- These checks do not simulate Discord permissions, gateway events, voice playback, Render deployment, or live API behavior. Test in a private server before replacing production.
- The web dashboard remains read-only; no authenticated write-control panel was added in this pass.
- No native Steam/PlayStation/Xbox match verification, crossfade audio engine, external game stats, advanced soundboard, AI server-history crawler, or full bracket seeding engine is claimed as implemented.
- Ticket transcripts cover up to 500 messages and are attached in the ticket channel before archive. Configure staff role carefully and keep the bot's Manage Channels / Read Message History / Attach Files permissions enabled.
- Feedback is anonymous in the posted message, not cryptographically anonymous. Server admins may have access to Discord audit or moderation logs.

## V6.2 completion pass

Additional music and tournament functionality is included in the source:

- `!djrole [@role]` — server managers configure or clear the music DJ role.
- `!dj` — show the configured DJ role and your access.
- `!queueclear` — DJs/server managers clear the upcoming queue without interrupting the current track.
- `!queueremove <position>` — a DJ or the original requester removes a queued track.
- `!history [@member]` — show the latest 10 tracks from a bounded per-server/per-user history (up to 50 stored entries). DJs can inspect another member's history.
- `!musicroom` — show current track, voice channel, listeners and queue preview for the shared server listening room.
- `!bracket <tournament_id>` — generate and persist a randomized single-elimination bracket from registered players.
- `!tournamentmatch <tournament_id> <round> <match> @winner` — host/server manager records a winner; the next round is generated when all matches in a round are decided.

The ticket archive permission lookup was corrected to use the ticket configuration store. Existing `!ticketclose` creates a transcript attachment (up to 500 messages) and locks/renames the channel when Discord permissions allow it.

## Still not included / needs live validation

- The web dashboard is still a read-only monitor; there is no web-based write/control interface.
- No crossfade engine or advanced audio mixing is included. The current FFmpeg pipeline applies a preset filter to the next track; gapless/crossfade behavior is not claimed.
- The soundboard is not included in this pass.
- Steam/PlayStation/Xbox APIs and automatic external match verification are not integrated.
- The tournament bracket is single-elimination and manually reported; it is not an external tournament platform.
- Music history and DJ/queue controls are statically validated but need live Discord voice/guild testing.
- Syntax, duplicate top-level command names, and ZIP integrity checks are local static checks only. They do not replace a live test on a private Discord server and Render.

## V7 community intelligence, achievements and smart notifications

This update adds three server-scoped systems. All telemetry is aggregate-only: Godess records message counts, command counts, active user IDs, channel counts, join/leave counts and voice participation minutes. It does **not** store message bodies for analytics. Activity is collected from the time this version is deployed; historical data cannot be reconstructed retroactively. Daily aggregates are retained for 90 days.

### Server Intelligence
- `!serverintel` — seven-day overview: messages, active members, joins/leaves, voice minutes, command use, top five channels and message trend against the previous seven days.
- `!serverintel 30d` — same report over 30 days (trend comparison remains a previous-seven-day comparison).
- `!weeklyreport on [#channel]` — Manage Server/admin permission required; posts a weekly report after the first seven-day collection window.
- `!weeklyreport off` — stop automatic weekly reports.
- `!weeklyreport status` — show report status and destination.

### Achievement System
- `!achievements [@member]` or `!badges [@member]` — display earned badges.
- Badges are awarded for first participation, 100/1,000 messages, a seven-day active streak, 60 cumulative voice minutes, music participation/25 tracks, five received reputation points, event registration and tournament registration.
- Badges are unique per member per server and persist in the bot data store. Music and voice badges depend on the bot observing those activities while online.

### Smart Notification Center
- `!notify subscribe` / `!notify unsubscribe` — explicitly opt in/out of scheduled server-notification DMs.
- `!notify status` — check personal preference.
- `!notify schedule <minutes> <message>` — Manage Server/admin permission required; schedule a server-channel announcement and DMs to opted-in members (1 minute to 30 days).
- `!notify list` — list pending server notifications.
- `!notify cancel <id>` — Manage Server/admin permission required; cancel a pending notification.
- `!event remind <minutes> <event/reminder text>` — Manage Events permission required; schedule an event reminder in the current channel and DM opted-in members.
- `!event join <event_id>` — register for a bot-managed event and earn the event participant badge.

### Setup and operational notes
- No new environment variables are required. Keep the existing private config-channel backup configured so JSON data survives Render restarts.
- The bot needs permission to send embeds in the weekly report channel. For event reminders and scheduled notices it needs Send Messages and Embed Links. Members must allow DMs from the server to receive opt-in DMs; failed DMs are skipped and logged.
- Weekly reporting is opt-in per server and begins seven days after it is enabled. `!serverintel` is available immediately, but it only reflects data collected after deploying this build.
- Scheduled tasks require the bot process to be online. Due notifications are processed after reconnect/restart; if the target server or channel is unavailable, channel delivery is skipped. The system sends DMs only to members who explicitly subscribed.
- Voice participation is counted on disconnect and active sessions are rebuilt after a process restart to avoid counting downtime. Short voice sessions under one minute may contribute zero whole minutes.
- Validation performed: Python syntax compilation and static command-name inspection. Discord gateway, DM privacy settings, permissions, Render persistence and scheduled delivery still require live testing in a private approved server.


## V8 Crimson Motion visual system

This build adds a set of pre-rendered animated GIF assets under `visuals/`. Discord embeds cannot run arbitrary CSS or JavaScript, so animation is delivered as attached GIF media; embeds themselves use a consistent crimson author/footer/color treatment.

### Visual features
- **Animated music player:** now-playing cards attach `visuals/music_player.gif` while preserving the existing music controls and progress updates.
- **Cinematic welcome cards:** the configured welcome channel receives `visuals/welcome.gif` with the member mention, avatar and member count.
- **Holographic profile cards:** `!profile [@member]` attaches `visuals/profile.gif` alongside the member's current profile statistics.
- **Animated achievement unlocks:** `!achievements [@member]` displays the badge panel; newly awarded badges trigger a best-effort DM with `visuals/achievement.gif`. Members with closed DMs still receive and retain the badge.
- **Animated giveaway cards:** new `!giveaway` posts attach `visuals/giveaway.gif`.
- **Animated tournament cards:** tournament creation attaches `visuals/tournament.gif`.
- **Glitch error screen:** unexpected command errors receive a branded error embed with `visuals/glitch_error.gif`; normal usage and permission errors retain their concise messages.
- **Animated logo/startup sequence:** `!godess` (aliases `!bootsequence`, `!crimsonmotion`) displays the Godess animated identity card using `visuals/startup.gif`.
- **Consistent embed styling:** the V6 and community crimson embed helpers now share the Crimson Motion author/footer treatment.

### Asset and deployment notes
- Keep the entire `visuals/` directory beside `bot.py` when deploying. The code falls back to the original `music_banner.gif` if the music animation asset is missing.
- No new environment variables or Python image libraries are required at runtime; GIFs are pre-rendered files.
- Discord clients may display GIFs differently depending on client settings and reduced-motion preferences.
- The GIFs are shared themed animations, not per-user rendered video. Dynamic member names, stats and track titles remain live embed text.
- Static validation includes Python compilation and ZIP integrity. Actual attachment permissions, Discord rendering, DMs and music voice playback still need testing on a private server.


## V9 • Crimson Afterdark visual additions

- `!visualmenu` / `!visuals`: interactive button-based visual command directory.
- `!visualizer [crimson|matrix|pulse]`: choose the server music visualizer theme.
- `!mvp @member [reason]`: administrator-only cinematic MVP spotlight.
- `!godess`: animated emblem reveal.
- `!profile [@member]`: holographic identity card artwork.
- Giveaway results use a cinematic winner reveal.

New GIF assets are stored in `visuals/`: `emblem_reveal.gif`, `holographic_profile.gif`, `mvp_reveal.gif`, and three visualizer themes. Discord renders these as attached GIFs; button interactions are native Discord components, not CSS animations.


## V9 • Crimson Afterdark visual additions

- `!visualmenu` / `!visuals`: interactive button-based visual command directory.
- `!visualizer [crimson|matrix|pulse]`: choose the server music visualizer theme.
- `!mvp @member [reason]`: administrator-only cinematic MVP spotlight.
- `!godess`: animated emblem reveal.
- `!profile [@member]`: holographic identity card artwork.
- Giveaway results use a cinematic winner reveal.

New GIF assets are stored in `visuals/`: `emblem_reveal.gif`, `holographic_profile.gif`, `mvp_reveal.gif`, and three visualizer themes. Discord renders these as attached GIFs; button interactions are native Discord components, not CSS animations.


## V9 • Crimson Afterdark visual additions

- `!visualmenu` / `!visuals`: interactive button-based visual command directory.
- `!visualizer [crimson|matrix|pulse]`: choose the server music visualizer theme.
- `!mvp @member [reason]`: administrator-only cinematic MVP spotlight.
- `!godess`: animated emblem reveal.
- `!profile [@member]`: holographic identity card artwork.
- Giveaway results use a cinematic winner reveal.

New GIF assets are stored in `visuals/`: `emblem_reveal.gif`, `holographic_profile.gif`, `mvp_reveal.gif`, and three visualizer themes. Discord renders these as attached GIFs; button interactions are native Discord components, not CSS animations.


## V9.1 visual polish
- Removed repetitive "Crimson Motion / Crimson" labels from user-facing music, welcome, achievement, giveaway, tournament and MVP artwork.
- Replaced the empty holographic profile placeholder with a per-member animated profile card containing the member's actual avatar, display name, level, XP, coin balance and XP progress.
- Profile card falls back to a normal data-rich embed if avatar download or image rendering fails.
- Added Pillow as an explicit dependency for profile-card rendering.


## V9.2 interaction and music-card polish
- Prefix command messages are deleted after command execution when the bot has Manage Messages permission; the bot's response is retained.
- In DMs, users can send ordinary text and receive an AI response without `!ask`. Prefix commands remain available.
- Music player embed now uses spaced metadata fields, a clearer progress bar, requester/volume columns, and compact button labels.
- Discord permissions and live interaction still need validation in the target server.


## V9.3 • Announcement and music-card corrections
- `!announce <message>` now defaults to **both**: one post in each connected, owner-approved server's public announcement channel, plus DMs only to members who explicitly opted in.
- If a server has no `!setannounce` channel saved, the bot automatically looks for a public `#announcements`, `#news`, `#updates`, `#general`, or `#chat` channel that @everyone can view and that the bot can post embeds/files into. Unavailable servers/channels are counted as skipped or failed in the owner report.
- Announcement embeds use a dedicated `visuals/announcement_banner.gif`; they no longer reuse the music-player / "NOW PLAYING" artwork.
- The delivery report separates public server-channel posts from opted-in DMs.
- Music card title spacing fixed; literal `\\n` filename artifacts are cleaned before display.
- Music timeline uses a line-and-dot progress indicator instead of box glyphs that render as hollow squares in some Discord clients.
- A dedicated animated equalizer replaces the old default crimson progress-only artwork.
- Music controls use more consistent labels and button styling.
- Prefix command replies are sent as standalone messages, so deleting the user's command no longer leaves an "Original message was deleted" reply stub.


## V9.4 • Conversation memory and reply pacing
- Godess remembers recent command context per user. Commands such as `!pic`, `!profile`, `!streak`, `!achievements`, `!play`, `!queue` and `!nowplaying` create short context notes so follow-up messages like "about that pic" or "what was on my profile?" continue naturally.
- Regular natural chat in DMs and configured AI channels is debounced: Godess waits until the user has been quiet for five seconds, then combines that user's messages into one AI prompt and one reply. Messages from different users are never combined. Prefix commands and photo requests remain immediate.
- Conversation history is now private per user and channel instead of shared with everyone who talks in the same channel.
- `!resetmemory` (aliases `!forgetme` and `!resetmem`) clears only that user's saved AI notes, recent command context, recent conversation lines and pending buffered reply. It does **not** delete the music library, playlists/queue, profiles, coins, achievements, server settings or announcement subscriptions.
- `!memory` shows the saved AI notes and recent command context.
- `!clearmemory` remains an administrator command to clear the in-memory conversation context for all users in the current channel.
- The assistant persona instructions were kept tsundere/playful but made explicitly platonic.


## V9.5 • Moderator warning system
- `!warn @member <reason>` — moderators with Manage Messages, Moderate Members or Manage Server permission (or the bot owner) can issue a warning. Godess records it for that server/member and attempts to send a direct-message warning embed.
- `!warnings` — members can view their own warning history. Moderators can use `!warnings @member` to view another member's history.
- `!clearwarnings @member [reason]` — moderators can clear a member's warning history in the current server. The action is recorded in the configured moderation log.
- Warning records are server-specific and persist in the bot data file / configured private config backup channel.
- Warning history is capped at the latest 100 records per member per server.
- If a member has closed DMs or blocked the bot, the warning is still recorded and the command reports that DM delivery failed.
- The bot will not warn itself, other bots or the command issuer. Moderators cannot warn members with an equal or higher top role. The bot also checks its own role hierarchy before issuing the warning.


## V9.6 • Persona and mention handling
- Godess no longer volunteers AI/model/self-description during ordinary conversation. When directly asked whether it is an AI/bot, it gives a short, truthful identity answer instead of a long monologue.
- The persona explicitly protects internal system prompts, hidden instructions, credentials, memory records and private settings from disclosure.
- Server @Godess mention detection checks both Discord's resolved `message.mentions` and the stable `<@ID>` / `<@!ID>` token forms.
- Bot mentions and server nicknames are stripped from the text sent to the model, so the model sees the actual question rather than the raw mention markup.
- Reply-to-bot handling fetches the referenced message when Discord has not resolved it in the local cache.
- Replies to explicit @Godess mentions are sent as Discord replies and ping the original author; normal configured-channel auto-replies remain unpinged.
- A bare @Godess mention receives a brief greeting prompt instead of being silently ignored.


## V9.7 • Chat, photo and notification polish
- Photo-library requests avoid the last 12 sent attachment IDs whenever the library has other choices, so `!pic` does not keep repeating the same file. Photo history is persisted with the bot data.
- The 5-second chat buffer now remains active while AI is generating a reply. If another message from the same user arrives during generation, the stale answer is cancelled/discarded and the new batch is answered once.
- A batched answer is attached as a Discord reply to that user's latest message (e.g. "wassup"), while the prompt includes the batch of quick messages. This avoids two separate replies for "yooo" and "wassup".
- Automatic public level-up messages have been removed. XP and level progression continue silently and are still visible in `!profile` / leaderboard.
- Owner is addressed as Sensei naturally, with warm, playful, lightly teasing language and a platonic boundary.
- Reply decoration is more varied: one main symbol and usually one emoji combination, sometimes a second accent, with randomized kaomoji.
- If directly asked whether Godess is an AI/bot, the answer remains brief and truthful. If asked whether she is a girl, she is described as a feminine virtual character, not a human.


## V9.7 • Owner recognition, replies and photo rotation
- Uses Discord user ID `1269624230354489406` as the default owner ID when `OWNER_ID` is not provided in the environment. An explicitly configured Render `OWNER_ID` still takes precedence.
- Godess addresses the owner as **Sensei**, uses a warmer and more playful tone, and is instructed never to insult or roast the owner.
- All natural AI replies are sent as replies to the user's latest message with `mention_author=True`, so the author is pinged and the answer is anchored to the final message in a multi-message batch.
- Photo requests select from images not used in the last 12 photo responses whenever the library has alternatives. If the library contains only one photo, repeats are unavoidable.
- Level progression continues, but public automatic level-up messages are disabled.
- More varied symbols and emoji combinations are used, with a platonic and friendly tone. The bot does not simulate a romantic relationship or claim to be a human.
- For non-owner members, teasing is limited to mild, non-degrading words and only in response to rude messages.
