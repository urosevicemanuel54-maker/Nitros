const servers = [
  { id: "home", glyph: "💬", badge: null, home: true },
  { id: "turtle", glyph: "🐢", badge: 1 },
  { id: "diamond", glyph: "🔷", badge: 1 },
  { id: "swords", glyph: "⚔️", badge: null },
  { id: "planet", glyph: "🪐", badge: null },
  { id: "smile", glyph: "🙂", badge: 1 },
  { id: "car", glyph: "🏎️", badge: 3 },
  { divider: true },
  { id: "n", glyph: "𝓝", badge: null, className: "logo-n" },
  { id: "reaper", glyph: "☠️", badge: null },
  { id: "ncs", glyph: "NCS", badge: 1, className: "logo-ncs" },
  { id: "cat", glyph: "🐈", badge: null },
  { id: "bunny", glyph: "🐰", badge: 415 },
  { id: "wolf", glyph: "🐺", badge: 1 },
];

const channels = [
  { name: "rules", icon: "note" },
  { name: "news", icon: "megaphone" },
  { name: "codes", icon: "megaphone" },
  { name: "donate", icon: "hashtag" },
  { name: "giveaways", icon: "megaphone" },
  { name: "teasers", icon: "megaphone" },
  { name: "updates", icon: "megaphone" },
  { name: "item-drops", icon: "megaphone" },
  { name: "item-drop-proof", icon: "hashtag" },
  { name: "photos", icon: "megaphone" },
  { name: "general", icon: "hashtag" },
  { name: "support", icon: "hashtag" },
];

const dms = [
  { name: "TRSRock", avatar: "👨‍🚀", colors: ["#7d5145", "#3a2622"], preview: "You: https://discord.gg/JVFtfRqhd", time: "5d" },
  { name: "kale 🌽", avatar: "🌽", colors: ["#6d7f3d", "#2f3820"], preview: "You: https://discord.gg/JVFtfRqhd", time: "5d" },
  { name: "Ticket King", avatar: "🎫", colors: ["#6b5424", "#2d2412"], preview: "/help | ticketing.xyz", time: "5d", online: true },
  { name: "Nearlyenough", avatar: "🧑", colors: ["#4b6079", "#252f3b"], preview: "Nearlyenough: Yup", time: "5d" },
  { name: "Appy", avatar: "📋", colors: ["#3b7d78", "#1d3c3a"], preview: "Appy: Support Staff", time: "20d", online: true },
  { name: "Carl-bot", avatar: "🤖", colors: ["#4a5069", "#232636"], preview: "Carl-bot: TO GET EARLY ACCESS TO FILE", time: "20d", online: true },
  { name: "Dyno", avatar: "💙", colors: ["#355ca8", "#1b2d54"], preview: "Dyno: ✨ Chào mừng bạn tới với SUPPORT...", time: "24d", online: true },
  {
    name: "🎀 Berry 🎀",
    avatar: "🐱",
    colors: ["#5d5f66", "#35363c"],
    preview: "You: U?",
    time: "1mo",
    fancy: true,
    conversation: [
      { type: "sticker" },
      { author: "Mane", tag: "🔥hell", time: "27/10/2026, 10:06 am", text: "Wsp", avatar: "🦊", colors: ["#5a2a7a", "#b44fd6"] },
      { author: "🎀 Berry 🎀", time: "27/10/2026, 10:06 am", text: "noth much\nage from?", avatar: "🐱", colors: ["#5d5f66", "#35363c"], fancy: true },
      { author: "Mane", tag: "🔥hell", time: "27/10/2026, 10:06 am", text: "Im 15 serbia\nU?", avatar: "🦊", colors: ["#5a2a7a", "#b44fd6"] },
    ],
  },
  { name: "Hecker (Accept friend request)", avatar: "🦁", colors: ["#7a6337", "#312819"], preview: "You: Mb didn’t see it", time: "1mo" },
  { name: "Gaius Blue", avatar: "🔵", colors: ["#355a83", "#1a2c40"], preview: "Gaius Blue: NOTE: Your message has been de...", time: "1mo" },
  { name: "Marvin's Folder Bot", avatar: "📁", colors: ["#5d6b7d", "#2b323b"], preview: "gg/marvinsfolder", time: "1mo" },
  { name: "Mane 🔥hell", avatar: "🦊", colors: ["#5a2a7a", "#b44fd6"], preview: "You: Wsp", time: "1mo", online: true },
];

