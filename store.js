/* Simple local database backed by localStorage. No server required. */
const $ = (id) => document.getElementById(id);
const DB_KEY = "nitros-discord-db-v3";

const defaultProfile = {
  name: "Mane",
  tag: "🔥hell",
  status: "Online",
  pronouns: "2aoma · He/him",
  about: "What have you been reading?",
  badges: ["🔥", "🌿", "⚙️", "💠"],
  memberSince: "Nov 13, 2024",
  connections: [
    { icon: "◧", name: "Mane01733", verified: true },
    { icon: "◉", name: "Emanuel Urosevic", verified: true },
  ],
  friends: ["🧑‍🚀", "🌽", "🎫", "🐱", "🦁"],
  orbBalance: 130,
  bannerColor: "#413737",
  bannerImage: null,
};

const defaultDb = {
  profile: defaultProfile,
  conversations: {
    "🎀 Berry 🎀": [
      { type: "sticker" },
      { author: "Mane", tag: "🔥hell", time: "27/10/2026, 10:06 am", text: "Wsp", avatar: "🦊", colors: ["#5a2a7a", "#b44fd6"] },
      { author: "🎀 Berry 🎀", time: "27/10/2026, 10:06 am", text: "noth much\nage from?", avatar: "🐱", colors: ["#5d5f66", "#35363c"], fancy: true },
      { author: "Mane", tag: "🔥hell", time: "27/10/2026, 10:06 am", text: "Im 15 serbia\nU?", avatar: "🦊", colors: ["#5a2a7a", "#b44fd6"] },
    ],
  },
  notes: {},
  theme: "dark",
};

function loadDb() {
  try {
    const stored = JSON.parse(localStorage.getItem(DB_KEY) || "null");
    if (!stored || typeof stored !== "object") return structuredClone(defaultDb);
    return {
      ...structuredClone(defaultDb),
      ...stored,
      profile: { ...defaultProfile, ...(stored.profile || {}) },
      conversations: { ...defaultDb.conversations, ...(stored.conversations || {}) },
      notes: { ...(stored.notes || {}) },
    };
  } catch {
    return structuredClone(defaultDb);
  }
}

const db = loadDb();

function saveDb() {
  try {
    localStorage.setItem(DB_KEY, JSON.stringify(db));
  } catch {
    toast("Storage full — changes may not persist");
  }
}

/* Profile sheets */
let sheetKind = null;
let editingProfile = false;

function avatarGradient(colors) {
  return `linear-gradient(140deg, ${colors[0]}, ${colors[1]})`;
}

function openProfileSheet(kind, person) {
  sheetKind = kind;
  editingProfile = false;
  renderProfileSheet(person);
  $("sheetBackdrop").classList.remove("hidden");
  requestAnimationFrame(() => {
    $("sheetBackdrop").classList.add("open");
    $("profileSheet").classList.remove("hidden");
    requestAnimationFrame(() => $("profileSheet").classList.add("open"));
  });
}

function closeProfileSheet() {
  const sheet = $("profileSheet");
  sheet.classList.remove("open");
  $("sheetBackdrop").classList.remove("open");
  closeBannerSheet();
  setTimeout(() => {
    sheet.classList.add("hidden");
    $("sheetBackdrop").classList.add("hidden");
  }, 260);
}

