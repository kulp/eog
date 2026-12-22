"use strict";

const state = { pages: [], index: 0, showB: false };

const imgEl = document.getElementById("img");
const captionEl = document.getElementById("caption");
const statsEl = document.getElementById("stats");
const sidebarEl = document.getElementById("sidebar");

function current() {
  return state.pages[state.index];
}

function renderList() {
  const ul = document.createElement("ul");
  state.pages.forEach((p, i) => {
    const li = document.createElement("li");
    li.id = "row-" + p.page;
    if (i === state.index) li.className = "current";
    const a = document.createElement("span");
    a.textContent = "page " + p.page;
    const b = document.createElement("span");
    b.textContent = p.pct.toFixed(2) + "%";
    li.append(a, b);
    li.addEventListener("click", () => {
      state.index = i;
      render();
    });
    ul.appendChild(li);
  });
  sidebarEl.replaceChildren(ul);
}

function render() {
  const p = current();
  if (!p) return;
  imgEl.src = "data/" + (state.showB ? p.b : p.a);
  imgEl.alt =
    "page " + p.page + " as rendered by " + (state.showB ? "LilyPond 2.26" : "LilyPond 2.24");
  captionEl.textContent =
    "page " + p.page + " of " + state.pages.length +
    " — " + (state.showB ? "B: LilyPond 2.26" : "A: LilyPond 2.24");
  statsEl.textContent =
    p.pct.toFixed(4) + "% of pixels differ (" + p.ae + " of " + p.total + ")";
  renderList();
}

function step(delta) {
  const next = Math.min(Math.max(state.index + delta, 0), state.pages.length - 1);
  if (next !== state.index) {
    state.index = next;
    render();
  }
}

window.addEventListener("keydown", (ev) => {
  if (ev.key === " " || ev.key === "t") {
    ev.preventDefault();
    state.showB = !state.showB;
    render();
  } else if (ev.key === "ArrowDown") {
    ev.preventDefault();
    step(+1);
  } else if (ev.key === "ArrowUp") {
    ev.preventDefault();
    step(-1);
  }
});

fetch("data/dataset.json")
  .then((r) => r.json())
  .then((ds) => {
    state.pages = ds.pages;
    render();
  })
  .catch(() => {
    sidebarEl.textContent = "Failed to load data/dataset.json.";
  });