// node guides.mjs: writes the guide pages (phone-sync/index.html and so on) and sitemap.xml. Run it after changing anything here.
// Each page answers one thing people search for. Only say what Spicetube really does.
import fs from 'node:fs';
const SITE = 'https://spicetube.in', GIT = 'https://github.com/necromancer302323/spicetube', root = new URL('./', import.meta.url);
const install = ['<a href="/#install">Download Spicetube</a> and add it to your browser. It’s free and works in Chrome, Edge, Brave, Vivaldi, Opera and Firefox on Mac and Windows, and in Safari on Mac.', 'Open <a href="https://music.youtube.com">music.youtube.com</a>. A flame button appears in the bottom left corner.'];
const fromMarket = (n) => `Click the flame, open the <b>Marketplace</b> and press <b>Install</b> on ${n}.`;
const ad = ['Does it work in the phone app?', 'No. Spicetube works with YouTube Music in a browser on a computer. The YouTube Music app on a phone can’t be changed this way.'];
const free = ['Is it free, and do I need Premium?', 'Spicetube is free and has no accounts. You don’t need YouTube Music Premium to use it.'];

// path, title (shown in search results), description, short name, heading, answer, clip, alt text, steps, questions, extra html
const pages = [
  { path: 'phone-sync', name: 'Control it from your phone', title: 'Control YouTube Music on your computer from your phone',
    desc: 'Use your phone as a remote for YouTube Music on a Mac or Windows computer, like Spotify Connect. Play, pause, skip and change volume. Free.',
    answer: 'YouTube Music can cast to TVs and speakers, but a computer doesn’t normally show up in that list. Spicetube’s <b>Phone Sync</b> adds your computer to it. You tap Cast in the YouTube Music app on your iPhone or Android phone, choose your computer, and both show the same song, queue and volume. It works much like Spotify Connect.',
    clip: 'phone-sync', alt: 'A phone and a computer playing the same song in YouTube Music',
    steps: [...install, 'Keep YouTube Music open on the computer, with the phone on the same Wi-Fi. The installer sets up the small phone helper for you.', 'On your phone, open the YouTube Music app, tap <b>Cast</b> and choose your computer.', 'Play, pause, skip and change the volume from either one.'],
    qs: [['How can I phone sync in YouTube Music?', 'Install Spicetube on the computer, open YouTube Music there, then tap Cast in the YouTube Music app on your phone and choose the computer. That’s Phone Sync: the phone becomes a remote, and both show the same song.'],
      ['Does YouTube Music have something like Spotify Connect?', 'For speakers and TVs, yes, through Cast. For a computer, not by itself. Phone Sync fills that gap.'],
      ['Can I change songs on my laptop from my iPhone or Android phone?', 'Yes. Both work, because it uses the normal YouTube Music app. There’s no extra app to install on the phone.'],
      ['Can I use YouTube Music on several devices at once?', 'With Phone Sync, one computer plays the music and your phone controls it, so they act as one player. It doesn’t play the same song out loud on several devices. Music that’s already playing on the phone moves to the computer when you tap Cast.'],
      ['What if they’re on different Wi-Fi networks?', 'Press Phone Sync in the player bar, then Show TV code. On the phone, tap Cast, then Link with TV code. Not every version of the phone app has this. The link lasts about 5 days, then needs a new code.'],
      ['My computer isn’t in the Cast list', 'On a Mac, allow Spicetube Connect under System Settings, Privacy &amp; Security, Local Network. On Windows, allow private networks when the firewall asks. On an iPhone, allow Local Network for YouTube Music in Settings.'], free] },
  { path: 'youtube-music-themes', name: 'Add themes', title: 'How to add themes to YouTube Music (151 free themes)',
    desc: 'Change how YouTube Music looks on your computer. 151 free themes including Catppuccin, Nord, Dracula and light themes, each added with one click.',
    answer: 'YouTube Music has no theme setting of its own. On a computer you can add themes with a browser extension. Spicetube comes with a <b>Themes</b> page inside YouTube Music, where each theme has a preview and turns on with one click. There are 151 to choose from, in dark, light and full-makeover styles.',
    steps: [...install, 'Click the flame and choose <b>Themes</b>.', 'Click any theme to turn it on. Click another to switch.'],
    extra: () => `<h2>A few of the themes</h2><div class="pics">${[['catppuccin-mocha', 'Catppuccin Mocha'], ['nord', 'Nord'], ['dracula', 'Dracula'], ['tokyo-night', 'Tokyo Night'], ['gruvbox', 'Gruvbox'], ['rose-pine', 'Rose Pine'], ['spotify-green', 'Spotify Green'], ['midnight-black', 'Midnight Black'], ['catppuccin-latte', 'Catppuccin Latte'], ['magazine-ink', 'Magazine Ink'], ['retro-desktop-classic', 'Retro Desktop Classic'], ['neon-cyan', 'Neon Cyan']].map(([f, n]) => `<figure><img src="/themes/${f}-960.webp" width="960" height="600" loading="lazy" alt="YouTube Music with the ${n} theme"><figcaption>${n}</figcaption></figure>`).join('')}</div><p><a href="/#themes">See all 151 themes</a></p>`,
    qs: [['Can I change the colour of YouTube Music?', 'Yes. Any of the themes changes the colours of the whole app, and you can switch back at any time.'],
      ['Does YouTube Music have a light mode?', 'The website is dark only. Spicetube’s light themes, such as Catppuccin Latte, Snow and GitHub Light, give it a light look.'],
      ['Can the colours follow the album cover?', 'Yes. Install Dynamic Colors from the Marketplace and the app takes its colours from the cover, changing with every song. Glass puts the blurred cover behind the whole app.'],
      ['Can I make my own theme?', `Yes. Spicetube accepts your own CSS, and colour files in Spicetify’s color.ini format. See the <a href="${GIT}#add-your-own">guide on GitHub</a>.`], ['Does each account keep its own theme?', 'Yes. If you switch YouTube Music accounts, each one keeps its own theme and turned-on extensions.'], ad] },
  { path: 'block-ads', name: 'Block ads', title: 'How to block ads in YouTube Music on a computer',
    desc: 'Stop ads between songs in YouTube Music in your browser on Mac or Windows. What works, what doesn’t, and when Premium is the better choice.',
    answer: 'There are two ways to stop ads in YouTube Music. <b>YouTube Music Premium</b> is the official one and works on every device. On a computer, a browser extension can also block them. Spicetube includes an <b>Ad Blocker</b> that’s on from the start. It removes ads between songs and the Get Premium pop-ups.',
    steps: [...install, 'Play some music. The Ad Blocker is already on, so there’s nothing to set up.', 'To turn it off, click the flame, open the <b>Marketplace</b>, then <b>Installed</b>, switch off Ad Blocker and reload the page.'],
    qs: [['How can I listen to YouTube Music without ads?', 'On every device, with YouTube Music Premium. In a browser on a computer, an ad blocker such as the one in Spicetube also works.'],
      ['Can I block ads in the YouTube Music phone app?', 'Not with Spicetube. It only works in a browser on a computer.'],
      ['Does it always work?', 'Not always. YouTube changes how its ads work from time to time, and an ad can get through until Spicetube is updated. When one does, Spicetube mutes it and skips through it quickly.'],
      ['Is it allowed?', 'Blocking ads goes against YouTube’s terms, so it’s your choice. Ads and Premium are also how artists get paid. If you can, Premium supports them.'],
      ['Does it give me the other Premium features?', 'No. It doesn’t unlock downloads, higher sound quality or anything else that comes with Premium.'], ['Can it skip talking in music videos?', 'Yes. Install Skip Non-Music Parts from the Marketplace. It jumps over talking and long intros, using the SponsorBlock list.'], ad] },
  { path: 'synced-lyrics', name: 'Synced lyrics', title: 'How to get synced lyrics in YouTube Music on a computer',
    desc: 'Show lyrics that follow the song line by line in YouTube Music on Mac or Windows. Click a line to jump to it. Free browser extension.',
    answer: 'The <b>Synced Lyrics</b> extension in Spicetube shows lyrics that move with the song in YouTube Music on your computer. The line being sung lights up, and clicking any line jumps the song there. It works on its own page, in a small panel and in full screen.',
    clip: 'synced-lyrics', alt: 'Lyrics following a song line by line in YouTube Music', steps: [...install, fromMarket('Synced Lyrics'), 'Play a song and click the lyrics button in the player bar.'],
    qs: [['How can I see lyrics in full screen?', 'Install Full App Display too. It fills the window with the cover and controls, and shows the lyrics next to them.'],
      ['Can I use it for karaoke?', 'You can sing along, because each line lights up in time. It doesn’t remove the singer’s voice.'],
      ['Where do the lyrics come from?', 'It looks in LRCLIB, KuGou and YouTube Music itself. KuGou isn’t available in Safari. You can change the settings by right-clicking the lyrics button.'],
      ['Why does a song have no synced lyrics?', 'Nobody has added timed lyrics for it yet. That’s more common with new or less known songs.'], ['Can I see lyrics while using other apps?', 'Yes. The <a href="/mini-player">Mini Player</a> is a small window with the cover, lyrics and controls. In Chrome, Edge and similar browsers it stays on top of your other apps.'], free] },
  { path: 'equalizer', name: 'Equalizer', title: 'YouTube Music equalizer for your computer (free)',
    desc: 'Add a 6-band equalizer to YouTube Music in your browser, with Bass Boost, Vocal, Treble and other presets. Free for Mac and Windows.',
    answer: 'YouTube Music in a browser has no equalizer. Spicetube adds a <b>6-band equalizer</b> to the player bar, with presets for Bass Boost, Vocal, Treble, Electronic, Acoustic and Late Night. You can also move each band yourself.',
    clip: 'equalizer', alt: 'The six-band equalizer open in YouTube Music', steps: [...install, fromMarket('Equalizer'), 'Click the bars in the player bar and choose a preset, or move the sliders.'],
    qs: [['Does YouTube Music have an equalizer on PC or Mac?', 'Not by itself. In a browser you need an extension, such as the one in Spicetube.'],
      ['How do I get more bass?', 'Choose Bass Boost. It raises the three lowest bands. If the sound starts to crackle, lower the sliders a little.'], ['Does it change other tabs or apps?', 'No. It only changes the sound of YouTube Music.'],
      ['Can I see the real sound quality?', 'Yes. Install Audio Quality to see the bitrate you’re really getting, and whether a better one is available.'], free] },
  { path: 'spotify-to-youtube-music', name: 'Move Spotify playlists', title: 'Transfer Spotify playlists to YouTube Music for free',
    desc: 'Copy your Spotify playlists to YouTube Music with a link or a CSV file. Free, with no API keys, and you check every song before it’s added.',
    answer: 'Spicetube has <b>Spotify Import</b> built in. Paste a link to a public Spotify playlist or album, check the songs it found, and press one button to make the same playlist in YouTube Music. It’s free, and you don’t sign in to Spotify.',
    clip: 'spotify-import', alt: 'Importing a Spotify playlist into YouTube Music', steps: [...install, 'Click the flame and choose <b>Spotify Import</b>.', 'Paste the link to a public Spotify playlist or album.', 'Look over the matches, then press <b>Create playlist</b>. Nothing is added before that.'],
    qs: [['How can I switch from Spotify to YouTube Music?', 'Move your playlists one at a time with Spotify Import. For your Liked Songs, use a CSV file from exportify.net.'],
      ['Is there a limit?', 'A link brings over the first 100 songs. For longer playlists, private ones and Liked Songs, export a CSV file from <a href="https://exportify.net">exportify.net</a> and choose that file instead.'],
      ['Does it change my Spotify playlist?', 'No. It only reads the playlist and makes a copy in YouTube Music.'], ['What if a song is wrong or missing?', 'You see every match before the playlist is made, so you can spot wrong ones first. A song that isn’t on YouTube Music can’t be added.'], free] },
  { path: 'sleep-timer', name: 'Sleep timer', title: 'How to set a sleep timer in YouTube Music on a computer',
    desc: 'Make YouTube Music stop by itself on your computer after 5 to 90 minutes or at the end of the song, with a gentle fade-out. Free.',
    answer: 'Spicetube’s <b>Sleep Timer</b> pauses YouTube Music in your browser after 5, 15, 30, 45, 60 or 90 minutes, or when the current song ends. The music fades out over the last 10 seconds, so it doesn’t stop suddenly.',
    clip: 'sleep-timer', alt: 'Setting a sleep timer in YouTube Music', steps: [...install, fromMarket('Sleep Timer'), 'Click the clock in the player bar and choose a time.'],
    qs: [['Can YouTube Music turn off by itself at night?', 'Yes, with the Sleep Timer. It pauses the music. It doesn’t shut down the computer.'],
      ['How do I stop “Are you still listening?” instead?', 'Install Never Pause. It answers that question for you, so the music keeps going.'], ['Can I change the speed or loop a part?', 'Yes. Playback Speed goes from 0.5x to 2x, and Loopy Loop repeats the part of a song you choose. See <a href="/playback-speed">speed and loop</a>.'], free] },
  { path: 'mini-player', name: 'Mini player', title: 'YouTube Music mini player that stays on top',
    desc: 'Keep YouTube Music in a small window on top of your other apps, with the cover, controls and lyrics. Free for Mac and Windows.',
    answer: 'Spicetube’s <b>Mini Player</b> opens a small window with the album cover, controls and lyrics. In Chrome, Edge, Brave, Vivaldi and Opera it stays on top of your other apps, so you can change songs while you work or play.',
    clip: 'mini-player', alt: 'A small YouTube Music player on top of another app', steps: [...install, fromMarket('Mini Player'), 'Click the mini player button in the player bar. Drag the window wherever you like.'],
    qs: [['Does it stay on top in Safari and Firefox?', 'No. There it opens as an ordinary small window, because those browsers don’t offer a window that stays on top.'], ['Can I close YouTube Music and keep the mini player?', 'No. The music plays in the YouTube Music tab, so keep that open. You can put its window away.'],
      ['How do I know which song is playing?', 'Install Song Notifications. When a new song starts while you’re in another app, a small message shows its name and cover.'], free] },
  { path: 'playback-speed', name: 'Speed and loop', title: 'Change speed or loop part of a song in YouTube Music',
    desc: 'Slow down, speed up or repeat one part of a song in YouTube Music on your computer. From 0.5x to 2x, with an A-B loop. Free.',
    answer: 'Two Spicetube extensions do this on a computer. <b>Playback Speed</b> plays songs from 0.5x to 2x, and <b>Loopy Loop</b> repeats just the part you choose, called an A-B loop. They’re useful for learning an instrument, practising a dance or making a song faster.',
    clip: 'loopy-loop', alt: 'Repeating one part of a song in YouTube Music', steps: [...install, 'Click the flame, open the <b>Marketplace</b> and press <b>Install</b> on Playback Speed, Loopy Loop or both.', 'For speed, click the speed button to go faster and right-click it to go slower.', 'For a loop, click A-B where it should start, and again where it should end. Click a third time to clear it.'],
    qs: [['How can I slow down a song in YouTube Music?', 'Right-click the speed button. The slower steps are 0.9x, 0.75x and 0.5x.'], ['Does it remember my choice?', 'Yes. The speed stays for the next songs, and a loop is saved with its song.'], ['How do I repeat a whole song?', 'You don’t need an extension for that. Use the repeat button in YouTube Music’s own player bar.'], free] },
  { path: 'listening-stats', name: 'Listening stats', title: 'See your top songs and artists in YouTube Music any time',
    desc: 'Your most played songs, top artists and listening time in YouTube Music for the last 7, 30 or 180 days, without waiting for the yearly Recap.',
    answer: 'Spicetube’s <b>Listening Stats</b> shows your top songs, top artists and listening time for the last 7, 30 or 180 days. It’s like a small Recap or Wrapped you can open whenever you want. The numbers stay on your computer.',
    clip: 'listening-stats', alt: 'Top songs and artists in YouTube Music', steps: [...install, fromMarket('Listening Stats'), 'Listen to music as usual. It counts from the moment you turn it on.', 'Click the flame and choose <b>Listening Stats</b>.'],
    qs: [['Does it show what I played before?', 'No. It starts counting when you install it, and only counts what you play on that computer.'], ['What counts as a play?', 'Listening to a song for 30 seconds, or half of a short one.'], ['Who can see my stats?', 'Only you. They’re stored in your browser and aren’t sent anywhere.'], free] },
  { path: 'organize-playlists', name: 'Organize playlists', title: 'Sort playlists and make playlist folders in YouTube Music',
    desc: 'Put YouTube Music playlists into folders, sort a playlist by title, artist, album or length, and save a song to several playlists at once. Free.',
    answer: 'YouTube Music’s website has no playlist folders. Spicetube adds them with <b>Playlist Folders</b>. <b>Playlist Sort and Filter</b> searches and sorts any playlist, and <b>Save to Several Playlists</b> adds one song to many playlists in one go.',
    clip: 'playlist-folders', alt: 'Putting playlists into a folder in YouTube Music', steps: [...install, 'Click the flame, open the <b>Marketplace</b> and press <b>Install</b> on the ones you want.', 'For folders, press <b>New folder</b> above your playlists in the sidebar and tick the playlists that go in it.', 'To sort, open a playlist and choose title, artist, album or length. Then play it in that order.', 'To save a song to many playlists, right-click it and choose <b>Save to several playlists</b>.'],
    qs: [['How can I sort a YouTube Music playlist alphabetically?', 'Open the playlist and choose to sort by title. It only changes what you see and the order it plays in, not the playlist itself.'], ['Do the folders show up on my phone?', 'No. They’re only in Spicetube on that computer. Your playlists themselves don’t change.'], ['How can I search inside a playlist?', 'Type a word in the box that Playlist Sort and Filter adds above the songs.'], free] },
  { path: 'spicetify-for-youtube-music', name: 'Spicetify for YouTube Music', title: 'Spicetify for YouTube Music: themes, extensions, marketplace',
    desc: 'Spicetify only works with Spotify. Spicetube does the same kind of thing for YouTube Music: a marketplace, 151 themes and 32 extensions. Free.',
    answer: 'Spicetify customises the Spotify desktop app and doesn’t work with YouTube Music. <b>Spicetube</b> brings the same idea to YouTube Music: a marketplace inside the app, 151 themes and 32 extensions. It’s a separate, independent project and not made by the Spicetify team.',
    clip: 'spotify-player-bar', alt: 'YouTube Music with a player bar laid out like Spotify’s', steps: [...install, 'Click the flame to open the <b>Marketplace</b> and the <b>Themes</b> page.', 'Press <b>Install</b> on anything you like. Remove it the same way.'],
    extra: () => '<h2>How they compare</h2><div class="t"><table><tr><th></th><th>Spicetify</th><th>Spicetube</th></tr><tr><th>Made for</th><td>Spotify’s desktop app</td><td>YouTube Music in your browser</td></tr><tr><th>How it works</th><td>Changes Spotify’s files on your computer</td><td>A browser extension, so no app files are changed</td></tr><tr><th>Marketplace</th><td>Yes</td><td>Yes</td></tr><tr><th>Own themes</th><td>color.ini and CSS</td><td>The same formats</td></tr><tr><th>Price</th><td>Free, open source</td><td>Free, code on GitHub</td></tr></table></div>',
    qs: [['Is there a Spicetify for YouTube Music?', 'Not from the Spicetify team. Spicetube is an independent project that does the same kind of thing for YouTube Music.'],
      ['Do Spicetify extensions work in Spicetube?', 'Some simple ones do, because Spicetube offers many of the same commands. Ones that depend on Spotify’s own pages don’t. Spicetify colour schemes work.'], ['Can I bring my Spotify playlists?', 'Yes. <a href="/spotify-to-youtube-music">Spotify Import</a> is built in.'], ['Can it look like Spotify?', 'Yes. Use the Spotify Player Bar extension with the Spotify Green theme.'], free] },
];