let activeChat = null;
let returnScreen = "dmScreen";
let toastTimer = null;

function el(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
}

function gradient(colors) {
  return `linear-gradient(140deg, ${colors[0]}, ${colors[1]})`;
}

function dot(online) {
  const node = el("span", `status-dot${online ? " online" : ""}`);
  return node;
}

function toast(message) {
  const box = $("toast");
  box.textContent = message;
  box.classList.remove("hidden");
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => box.classList.add("hidden"), 2200);
}

function showScreen(id) {
  const previous = ["serverScreen", "dmScreen", "chatScreen"].find(
    (screen) => !$(screen).classList.contains("hidden")
  );
  ["serverScreen", "dmScreen", "chatScreen"].forEach((screen) => {
    $(screen).classList.toggle("hidden", screen !== id);
  });
  if (previous && previous !== id) {
    const incoming = $(id);
    incoming.classList.remove("slide-in", "slide-in-forward", "slide-in-back");
    void incoming.offsetWidth;
    incoming.classList.add("slide-in", id === "chatScreen" ? "slide-in-forward" : "slide-in-back");
  }
  if (id !== "chatScreen") {
    activeChat = null;
    $("emojiPicker").classList.add("hidden");
  }
}

function renderRail() {
  const rail = $("serverRail");
  rail.innerHTML = "";
  servers.forEach((server, index) => {
    if (server.divider) {
      rail.appendChild(el("div", "rail-divider"));
      return;
    }
    const button = el("button", `rail-item${server.className ? " " + server.className : ""}${server.home ? " rail-home" : ""}`);
    button.type = "button";
    button.setAttribute("aria-label", server.home ? "Direct messages" : server.id);
    button.appendChild(el("span", server.home ? "" : "rail-avatar", server.glyph));
    if (server.badge) button.appendChild(el("span", "rail-badge", String(server.badge)));
    if (server.id === "wolf") {
      const online = el("span", "rail-online");
      button.appendChild(online);
    }
    button.addEventListener("click", () => {
      document.querySelectorAll(".rail-item").forEach((item) => item.classList.remove("selected"));
      button.classList.add("selected");
      if (server.home) {
        showScreen("dmScreen");
      } else {
        showScreen("serverScreen");
        if (index > 6) toast(`Opened ${server.id} server`);
      }
    });
    if (index === 1) button.classList.add("selected");
    rail.appendChild(button);
  });
}

function renderUserBars() {
  document.querySelectorAll("[data-user-bar]").forEach((bar) => {
    bar.innerHTML = "";
    const avatar = el("div", "user-avatar", "🦊");
    avatar.appendChild(el("span", "user-dot"));
    avatar.classList.add("tappable");
    avatar.addEventListener("click", () => openProfileSheet("self"));
    const info = el("div", "user-info");
    const name = el("div", "user-name");
    name.appendChild(document.createTextNode(db.profile.name || "Mane"));
    if (db.profile.tag) name.appendChild(el("span", "user-tag", db.profile.tag));
    info.appendChild(name);
    info.appendChild(el("div", "user-status", db.profile.status || "Online"));
    info.classList.add("tappable");
    info.addEventListener("click", () => openProfileSheet("self"));
    const chevron = chevronEl("user-chevron", "chevronDown", 16);
    const bell = el("button", "user-bell");
    bell.type = "button";
    bell.setAttribute("aria-label", "Notifications");
    bell.appendChild(iconEl("bell", 20));
    bell.addEventListener("click", () => toast("Notifications — demo action"));
    bar.append(avatar, info, chevron, bell);
  });
}

function chevronEl(className, name, size) {
  const wrap = el("span", className);
  wrap.appendChild(iconEl(name, size));
  return wrap;
}

