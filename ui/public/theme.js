// Se carga antes de pintar para que la app no parpadee en el otro modo.
document.documentElement.dataset.theme =
  localStorage.getItem("theme") === "light" ? "light" : "dark";