function renderProfileSheet(person) {
  const sheet = $("profileSheet");
  sheet.innerHTML = "";
  if (!sheetKind) return;

  const isSelf = sheetKind === "self";
  const profile = isSelf ? db.profile : person || {};
  const name = profile.name || "User";
  const colors = isSelf ? ["#5a2a7a", "#b44fd6"] : profile.colors || ["#5d5f66", "#35363c"];
  const avatar = profile.avatar || "🦊";
  const fancy = Boolean(profile.fancy);

  const header = el("div", "profile-banner");
  applyBanner(header, isSelf);
  const close = el("button", "sheet-close");
  close.type = "button";
  close.appendChild(iconEl("close", 18));
  close.setAttribute("aria-label", "Close profile");
  close.addEventListener("click", closeProfileSheet);
  const menu = el("button", "sheet-menu");
  menu.type = "button";
  menu.appendChild(iconEl("more", 20));
  menu.setAttribute("aria-label", "Profile menu");
  menu.addEventListener("click", () => (isSelf ? openBannerSheet() : toast("Profile menu — demo action")));
  header.append(close, menu);
  sheet.appendChild(header);

  const content = el("div", "profile-content");
  const top = el("div", "profile-top");
  const pic = el("div", "profile-pic", avatar);
  pic.style.background = avatarGradient(colors);
  constStatusDot(pic);
  top.append(pic);

  const quote = el("div", "profile-quote");
  const plus = el("span", "quote-plus");
  plus.appendChild(iconEl("plus", 12));
  quote.append(plus, el("span", "quote-text", isSelf ? profile.about : "🎀 Reason for the season 🎀"));
  top.appendChild(quote);
  content.appendChild(top);

  const identity = el("div", "profile-identity");
  identity.appendChild(el("div", `profile-display-name${fancy ? " fancy" : ""}`, name));
  identity.appendChild(el("div", "profile-subtitle", isSelf ? profile.pronouns : "evefairy"));
  if (isSelf && profile.tag) {
    const tag = el("span", "profile-tag", profile.tag);
    identity.appendChild(tag);
  }
  if (!isSelf && profile.badges) {
    const badges = el("div", "profile-badges");
    profile.badges.forEach((badge) => badges.appendChild(el("span", "profile-badge", badge)));
    identity.appendChild(badges);
  }
  content.appendChild(identity);

  if (isSelf) {
    const edit = el("button", "primary-btn");
    edit.type = "button";
    edit.append(iconEl("pencil", 16), el("span", "", editingProfile ? "Editing…" : "Edit Profile"));
    edit.addEventListener("click", () => {
      editingProfile = !editingProfile;
      renderProfileSheet(person);
    });
    content.appendChild(edit);
  } else {
    const actions = el("div", "profile-actions");
    const add = el("button", "primary-btn");
    add.type = "button";
    add.append(iconEl("personAdd", 18), el("span", "", "Add Friend"));
    add.addEventListener("click", () => toast(`Friend request sent to ${name}`));
    const message = el("button", "icon-btn");
    message.type = "button";
    message.appendChild(iconEl("chat", 20));
    message.setAttribute("aria-label", "Message");
    message.addEventListener("click", () => {
      closeProfileSheet();
      openChat(person);
    });
    const call = el("button", "icon-btn");
    call.type = "button";
    call.appendChild(iconEl("phone", 20));
    call.setAttribute("aria-label", "Call");
    call.addEventListener("click", () => toast(`Calling ${name} — demo action`));
    actions.append(add, message, call);
    content.appendChild(actions);
  }

  const tabs = el("div", "profile-tabs");
  ["Main", "Activity", "Wishlist"].forEach((tab) => {
    const button = el("button", `profile-tab${tab === "Main" ? " active" : ""}`, tab);
    button.type = "button";
    button.addEventListener("click", () => {
      tabs.querySelectorAll(".profile-tab").forEach((node) => node.classList.remove("active"));
      button.classList.add("active");
      toast(`${tab} tab — demo content`);
    });
    tabs.appendChild(button);
  });
  content.appendChild(tabs);

  if (editingProfile) {
    content.appendChild(buildEditor());
  } else {
    content.appendChild(buildProfileDetails(person, isSelf, profile));
  }
  sheet.appendChild(content);
}

function constStatusDot(node) {
  node.appendChild(el("span", "profile-status-dot"));
}

function buildEditor() {
  const form = el("div", "profile-editor");
  const fields = [
    ["name", "Display name"],
    ["tag", "Tag"],
    ["pronouns", "Pronouns / subtitle"],
    ["about", "About me / quote"],
    ["memberSince", "Member since"],
  ];
  fields.forEach(([key, label]) => {
    const wrap = el("label", "editor-field");
    wrap.appendChild(el("span", "editor-label", label));
    const input = el("input");
    input.type = "text";
    input.value = db.profile[key] || "";
    input.addEventListener("input", (event) => {
      db.profile[key] = event.target.value;
      saveDb();
    });
    wrap.appendChild(input);
    form.appendChild(wrap);
  });

  const badgeWrap = el("div", "editor-field");
  badgeWrap.appendChild(el("span", "editor-label", "Badges (space separated)"));
  const badgeInput = el("input");
  badgeInput.type = "text";
  badgeInput.value = db.profile.badges.join(" ");
  badgeInput.addEventListener("input", (event) => {
    db.profile.badges = event.target.value.split(/\s+/).filter(Boolean);
    saveDb();
  });
  badgeWrap.appendChild(badgeInput);
  form.appendChild(badgeWrap);

  const done = el("button", "primary-btn save-btn");
  done.type = "button";
  done.append(iconEl("check", 16), el("span", "", "Done"));
  done.addEventListener("click", () => {
    editingProfile = false;
    renderProfileSheet();
    renderUserBars();
    renderDms();
    toast("Profile saved");
  });
  form.appendChild(done);
  return form;
}

