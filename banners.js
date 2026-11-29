/* Banner images — every picture in img/banners.
   BANNER_MANIFEST keeps the known files in a fixed order; the folder is also
   listed when the host allows it, so a new picture dropped into img/banners
   shows up in the picker without editing any code. */
const BANNER_FOLDER = "img/banners/";
const BANNER_MANIFEST = [
  "wing-shadow.webp",
  "aurora.svg",
  "sunset-dunes.svg",
  "neon-grid.svg",
  "sakura-dusk.svg",
  "ocean-drift.svg",
  "embers.svg",
  "mint-glow.svg",
  "moonlit-sky-6.gif",
  "surreal.gif",
];
const BANNER_EXT = /\.(webp|png|jpe?g|gif|avif|svg)$/i;
const bannerImages = [];
let bannersLoaded = false;

function bannerName(file) {
  const words = file
    .replace(/\.[^.]+$/, "")
    .replace(/[-_]+/g, " ")
    .trim();
  return words.replace(/\b\w/g, (letter) => letter.toUpperCase()) || "Banner";
}

function addBanner(file) {
  const name = String(file).split(/[\\/]/).pop().trim();
  if (!name || !BANNER_EXT.test(name)) return false;
  if (bannerImages.some((banner) => banner.file.toLowerCase() === name.toLowerCase())) return false;
  bannerImages.push({ file: name, src: BANNER_FOLDER + name, name: bannerName(name) });
  return true;
}

BANNER_MANIFEST.forEach(addBanner);

function bannerImageLoads(src) {
  return new Promise((resolve) => {
    const probe = new Image();
    probe.onload = () => resolve(true);
    probe.onerror = () => resolve(false);
    probe.src = src;
  });
}

async function loadBannerImages() {
  if (bannersLoaded) return bannerImages;
  bannersLoaded = true;
  try {
    const response = await fetch(BANNER_FOLDER, { cache: "no-store" });
    if (!response.ok) return bannerImages;
    const listing = await response.text();
    const found = listing.match(/[A-Za-z0-9._%+-]+\.(?:webp|png|jpe?g|gif|avif|svg)/gi) || [];
    for (const entry of found) {
      const name = entry.split(/[\\/]/).pop();
      if (bannerImages.some((banner) => banner.file.toLowerCase() === name.toLowerCase())) continue;
      if (await bannerImageLoads(BANNER_FOLDER + name)) addBanner(name);
    }
  } catch {
    /* The host does not list folders — BANNER_MANIFEST above is the list. */
  }
  return bannerImages;
}
