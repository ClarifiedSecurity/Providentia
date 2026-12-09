import { Controller } from "@hotwired/stimulus";
import Fuse from "fuse.js/basic";

const SELECTED_CLASSES = ["bg-indigo-50", "dark:bg-gray-600"];
const SEARCH_SCORE_THRESHOLD = 0.6;

export default class extends Controller {
  static targets = [
    "trigger",
    "panel",
    "icon",
    "label",
    "breadcrumb",
    "list",
    "search",
    "noResults",
    "input",
  ];
  static values = { selectedId: String };

  currentParent = null;

  connect() {
    this.rows = Array.from(this.panelTarget.querySelectorAll("li[data-id]"));
    this.searchableRows = new Fuse(
      this.rows.map((row) => ({ row, name: row.dataset.name })),
      {
        keys: ["name"],
        includeScore: true,
      },
    );
    this.handleOutsideClick = (event) => {
      if (!event.composedPath().includes(this.element)) this.hide();
    };
    this.handleKeydown = (event) => {
      if (event.key === "Escape") this.hide();
    };
    document.addEventListener("click", this.handleOutsideClick);
    document.addEventListener("keydown", this.handleKeydown);

    const initial = this.rows.find(
      (row) => row.dataset.id == this.selectedIdValue,
    );
    if (initial && initial.dataset.leaf) this.markSelected(initial);
    this.renderLevel();
  }

  disconnect() {
    document.removeEventListener("click", this.handleOutsideClick);
    document.removeEventListener("keydown", this.handleKeydown);
  }

  toggle() {
    if (this.panelTarget.classList.contains("hidden")) {
      this.resetSearch();
      this.currentParent = null;
      this.renderLevel();
      this.show();
      this.searchTarget.focus();
    } else {
      this.hide();
    }
  }

  show() {
    this.panelTarget.classList.remove("hidden");
  }

  hide() {
    this.panelTarget.classList.add("hidden");
  }

  drill(event) {
    const row = event.target.closest("li[data-id]");
    this.resetSearch();
    this.currentParent = row.dataset.id;
    this.renderLevel();
    this.listTarget.scrollTop = 0;
  }

  search() {
    const query = this.searchTarget.value.trim();
    if (!query) {
      this.resetSearch();
      this.renderLevel();
      return;
    }
    this.breadcrumbTarget.classList.add("hidden");
    const matches = this.searchableRows
      .search(query)
      .filter((result) => result.score < SEARCH_SCORE_THRESHOLD);

    const visible = new Set(matches.map((match) => match.item.row));
    this.rows.forEach((row) =>
      row.classList.toggle("hidden", !visible.has(row)),
    );
    this.noResultsTarget.classList.toggle("hidden", matches.length > 0);
  }

  resetSearch() {
    this.searchTarget.value = "";
    this.breadcrumbTarget.classList.remove("hidden");
    this.noResultsTarget.classList.add("hidden");
  }

  navigate(event) {
    const parent = event.target.closest("[data-parent-target]").dataset
      .parentTarget;
    this.currentParent = parent || null;
    this.renderLevel();
  }

  select(event) {
    const row = event.target.closest("li[data-id]");
    if (this.selectedRow)
      this.selectedRow.classList.remove(...SELECTED_CLASSES);
    this.selectedRow = row;
    this.markSelected(row);
    this.iconTarget.innerHTML = `<i class="${row.dataset.icon}"></i>`;
    this.labelTarget.textContent = row.dataset.name;
    this.labelTarget.classList.remove("text-gray-400", "dark:text-gray-300");
    this.selectedIdValue = row.dataset.id;
    this.inputTarget.value = row.dataset.id;
    this.inputTarget.dispatchEvent(new Event("change", { bubbles: true }));
    this.hide();
  }

  renderLevel() {
    const key = this.currentParent || "";
    this.rows.forEach((row) => {
      row.classList.toggle("hidden", (row.dataset.parent || "") !== key);
    });
    this.renderBreadcrumb();
  }

  renderBreadcrumb() {
    this.breadcrumbTarget.innerHTML = "";

    let id = this.currentParent;
    while (id) {
      const row = this.rows.find((row) => row.dataset.id == id);
      this.breadcrumbTarget.prepend(
        this.separator(),
        this.crumb(row.dataset.name, row.dataset.id),
      );
      id = row.dataset.parent || null;
    }
    this.breadcrumbTarget.prepend(this.crumb("All", ""));
  }

  markSelected(row) {
    row.classList.add(...SELECTED_CLASSES);
  }

  crumb(label, parentId) {
    const button = document.createElement("button");
    button.type = "button";
    button.className = "hover:text-indigo-600 dark:hover:text-indigo-300";
    button.textContent = label;
    button.dataset.parentTarget = parentId;
    button.dataset.action = "os-tree-select#navigate";
    return button;
  }

  separator() {
    const span = document.createElement("span");
    span.className = "text-gray-300 dark:text-gray-500";
    span.textContent = "/";
    return span;
  }
}
