// animation of transition between the menu and the calendar, with a planet flying across the screen

const FORM = 800; // ms of formation of the planet
const HOLD = 60;
const RELEASE = 700;
const STEPS = 64; // points per ribbon

const PALETTES = {
  dark: ["#a964f7", "#5fd8ea", "#ff9476", "#6a72f0"],
  light: ["#a56cf0", "#2fc4d6", "#ff8f76", "#7488ea"],
};


const RIBBONS = [
  ...Array.from({ length: 9 }, (_, i) => ({
    latitude: ((i - 4) / 4) * 1.2,
    halfWidth: 0.115,
    from: 1,
    to: 1,
  })),
  { latitude: 0, halfWidth: 0, from: 1.42, to: 1.62 },
  { latitude: 0, halfWidth: 0, from: 1.7, to: 1.8 },
].map((ribbon, i) => ({ ...ribbon, start: i * 2.4, delay: ((i * 5) % 11) / 11 }));

const clamp = (x) => Math.min(1, Math.max(0, x));
const ease = (x) => 1 - (1 - x) ** 3;


function point(ribbon, side, t, loose, spin, view) {
 
  const taper = 1 - Math.min(1, loose * 3) * (1 - Math.sin(Math.PI * t));
  const latitude =
    ribbon.latitude + side * ribbon.halfWidth * (1 + loose * 1.6) * taper;
  const middle = (ribbon.from + ribbon.to) / 2;
  const size = middle + (side * (ribbon.to - ribbon.from) * taper) / 2;
  const radius = Math.cos(latitude) * size + middle * loose * loose * 5;
  const angle = ribbon.start + t * Math.PI * 2 + spin + loose * 2.4;
  const x = radius * Math.cos(angle);
  const z = radius * Math.sin(angle);
  const y =
    Math.sin(latitude) * size * (1 + loose * 1.5) +
    loose * Math.sin(t * 5 + ribbon.start) * 1.7;

  const y1 = y * 0.93 - z * 0.37;
  const z1 = y * 0.37 + z * 0.93;
  const depth = view.radius / Math.max(0.6, 1 - z1 * 0.11);
  return {
    x: view.x + (x * 0.92 - y1 * 0.39) * depth,
    y: view.y + (x * 0.39 + y1 * 0.92) * depth,
    front: z1 >= 0,
  };
}


function pieces(ribbon, looseAt, spin, view) {
  const result = [];
  let piece = null;
  for (let i = 0; i <= STEPS; i++) {
    const t = i / STEPS;
    const loose = looseAt(t);
    const a = point(ribbon, -1, t, loose, spin, view);
    const b = point(ribbon, 1, t, loose, spin, view);
    if (!piece || piece.front !== a.front) {
      piece?.points.push([a, b]);
      piece = { front: a.front, start: t, points: [] };
      result.push(piece);
    }
    piece.points.push([a, b]);
  }
  return result;
}


function gradients(ctx, view, colors, spin) {
  const cycle = view.radius * 3.4;
  const turn = spin / (Math.PI * 2);
  const shift = (turn - Math.floor(turn)) * cycle;
  const stops = colors.length * 3;
  return colors.map((_, offset) => {
    const from = -cycle * 2 + shift;
    const to = from + cycle * 3;
    const gradient = ctx.createLinearGradient(
      view.x + from, view.y + from * 0.42, view.x + to, view.y + to * 0.42,
    );
    for (let i = 0; i <= stops; i++) {
      gradient.addColorStop(i / stops, colors[(offset + i) % colors.length]);
    }
    return gradient;
  });
}

function drawPiece(ctx, piece, gradient) {
  const { points, front } = piece;
  if (points.length < 2) return;
  const alpha = ctx.globalAlpha;
  const strength = front ? 1 : 0.35;

  const edge = new Path2D();
  points.forEach(([a], i) => (i ? edge.lineTo(a.x, a.y) : edge.moveTo(a.x, a.y)));
  const band = new Path2D(edge);
  for (let i = points.length - 1; i >= 0; i--) {
    band.lineTo(points[i][1].x, points[i][1].y);
  }

  ctx.fillStyle = ctx.strokeStyle = gradient;
  ctx.globalAlpha = alpha * strength * 0.42;
  ctx.fill(band);
  ctx.globalAlpha = alpha * strength * 0.16;
  ctx.lineWidth = 9;
  ctx.stroke(edge);
  ctx.globalAlpha = alpha * strength;
  ctx.lineWidth = 1.8;
  ctx.stroke(edge);
  ctx.globalAlpha = alpha;
}