function renderChannels(filter = "") {
  const list = $("channelList");
  list.innerHTML = "";
  const query = filter.trim().toLowerCase();
  channels
    .filter((channel) => channel.name.includes(query))
    .forEach((channel) => {
      const item = el("button", `channel-item${channel.name === "rules" ? " active" : ""}`);
      item.type = "button";
      const iconWrap = el("span", "channel-icon");
      iconWrap.appendChild(iconEl(channel.icon, 18));
      item.appendChild(iconWrap);
      item.appendChild(el("span", "", channel.name));
      item.addEventListener("click", () => {
        list.querySelectorAll(".channel-item").forEach((node) => node.classList.remove("active"));
        item.classList.add("active");
        openChat({
          name: `# ${channel.name}`,
          avatar: channel.icon,
          iconName: channel.icon,
          colors: ["#4e5058", "#2b2d31"],
          preview: `Welcome to #${channel.name}`,
          conversation: [
            { author: "Mane", tag: "🔥hell", time: "Today at 5:26 AM", text: `This is the start of the #${channel.name} channel.`, avatar: "🦊", colors: ["#5a2a7a", "#b44fd6"] },
          ],
        });
      });
      list.appendChild(item);
    });
}

function lastPreview(dm) {
  const saved = db.conversations[dm.name];
  if (saved && saved.length) {
    const last = saved[saved.length - 1];
    return `${(last.author || "You").split(" ")[0]}: ${last.text}`.replace(/\n/g, " ");
  }
  return dm.preview;
}

function renderDms(filter = "") {
  const list = $("dmList");
  const carousel = $("dmCarousel");
  list.innerHTML = "";
  carousel.innerHTML = "";
  const query = filter.trim().toLowerCase();

  dms.slice(0, 8).forEach((dm) => {
    const friend = el("button", "dm-friend");
    friend.type = "button";
    const avatar = el("div", "dm-friend-avatar", dm.avatar);
    avatar.appendChild(dot(dm.online));
    friend.append(avatar, el("div", "dm-friend-name", dm.name.split(" ")[0]));
    friend.addEventListener("click", () => openChat(dm));
    friend.addEventListener("contextmenu", (event) => {
      event.preventDefault();
      openProfileSheet("other", dm);
    });
    carousel.appendChild(friend);
  });

  dms
    .filter((dm) => dm.name.toLowerCase().includes(query) || lastPreview(dm).toLowerCase().includes(query))
    .forEach((dm) => {
      const item = el("button", `dm-item${dm.name === "Ticket King" ? " selected" : ""}`);
      item.type = "button";
      const avatar = el("div", "dm-item-avatar", dm.avatar);
      avatar.style.background = gradient(dm.colors);
      if (dm.online) avatar.appendChild(dot(true));
      const body = el("div", "dm-item-body");
      body.append(
        el("div", `dm-item-name${dm.fancy ? " fancy" : ""}`, dm.name),
        el("div", "dm-item-preview", lastPreview(dm))
      );
      item.append(avatar, body, el("span", "dm-item-time", dm.time));
      item.addEventListener("click", () => {
        list.querySelectorAll(".dm-item").forEach((node) => node.classList.remove("selected"));
        item.classList.add("selected");
        openChat(dm);
      });
      const profileButton = el("button", "dm-profile-btn");
      profileButton.type = "button";
      profileButton.appendChild(iconEl("info", 16));
      profileButton.setAttribute("aria-label", `View ${dm.name}'s profile`);
      profileButton.addEventListener("click", (event) => {
        event.stopPropagation();
        openProfileSheet("other", dm);
      });
      item.appendChild(profileButton);
      list.appendChild(item);
    });
}

