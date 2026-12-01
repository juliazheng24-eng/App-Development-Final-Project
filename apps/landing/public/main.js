// Cookly landing page: light/dark toggle and footer year.

const STORAGE_KEY = 'cookly-theme';
const root = document.documentElement;

function readSavedTheme() {
  try {
    return localStorage.getItem(STORAGE_KEY);
  } catch {
    return null; // storage blocked (private mode etc.)
  }
}

function saveTheme(theme) {
  try {
    localStorage.setItem(STORAGE_KEY, theme);
  } catch {
    // Not critical: the choice just won't be remembered.
  }
}

function systemPrefersDark() {
  return window.matchMedia('(prefers-color-scheme: dark)').matches;
}

function currentTheme() {
  return root.dataset.theme || (systemPrefersDark() ? 'dark' : 'light');
}

function applyTheme(theme) {
  root.dataset.theme = theme;
  const toggle = document.querySelector('[data-theme-toggle]');
  if (toggle) {
    const next = theme === 'dark' ? 'light' : 'dark';
    toggle.setAttribute('aria-label', `Switch to ${next} mode`);
  }
}

const saved = readSavedTheme();
applyTheme(saved === 'dark' || saved === 'light' ? saved : currentTheme());

document.querySelector('[data-theme-toggle]')?.addEventListener('click', () => {
  const next = currentTheme() === 'dark' ? 'light' : 'dark';
  applyTheme(next);
  saveTheme(next);
});

const year = document.querySelector('[data-year]');
if (year) year.textContent = String(new Date().getFullYear());