function buildProfileDetails(person, isSelf, profile) {
  const details = el("div", "profile-details");
  if (isSelf) {
    const orb = el("div", "detail-card");
    orb.append(el("span", "", "Orbs Balance"));
    const orbValue = el("span", "orb-value");
    orbValue.append(iconEl("orb", 16), el("span", "", String(db.profile.orbBalance)));
    orb.appendChild(orbValue);
    details.appendChild(orb);
  }

  const section = (title) => {
    const node = el("div", "detail-section-title", title);
    details.appendChild(node);
    return node;
  };
  const infoLine = (iconName, text) => {
    const line = el("div", "detail-line");
    line.append(iconEl(iconName, 18), el("span", "", text));
    details.appendChild(line);
    return line;
  };

  section("Member Since");
  infoLine("person", isSelf ? db.profile.memberSince : profile.memberSince || "Oct 23, 2026");

  if (isSelf) {
    section("Connections");
    const connections = el("div", "detail-card list-card");
    db.profile.connections.forEach((connection) => {
      const row = el("div", "connection-row");
      const icon = el("span", "connection-icon");
      icon.appendChild(iconEl("link", 18));
      const verified = el("span", "verified");
      verified.appendChild(iconEl("check", 16));
      const external = el("span", "external");
      external.appendChild(iconEl("chevronRight", 16));
      row.append(icon, el("span", "connection-name", connection.name), verified, external);
      connections.appendChild(row);
    });
    details.appendChild(connections);

    section("Friends");
    const friends = el("div", "detail-card friends-card");
    const stack = el("div", "friend-stack");
    db.profile.friends.forEach((face) => stack.appendChild(el("span", "friend-face", face)));
    const friendsChevron = el("span", "external");
    friendsChevron.appendChild(iconEl("chevronRight", 16));
    friends.append(stack, friendsChevron);
    details.appendChild(friends);
  } else {
    section("Note (only visible to you)");
    const key = profile.name || "user";
    const note = el("div", "detail-card note-card");
    note.appendChild(el("span", "", db.notes[key] || "Add a note"));
    const noteIcon = el("span", "external");
    noteIcon.appendChild(iconEl("note", 18));
    note.appendChild(noteIcon);
    note.addEventListener("click", () => {
      const value = window.prompt(`Note for ${key}`, db.notes[key] || "");
      if (value !== null) {
        db.notes[key] = value;
        saveDb();
        renderProfileSheet(person);
      }
    });
    details.appendChild(note);
  }

  const nav = el("div", "detail-nav");
  [
    ["flag", "Quests"],
    ["shop", "Shop"],
    ["nitro", "Nitro"],
    ["gear", "Settings"],
  ].forEach(([iconName, label]) => {
    const item = el("button", "nav-item");
    item.type = "button";
    const navIcon = el("span", "nav-icon");
    navIcon.appendChild(iconEl(iconName, 22));
    item.append(navIcon, el("span", "", label));
    item.addEventListener("click", () => toast(`${label} — demo action`));
    nav.appendChild(item);
  });
  details.appendChild(nav);
  return details;
}


/* Profile banner picker — colour and image banners are free.
   The list of pictures comes from banners.js, which reads img/banners. */

function applyBanner(node, isSelf) {
  const image = isSelf ? db.profile.bannerImage : null;
  const color = isSelf ? db.profile.bannerColor : "#4a3f3a";
  if (image) {
    node.style.backgroundImage = `linear-gradient(rgba(0,0,0,0.1), rgba(0,0,0,0.1)), url('${image}')`;
    node.style.backgroundSize = "cover";
    node.style.backgroundPosition = "center";
  } else {
    node.style.backgroundImage = `radial-gradient(ellipse at 75% 25%, rgba(255,255,255,0.08), transparent 55%), linear-gradient(135deg, ${color}, ${shade(color, -18)})`;
    node.style.backgroundSize = "";
    node.style.backgroundPosition = "";
  }
}

