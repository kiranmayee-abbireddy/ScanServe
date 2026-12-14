// Top morphing navigation on scroll + spring-bounce menu toggle
const siteHeader = document.querySelector('.site-header');
const navToggle = document.getElementById('nav-toggle');
const morphNavLinks = document.querySelectorAll('#morph-nav a');

window.addEventListener(
  'scroll',
  () => {
    if (!siteHeader) return;
    siteHeader.classList.toggle('scrolled', window.scrollY > 40);
  },
  { passive: true }
);

navToggle?.addEventListener('click', () => {
  if (!siteHeader) return;
  const isOpen = siteHeader.classList.toggle('open');
  navToggle.setAttribute('aria-expanded', String(isOpen));
  navToggle.textContent = isOpen ? 'Close' : 'Menu';
});

morphNavLinks.forEach((link) => {
  link.addEventListener('click', () => {
    siteHeader?.classList.remove('open');
    navToggle?.setAttribute('aria-expanded', 'false');
    if (navToggle) navToggle.textContent = 'Menu';
  });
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
