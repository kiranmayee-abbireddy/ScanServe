// Expanding morphing pill + blurred backdrop
const navPill = document.getElementById('nav-pill');
const navToggle = document.getElementById('nav-toggle');
const navLinks = document.getElementById('nav-links');
const navBackdrop = document.getElementById('nav-backdrop');

function setMenuOpen(open) {
  if (!navPill || !navLinks || !navBackdrop || !navToggle) return;
  navPill.classList.toggle('open', open);
  navLinks.hidden = !open;
  navBackdrop.classList.toggle('open', open);
  navToggle.setAttribute('aria-expanded', String(open));
}

navToggle?.addEventListener('click', () => {
  const isOpen = navPill?.classList.contains('open') ?? false;
  setMenuOpen(!isOpen);
});

navBackdrop?.addEventListener('click', () => setMenuOpen(false));
navLinks?.querySelectorAll('a').forEach((link) => {
  link.addEventListener('click', () => setMenuOpen(false));
});

// Tab switcher for Flutter screen previews
const tabs = document.querySelectorAll('.screen-tab');
const panels = document.querySelectorAll('.phone-panel');

tabs.forEach((tab) => {
  tab.addEventListener('click', () => {
    const target = tab.dataset.target;
    tabs.forEach((t) => t.setAttribute('aria-selected', 'false'));
    panels.forEach((p) => p.classList.remove('active'));
    tab.setAttribute('aria-selected', 'true');
    document.getElementById(target)?.classList.add('active');
  });
});

// Scroll-linked translucent ivory liquid fill while Hero stays pinned
const heroPour = document.querySelector('.hero-pour');
window.addEventListener(
  'scroll',
  () => {
    if (!heroPour || prefersReduced) return;
    const progress = Math.min(1, Math.max(0, window.scrollY / window.innerHeight));
    heroPour.style.setProperty('--fill', progress.toFixed(3));
  },
  { passive: true }
);

// Cursor food-photo trail in Hero
const hero = document.getElementById('hero');
const heroTrail = document.getElementById('hero-trail');
const foodImages = [
  'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?auto=format&fit=crop&w=400&q=80',
  'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?auto=format&fit=crop&w=400&q=80',
  'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=400&q=80',
  'https://images.unsplash.com/photo-1630383249896-424e482df921?auto=format&fit=crop&w=400&q=80',
  'https://images.unsplash.com/photo-1596797038530-2c107229654b?auto=format&fit=crop&w=400&q=80',
  'https://images.unsplash.com/photo-1561336313-0bd5e0b27ec8?auto=format&fit=crop&w=400&q=80',
];

let lastX = 0;
let lastY = 0;
let imgIdx = 0;
const prefersReduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

hero?.addEventListener('mousemove', (e) => {
  if (prefersReduced || !heroTrail) return;
  const rect = hero.getBoundingClientRect();
  const x = e.clientX - rect.left;
  const y = e.clientY - rect.top;
  const dist = Math.hypot(x - lastX, y - lastY);
  if (dist < 90) return;

  lastX = x;
  lastY = y;

  const img = document.createElement('img');
  img.src = foodImages[imgIdx % foodImages.length];
  img.alt = '';
  img.className = 'trail-photo';
  img.style.left = `${x}px`;
  img.style.top = `${y}px`;
  img.style.setProperty('--rot', `${(imgIdx % 2 === 0 ? -1 : 1) * (4 + (imgIdx % 6))}deg`);
  imgIdx++;

  heroTrail.appendChild(img);
  setTimeout(() => img.remove(), 1050);
});

// Reveal #why background pattern once section is fully scrolled into view
const whySection = document.getElementById('why');
if (whySection && 'IntersectionObserver' in window) {
  const observer = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        whySection.classList.toggle('revealed', entry.isIntersecting);
      });
    },
    { threshold: 0.75 }
  );
  observer.observe(whySection);
}

// Horizontal side-slider between For Customers & For Owners
const rolesTrack = document.getElementById('roles-track');
document.getElementById('to-owners-btn')?.addEventListener('click', () => {
  rolesTrack?.classList.add('show-owners');
});
document.getElementById('to-customers-btn')?.addEventListener('click', () => {
  rolesTrack?.classList.remove('show-owners');
});

// Fetch latest release APK from GitHub Releases
async function loadLatestRelease() {
  const btn = document.getElementById('download-apk-btn');
  const meta = document.getElementById('release-meta');
  const fallbackUrl =
    'https://github.com/kiranmayee-abbireddy/ScanServe/releases/latest';

  try {
    const res = await fetch(
      'https://api.github.com/repos/kiranmayee-abbireddy/ScanServe/releases/latest'
    );
    if (!res.ok) throw new Error('No release yet');
    const data = await res.json();
    const apkAsset = (data.assets || []).find((a) =>
      a.name.toLowerCase().endsWith('.apk')
    );

    if (apkAsset && apkAsset.browser_download_url) {
      btn.href = apkAsset.browser_download_url;
      btn.setAttribute('download', apkAsset.name);
      const sizeMb = (apkAsset.size / (1024 * 1024)).toFixed(1);
      meta.textContent = `Latest: ${data.tag_name} (${sizeMb} MB)`;
    } else {
      btn.href = data.html_url || fallbackUrl;
      meta.textContent = `Release ${data.tag_name} on GitHub`;
    }
  } catch {
    btn.href = fallbackUrl;
    meta.textContent = 'Available on GitHub Releases';
  }
}

loadLatestRelease();