function stickerMarkup() {
  return `
  <svg class="sticker" viewBox="0 0 220 220" xmlns="http://www.w3.org/2000/svg" aria-label="Sticker">
    <path d="M64 24c8-14 26-16 36-4l20 25 30-28c11-10 27-4 29 10l5 32 33-2c15-1 22 16 12 27l-26 29 25 28c10 12 0 29-15 27l-33-3-1 33c-1 15-19 21-29 9l-27-30-30 27c-12 10-28 1-26-14l4-33-32-8c-15-4-17-23-3-30l30-18-27-24C-2 81 2 63 17 61l33-3-7-21c-4-14 10-25 21-13Z" fill="#5a9bde" opacity="0"/>
    <path d="M50 118c0-38 28-66 65-66h6c37 0 65 28 65 66s-28 66-65 66h-6c-37 0-65-28-65-66Z" fill="#5e9ce0" stroke="#17294a" stroke-width="5"/>
    <path d="M58 104c4-29 27-49 56-49h28c29 0 52 20 56 49-20-10-41-15-70-15s-50 5-70 15Z" fill="#7fb4ec"/>
    <rect x="72" y="100" width="82" height="52" rx="24" fill="#c9e4ff" stroke="#17294a" stroke-width="5"/>
    <circle cx="95" cy="126" r="5" fill="#17294a"/>
    <circle cx="131" cy="126" r="5" fill="#17294a"/>
    <path d="M58 122c-18-10-30-3-28 12 2 14 15 19 29 13" fill="#5e9ce0" stroke="#17294a" stroke-width="5" stroke-linecap="round"/>
    <path d="M178 122c18-10 30-3 28 12-2 14-15 19-29 13" fill="#5e9ce0" stroke="#17294a" stroke-width="5" stroke-linecap="round"/>
    <path d="M96 184c-4 12-1 20 8 23M140 184c4 12 1 20-8 23" fill="none" stroke="#17294a" stroke-width="5" stroke-linecap="round"/>
    <path d="M113 55c-16-14-13-32 4-39 8 14 20 18 33 12-4 19-20 29-37 27Z" fill="#7ac943" stroke="#294b1b" stroke-width="5" stroke-linejoin="round"/>
    <path d="M122 54c6-12 14-20 25-24" fill="none" stroke="#294b1b" stroke-width="4" stroke-linecap="round"/>
  </svg>`;
}

function renderMessages(animateLast = false) {
  const list = $("messageList");
  list.innerHTML = "";
  if (!activeChat) return;
  const conversation = conversationFor(activeChat);

  const intro = el("div", "intro");
  const avatar = el("div", "intro-avatar");
  fillAvatar(avatar, activeChat);
  avatar.style.background = gradient(activeChat.colors);
  intro.append(
    avatar,
    el("div", `intro-name${activeChat.fancy ? " fancy" : ""}`, activeChat.name),
    el("div", "intro-user", activeChat.fancy ? "evefairy" : "Discord user"),
    el("div", "intro-text", `This is the very beginning of your legendary conversation with ${activeChat.name}.`)
  );
  const buttons = el("div", "intro-buttons");
  [
    ["btn-green", "Send Friend Request"],
    ["btn-dark", "Block"],
    ["btn-red", "Report Spam"],
  ].forEach(([className, label]) => {
    const button = el("button", className, label);
    button.type = "button";
    button.addEventListener("click", () => toast(`${label} — demo action`));
    buttons.appendChild(button);
  });
  intro.appendChild(buttons);
  list.appendChild(intro);

  list.appendChild(el("div", "date-separator", "27 October 2026"));
  if (!conversation.some((message) => message.type === "system")) {
    const system = el("div", "system-message");
    const systemIcon = el("span", "system-icon");
    systemIcon.appendChild(iconEl("person", 18));
    system.append(systemIcon, el("span", "", `${activeChat.name} accepted your friend request.`));
    list.appendChild(system);
  }

  conversation.forEach((message, index) => {
    if (message.type === "system") {
      const system = el("div", "system-message");
      const systemIcon = el("span", "system-icon");
      systemIcon.appendChild(iconEl("person", 18));
      system.append(systemIcon, el("span", "", message.text));
      list.appendChild(system);
      return;
    }
    if (message.type === "sticker") {
      const wrap = document.createElement("div");
      wrap.innerHTML = stickerMarkup();
      list.appendChild(wrap.firstElementChild);
      return;
    }
    const row = el("div", "message");
    if (animateLast && index === conversation.length - 1) row.classList.add("message-enter");
    const pic = el("div", "message-avatar", message.avatar || activeChat.avatar);
    pic.style.background = gradient(message.colors || activeChat.colors);
    const body = el("div", "message-body");
    const meta = el("div", "message-meta");
    meta.appendChild(el("span", `message-author${message.fancy ? " fancy" : ""}`, message.author));
    if (message.tag) meta.appendChild(el("span", "message-tag", message.tag));
    meta.appendChild(el("span", "message-time", message.time));
    body.append(meta, el("div", "message-text", message.text));
    row.append(pic, body);
    list.appendChild(row);
  });

  list.scrollTop = list.scrollHeight;
}