function drawBody(ctx, view, colors, solid) {
  const { x, y, radius } = view;
  const body = ctx.createRadialGradient(
    x - radius * 0.35, y - radius * 0.4, 0, x, y, radius,
  );
  body.addColorStop(0, colors[1]);
  body.addColorStop(0.55, colors[3]);
  body.addColorStop(1, colors[0]);
  const alpha = ctx.globalAlpha;
  ctx.globalAlpha = alpha * solid * 0.3;
  ctx.fillStyle = body;
  ctx.beginPath();
  ctx.arc(x, y, radius, 0, Math.PI * 2);
  ctx.fill();
  ctx.globalAlpha = alpha;
}

function draw(ctx, elapsed, entering, width, height, colors) {
  const forming = clamp(elapsed / FORM);
  const leaving = clamp((elapsed - FORM - HOLD) / RELEASE);
  const zoom = entering
    ? 0.8 + 0.2 * ease(forming) + 0.6 * leaving ** 2
    : 1.35 - 0.35 * ease(forming) - 0.45 * leaving ** 2;
  const view = {
    x: width / 2,
    y: height / 2,
    radius: Math.min(width, height) * 0.25 * zoom,
  };
  const spin = (entering ? 1 : -1) * elapsed * 0.003;

  const looseAt = (ribbon) => (t) => {
    const arrival = clamp((forming * 1.6 - ribbon.delay * 0.3 - t * 0.3) / 1);
    const departure = clamp((leaving * 1.5 - ribbon.delay * 0.25 - t * 0.25) / 1);
    return Math.max(1 - ease(arrival), departure ** 2);
  };

  ctx.clearRect(0, 0, width, height);
  ctx.globalAlpha = Math.min(1, forming * 2.5) * (1 - leaving) ** 1.3;
  const fills = gradients(ctx, view, colors, -spin);
  const drawn = RIBBONS.flatMap((ribbon, i) =>
    pieces(ribbon, looseAt(ribbon), spin, view).map((piece) => [piece, i]),
  );
  for (const [piece, i] of drawn) {
    if (!piece.front) drawPiece(ctx, piece, fills[i % fills.length]);
  }
  drawBody(ctx, view, colors, forming ** 3 * (1 - leaving) ** 2);
  for (const [piece, i] of drawn) {
    if (piece.front) drawPiece(ctx, piece, fills[i % fills.length]);
  }
}

function animate(entering) {
  const canvas = document.createElement("canvas");
  canvas.className = "flight";
  canvas.setAttribute("aria-hidden", "true");
  const scale = Math.min(window.devicePixelRatio || 1, 1.5);
  const width = window.innerWidth;
  const height = window.innerHeight;
  canvas.width = width * scale;
  canvas.height = height * scale;
  document.body.append(canvas);

  const ctx = canvas.getContext("2d");
  ctx.scale(scale, scale);
  ctx.lineJoin = "round";
  const colors = PALETTES[document.documentElement.dataset.theme] ?? PALETTES.dark;
  const start = performance.now();
  const frame = () => {
    const elapsed = performance.now() - start;
    if (elapsed >= FORM + HOLD + RELEASE) return canvas.remove();
    draw(ctx, elapsed, entering, width, height, colors);
    requestAnimationFrame(frame);
  };
  requestAnimationFrame(frame);
}

const wait = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

export async function fly(scene) {
  const root = document.documentElement;
  const still = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  if (!still) {
    root.dataset.flying = "";
    animate(scene === "calendar");
    await wait(FORM + HOLD);
  }
  root.dataset.scene = scene;
  setTimeout(() => {
    window.scrollTo(0, 0);
    delete root.dataset.flying;
  }, 60);
}