function shade(hex, amount) {
  const value = hex.replace("#", "");
  const num = parseInt(value, 16);
  const clamp = (part) => Math.max(0, Math.min(255, part + amount));
  const r = clamp((num >> 16) & 255);
  const g = clamp((num >> 8) & 255);
  const b = clamp(num & 255);
  return `#${((r << 16) | (g << 8) | b).toString(16).padStart(6, "0")}`;
}

function openBannerSheet() {
  const sheet = $("bannerSheet");
  const color = db.profile.bannerColor || "#413737";
  $("bannerColor").value = color;
  $("bannerHex").textContent = color;
  $("bannerColorChip").style.background = color;
  renderBannerPresets();
  renderBannerGallery();
  if (typeof loadBannerImages === "function") {
    loadBannerImages().then(() => {
      if (!sheet.classList.contains("open")) return;
      renderBannerPresets();
      renderBannerGallery();
    });
  }
  sheet.classList.remove("hidden");
  requestAnimationFrame(() => sheet.classList.add("open"));
}

function closeBannerSheet() {
  const sheet = $("bannerSheet");
  sheet.classList.remove("open");
  setTimeout(() => sheet.classList.add("hidden"), 260);
}

function renderBannerPresets() {
  const presets = $("bannerPresets");
  presets.innerHTML = "";
  const colors = ["#413737", "#3b2f5e", "#1f4d52", "#5a2d3a", "#2b3f68"];
  colors.forEach((color) => {
    const swatch = el("button", `banner-swatch${!db.profile.bannerImage && db.profile.bannerColor === color ? " selected" : ""}`);
    swatch.type = "button";
    swatch.style.background = color;
    swatch.setAttribute("aria-label", `Use banner color ${color}`);
    swatch.addEventListener("click", () => {
      db.profile.bannerColor = color;
      db.profile.bannerImage = null;
      saveDb();
      $("bannerColor").value = color;
      $("bannerHex").textContent = color;
      $("bannerColorChip").style.background = color;
      applyBanner($("profileSheet").querySelector(".profile-banner"), true);
      renderBannerPresets();
      renderBannerGallery();
    });
    presets.appendChild(swatch);
  });
}

function renderBannerGallery() {
  const gallery = $("bannerGallery");
  if (!gallery) return;
  gallery.innerHTML = "";
  const count = $("bannerCount");
  if (count) count.textContent = `${bannerImages.length} image${bannerImages.length === 1 ? "" : "s"}`;
  if (!bannerImages.length) {
    gallery.appendChild(el("p", "banner-empty", "No pictures found in img/banners — add some and they show up here."));
    return;
  }
  bannerImages.forEach((image) => {
    const tile = el("button", `gallery-tile${db.profile.bannerImage === image.src ? " selected" : ""}`);
    tile.type = "button";
    tile.style.backgroundImage = `url('${image.src}')`;
    tile.title = image.name;
    tile.setAttribute("aria-label", `Use ${image.name} banner`);
    tile.appendChild(el("span", "gallery-name", image.name));
    tile.addEventListener("click", () => selectBannerImage(image.src, image.name));
    gallery.appendChild(tile);
  });
}

function selectBannerImage(src, name) {
  db.profile.bannerImage = src;
  saveDb();
  applyBanner($("profileSheet").querySelector(".profile-banner"), true);
  renderBannerPresets();
  renderBannerGallery();
  closeBannerSheet();
  toast(`${name ? `${name} banner` : "Banner"} applied — free`);
}

function bindBannerPicker() {
  $("bannerColor").addEventListener("input", (event) => {
    const color = event.target.value;
    db.profile.bannerColor = color;
    db.profile.bannerImage = null;
    saveDb();
    $("bannerHex").textContent = color;
    $("bannerColorChip").style.background = color;
    applyBanner($("profileSheet").querySelector(".profile-banner"), true);
    renderBannerPresets();
    renderBannerGallery();
  });

  $("bannerAddBtn").addEventListener("click", () => {
    if (!bannerImages.length) {
      toast("No pictures in img/banners yet");
      return;
    }
    const current = bannerImages.findIndex((image) => image.src === db.profile.bannerImage);
    const next = bannerImages[(current + 1) % bannerImages.length];
    selectBannerImage(next.src, next.name);
  });

  const sheet = $("bannerSheet");
  sheet.addEventListener("click", (event) => {
    if (event.target === sheet) closeBannerSheet();
  });
}

bindBannerPicker();