const text = (s) => s.replace(/<[^>]+>/g, '').replaceAll('&amp;', '&');
const flame = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 2C9 6 6 8.5 6 13a6 6 0 0 0 12 0c0-2-1-3.700-2-5 0 2-1 3-2 3 .5-3-.5-6.500-2-9zm0 16a3 3 0 0 1-3-3c0-1.500 1-2.500 2-3.500 0 1.500.8 2 1.500 2 .8 0 1.200-.4 1.500-1 .6.8 1 1.600 1 2.500a3 3 0 0 1-3 3z"/></svg>';
for (const p of pages) {
  if (p.title.length > 62 || p.desc.length > 160) throw Error(`${p.path}: too long for a search result (${p.title.length}, ${p.desc.length})`);
  for (const f of p.clip ? [`extensions/${p.clip}.mp4`, `extensions/${p.clip}.jpg`] : []) if (!fs.existsSync(new URL(f, root))) throw Error(`${p.path}: no ${f}`);
  const url = `${SITE}/${p.path}`, pic = p.clip ? `${SITE}/extensions/${p.clip}.jpg` : `${SITE}/social.jpg`;
  const data = [{ '@type': 'TechArticle', headline: p.title, description: p.desc, image: pic, mainEntityOfPage: url, author: { '@type': 'Organization', name: 'Spicetube', url: SITE }, about: { '@id': `${SITE}/#app` } },
    { '@type': 'BreadcrumbList', itemListElement: [{ '@type': 'ListItem', position: 1, name: 'Spicetube', item: `${SITE}/` }, { '@type': 'ListItem', position: 2, name: p.name, item: url }] }];
  fs.mkdirSync(new URL(p.path, root), { recursive: true });
  fs.writeFileSync(new URL(`${p.path}/index.html`, root), `<!DOCTYPE html>
<html lang="en">
<head>
<!-- Made by guides.mjs: change it there -->
<meta charset="utf-8">
<title>${p.title}</title>
<meta name="description" content="${p.desc}">
<link rel="canonical" href="${url}">
<meta property="og:type" content="article">
<meta property="og:site_name" content="Spicetube">
<meta property="og:title" content="${p.title}">
<meta property="og:description" content="${p.desc}">
<meta property="og:url" content="${url}">
<meta property="og:image" content="${pic}">
<meta name="twitter:card" content="summary_large_image">
<meta name="theme-color" content="#ffebe7">
<meta name="viewport" content="width=device-width,initial-scale=1">
<link rel="icon" href="/favicon.svg" type="image/svg+xml">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Gabarito:wght@700;800&family=Instrument+Sans:wght@400;600&display=swap">
<link rel="stylesheet" href="/guides.css">
<script defer src="/count.js"></script>
<script type="application/ld+json">${JSON.stringify({ '@context': 'https://schema.org', '@graph': data }).replaceAll('<', '\\u003c')}</script>
</head>
<body>
<header><a class="brand" href="/">${flame}Spicetube</a><a class="btn" href="/#install">Download</a></header>
<main>
<h1>${p.title}</h1>
<p class="say">${p.answer}</p>
${p.clip ? `<video src="/extensions/${p.clip}.mp4" poster="/extensions/${p.clip}.jpg" width="2240" height="1400" controls muted loop playsinline preload="none" aria-label="${p.alt}"></video>\n` : ''}<h2>How to do it</h2>
<ol>${p.steps.map((s) => `<li>${s}</li>`).join('')}</ol>
<p><a class="btn" href="/#install">Download Spicetube</a></p>
${p.extra ? p.extra() + '\n' : ''}<h2>Questions</h2>
${p.qs.map(([q, a]) => `<h3>${q}</h3><p>${a}</p>`).join('\n')}
<h2>More guides</h2>
<ul class="more">${pages.filter((o) => o !== p).map((o) => `<li><a href="/${o.path}">${o.name}</a></li>`).join('')}</ul>
</main>
<footer>An independent project, not made or endorsed by YouTube, Google or Spotify. Album covers belong to their owners. <a href="/privacy.html">Privacy</a> <a href="${GIT}">Code on GitHub</a></footer>
</body>
</html>
`);
}
fs.writeFileSync(new URL('sitemap.xml', root), `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
${['', ...pages.map((p) => p.path), 'privacy.html'].map((p) => `<url><loc>${SITE}/${p}</loc></url>`).join('\n')}
</urlset>
`);
// The home page links to the guides, between two marks
const home = new URL('index.html', root), was = fs.readFileSync(home, 'utf8'), links = `<!--guides--><nav class="contact" aria-label="Guides"><b>Guides</b>${pages.map((p) => `<a href="/${p.path}">${p.name}</a>`).join('')}</nav><!--/guides-->`;
if (!/<!--guides-->.*<!--\/guides-->/s.test(was)) throw Error('index.html has no place for the guide links');
fs.writeFileSync(home, was.replace(/<!--guides-->.*<!--\/guides-->/s, () => links));
console.log(pages.map((p) => `/${p.path}  ${text(p.answer + p.steps.join(' ') + p.qs.flat().join(' ')).split(/\s+/).length} words`).join('\n'));