function openChat(chat) {
  returnScreen = $("dmScreen").classList.contains("hidden") ? "serverScreen" : "dmScreen";
  activeChat = chat;
  const name = $("chatName");
  name.innerHTML = "";
  name.appendChild(el("span", chat.fancy ? "fancy" : "", chat.name));
  name.appendChild(chevronEl("chevron", "chevronRight", 16));
  const avatar = $("chatAvatar");
  fillAvatar(avatar, chat);
  avatar.style.background = gradient(chat.colors);
  avatar.classList.add("tappable");
  avatar.addEventListener("click", () => openProfileSheet("other", chat));
  $("messageInput").placeholder = "Message";
  $("messageInput").value = "";
  updateSendIcon();
  showScreen("chatScreen");
  renderMessages();
}

function fillAvatar(node, chat) {
  node.innerHTML = "";
  if (chat && chat.iconName) node.appendChild(iconEl(chat.iconName, 26));
  else node.textContent = (chat && chat.avatar) || "";
}

function updateSendIcon() {
  const hasText = $("messageInput").value.trim().length > 0;
  $("sendBtn").replaceChildren(iconEl(hasText ? "send" : "microphone", 20));
  $("sendBtn").classList.toggle("send-active", hasText);
}

function conversationFor(chat) {
  const key = chat.name || "unknown";
  if (!db.conversations[key]) db.conversations[key] = [];
  return db.conversations[key];
}

function sendMessage() {
  const input = $("messageInput");
  const text = input.value.trim();
  if (!text || !activeChat) return;
  conversationFor(activeChat).push({
    author: db.profile.name || "Mane",
    tag: db.profile.tag,
    time: "Today at 5:26 AM",
    text,
    avatar: "🦊",
    colors: ["#5a2a7a", "#b44fd6"],
  });
  saveDb();
  input.value = "";
  updateSendIcon();
  renderMessages(true);
  renderDms();
}

function bindActions() {
  $("backBtn").addEventListener("click", () => {
    activeChat = null;
    showScreen(returnScreen);
  });

  $("channelSearch").addEventListener("input", (event) => renderChannels(event.target.value));

  $("categoryToggle").addEventListener("click", () => {
    $("categoryToggle").classList.toggle("collapsed");
    $("channelList").classList.toggle("collapsed");
  });

  $("dmSearchBtn").addEventListener("click", () => {
    const input = $("dmSearchInput");
    input.classList.toggle("hidden");
    if (!input.classList.contains("hidden")) input.focus();
    else {
      input.value = "";
      renderDms();
    }
  });

  $("dmSearchInput").addEventListener("input", (event) => renderDms(event.target.value));

  $("messageInput").addEventListener("input", updateSendIcon);
  $("messageInput").addEventListener("keydown", (event) => {
    if (event.key === "Enter") sendMessage();
  });
  $("sendBtn").addEventListener("click", () => {
    if ($("messageInput").value.trim()) sendMessage();
    else toast("Hold to record a voice message");
  });

  $("emojiBtn").addEventListener("click", () => $("emojiPicker").classList.toggle("hidden"));
  $("emojiPicker").addEventListener("click", (event) => {
    const button = event.target.closest("button");
    if (!button) return;
    const input = $("messageInput");
    input.value += button.textContent;
    input.focus();
    updateSendIcon();
    $("emojiPicker").classList.add("hidden");
  });

  [
    ["inviteBtn", "Invite people — demo action"],
    ["addFriendsBtn", "Add Friends — demo action"],
    ["newDmBtn", "New direct message — demo action"],
    ["attachBtn", "Attach a file — demo action"],
    ["giftBtn", "Send a gift — demo action"],
    ["callBtn", "Starting a voice call — demo action"],
    ["videoBtn", "Starting a video call — demo action"],
    ["chatSearchBtn", "Search in conversation — demo action"],
  ].forEach(([id, message]) => $(id).addEventListener("click", () => toast(message)));
}

hydrateIcons();
renderRail();
renderUserBars();
renderChannels();
renderDms();
bindActions();
