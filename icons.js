/* Discord-style SVG icon set.
   Every icon is drawn in a 24x24 box and takes the colour of the text it sits
   in (currentColor), so a button just needs its own colour set. */

const ICON_PATHS = {
  search:
    '<circle cx="10.6" cy="10.6" r="6.3" fill="none" stroke="currentColor" stroke-width="2"/><path d="M15.5 15.5 20.4 20.4" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>',
  close:
    '<path d="M5.3 3.9 12 10.6 18.7 3.9 20.1 5.3 13.4 12l6.7 6.7-1.4 1.4L12 13.4l-6.7 6.7-1.4-1.4L10.6 12 3.9 5.3 5.3 3.9Z"/>',
  more:
    '<circle cx="5" cy="12" r="1.9"/><circle cx="12" cy="12" r="1.9"/><circle cx="19" cy="12" r="1.9"/>',
  plus: '<path d="M10.9 3.4h2.2v7.5h7.5v2.2h-7.5v7.5h-2.2v-7.5H3.4v-2.2h7.5V3.4Z"/>',
  check: '<path d="M9.3 17.1 4.4 12.2l1.6-1.6 3.3 3.3 8-8.2 1.6 1.6-9.6 9.8Z"/>',
  chevronRight:
    '<path d="M9.1 4.6 16.4 12l-7.3 7.4" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>',
  chevronLeft:
    '<path d="M14.9 4.6 7.6 12l7.3 7.4" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>',
  chevronDown:
    '<path d="M4.6 9.1 12 16.4l7.4-7.3" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>',
  hashtag:
    '<path d="M9.4 3.4 7.6 20.6M16.4 3.4l-1.8 17.2M3.6 8.9h17M3.4 15.1h17" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>',
  megaphone:
    '<path d="M4 9.4A1.6 1.6 0 0 1 5.6 7.8h3.1l8.9-4.3A1 1 0 0 1 19 4.6v14.8a1 1 0 0 1-1.4.9l-8.9-4.3H5.6A1.6 1.6 0 0 1 4 14.4V9.4Z"/><path d="M10 16.4h2.3l1 3.3a1.2 1.2 0 0 1-1.2 1.6h-1.2a1.2 1.2 0 0 1-1.2-1l-.9-3.9H10Z"/>',
  list: '<path d="M3.4 5.8h17.2v2.2H3.4zM3.4 10.9h17.2v2.2H3.4zM3.4 16h17.2v2.2H3.4z"/>',
  star: '<path d="M12 2.2 14.6 7.9l6.2.8-4.5 4.3 1.1 6.1L12 16.3l-5.4 2.8 1.1-6.1-4.5-4.3 6.2-.8L12 2.2Z"/>',
  person:
    '<path d="M12 3.2a4.4 4.4 0 1 1 0 8.8 4.4 4.4 0 0 1 0-8.8Zm0 10.3c3.9 0 6.8 1.9 6.8 4.3V20H5.2v-2.2c0-2.4 2.9-4.3 6.8-4.3Z"/>',
  personAdd:
    '<path d="M9.6 3.2a4.4 4.4 0 1 1 0 8.8 4.4 4.4 0 0 1 0-8.8Zm0 10.3c3.9 0 6.8 1.9 6.8 4.3V20H2.8v-2.2c0-2.4 2.9-4.3 6.8-4.3Z"/><path d="M17.4 2.2h2v2.8h2.8v2h-2.8v2.8h-2V7h-2.8V5h2.8V2.2Z"/>',
  info: '<circle cx="12" cy="12" r="9" fill="none" stroke="currentColor" stroke-width="2"/><circle cx="12" cy="7.6" r="1.3"/><path d="M12 11v6" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>',
  chat: '<path d="M6 3.4h12A3.6 3.6 0 0 1 21.6 7v6.6a3.6 3.6 0 0 1-3.6 3.6h-6.8L6 21.4v-4.2H6a3.6 3.6 0 0 1-3.6-3.6V7A3.6 3.6 0 0 1 6 3.4Z"/>',
  phone:
    '<path d="M6.6 10.8a15 15 0 0 0 6.6 6.6l2.2-2.2a1 1 0 0 1 1-.25c1.2.4 2.5.6 3.8.6a1 1 0 0 1 1 1V20a1 1 0 0 1-1 1C10.6 21 3 13.4 3 4a1 1 0 0 1 1-1h3.2a1 1 0 0 1 1 1c0 1.3.2 2.6.6 3.8a1 1 0 0 1-.25 1l-2.35 2Z"/>',
  video:
    '<path d="M4 5h11a2 2 0 0 1 2 2v3l4-2.5v9L17 14v3a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2Z"/>',
  microphone:
    '<path d="M12 2.6a3.4 3.4 0 0 1 3.4 3.4v5.6a3.4 3.4 0 0 1-6.8 0V6A3.4 3.4 0 0 1 12 2.6Zm-6 8.4h1.8a4.2 4.2 0 0 0 8.4 0H18a6 6 0 0 1-5 5.9V20h3v2H8v-2h3v-3.1A6 6 0 0 1 6 11Z"/>',
  send: '<path d="M3.1 20.9 21.4 12 3.1 3.1v6.6L14 12 3.1 14.3v6.6Z"/>',
  gift: '<path d="M3.2 6.6h17.6v3.8H3.2z"/><path d="M5 10.4h14v8.2a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2v-8.2Z"/><path d="M9.4 6.4c-1.6 0-2.6-1-2.6-2.1s1-2.1 2.6-2.1c2 0 2.6 2 2.6 4.2M14.6 6.4c1.6 0 2.6-1 2.6-2.1s-1-2.1-2.6-2.1c-2 0-2.6 2-2.6 4.2" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/>',
  emoji:
    '<circle cx="12" cy="12" r="9.1" fill="none" stroke="currentColor" stroke-width="1.9"/><circle cx="9" cy="10" r="1.25"/><circle cx="15" cy="10" r="1.25"/><path d="M7.9 14.1a4.7 4.7 0 0 0 8.2 0" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round"/>',
  bell:
    '<path d="M12 2.2a6.2 6.2 0 0 1 6.2 6.2v3.8l1.9 3.3a1.2 1.2 0 0 1-1 1.8H4.9a1.2 1.2 0 0 1-1-1.8l1.9-3.3V8.4A6.2 6.2 0 0 1 12 2.2Z"/><path d="M9.5 18.8h5a2.5 2.5 0 0 1-5 0Z"/>',
  pencil:
    '<path d="M3.2 16.9 15.4 4.7l3.9 3.9L7.1 20.8 3.2 21l.1-4.1Z"/><path d="M17 3.1 18.8 1.6a1.4 1.4 0 0 1 2 0l1.8 1.8a1.4 1.4 0 0 1 0 2L20.9 7 17 3.1Z"/>',
  note:
    '<path d="M6 3.75h8.5L19 8.25V20.25H6V3.75Z" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/><path d="M14.2 4v4.6h4.6" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/><path d="M9 12.2h6M9 15.6h6" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/>',
  flag: '<path d="M4.6 2.2h2.2v19.6H4.6V2.2Z"/><path d="M6.8 3.6h12.4l-2.6 4.9 2.6 4.9H6.8V3.6Z"/>',
  shop:
    '<path d="M6.4 8.4V6.6a5.6 5.6 0 0 1 11.2 0v1.8h2.6l.8 11.4a2 2 0 0 1-2 2.2H5a2 2 0 0 1-2-2.2L3.8 8.4h2.6Zm2.2 0h6.8V6.6a3.4 3.4 0 0 0-6.8 0v1.8Z" fill-rule="evenodd"/>',
  nitro: '<path d="M12 2.2 13.9 9l6.8 1.9-6.8 1.9-1.9 6.8-1.9-6.8L3.3 11 10.1 9 12 2.2Z"/>',
  gear:
    '<circle cx="12" cy="12" r="3.3" fill="none" stroke="currentColor" stroke-width="1.9"/><path d="M12 2.4v2.7M12 18.9v2.7M2.4 12h2.7M18.9 12h2.7M5.2 5.2l1.9 1.9M16.9 16.9l1.9 1.9M18.8 5.2l-1.9 1.9M7.1 16.9l-1.9 1.9" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round"/>',
  orb: '<path d="M8.2 3h7.6l4.8 6L12 21 3.4 9l4.8-6Z" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linejoin="round"/>',
  link:
    '<path d="M9.6 14.4 14.4 9.6" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round"/><path d="M11.9 6.9 13.4 5.4a3.9 3.9 0 0 1 5.5 5.5l-1.5 1.5" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round"/><path d="M12.1 17.1 10.6 18.6a3.9 3.9 0 0 1-5.5-5.5l1.5-1.5" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round"/>',
  image:
    '<rect x="3.5" y="4.5" width="17" height="15" rx="2.5" fill="none" stroke="currentColor" stroke-width="1.8"/><circle cx="9" cy="10" r="1.6"/><path d="M4.6 17.6 10 12.2l3 3 2.5-2.5 4 4" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>',
};

function iconMarkup(name, size = 20, className = "") {
  const inner = ICON_PATHS[name] || "";
  const cls = className ? ` class="${className}"` : "";
  return `<svg${cls} viewBox="0 0 24 24" width="${size}" height="${size}" fill="currentColor" aria-hidden="true" focusable="false">${inner}</svg>`;
}

function iconEl(name, size = 20, className = "") {
  const host = document.createElement("span");
  host.innerHTML = iconMarkup(name, size, className ? `svg-icon ${className}` : "svg-icon");
  return host.firstElementChild || host;
}

/* Fills every placeholder written in index.html: <span data-icon="search" data-size="18"> */
function hydrateIcons(root = document) {
  root.querySelectorAll("[data-icon]").forEach((node) => {
    if (node.dataset.iconDone) return;
    node.dataset.iconDone = "1";
    node.appendChild(iconEl(node.dataset.icon, Number(node.dataset.size) || 20));
  });
}
