import { fly } from "./planet.js";

function toggleTheme() {
  const root = document.documentElement;
  const theme = root.dataset.theme === "light" ? "dark" : "light";
  root.dataset.theme = theme;
  localStorage.setItem("theme", theme);
}

window.notebookEffects = { fly, toggleTheme };
