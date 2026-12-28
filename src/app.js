(function (root) {
  "use strict";

  var STORAGE_KEY = "copilotTodo.tasks.v1";

  function normalizeTaskName(value) {
    return typeof value === "string" ? value.trim() : "";
  }

  function createId() {
    if (root.crypto && typeof root.crypto.randomUUID === "function") {
      return root.crypto.randomUUID();
    }
    return Date.now().toString(36) + "-" + Math.random().toString(36).slice(2);
  }

  function parseStoredTasks(raw) {
    if (!raw) {
      return [];
    }

    try {
      var parsed = JSON.parse(raw);
      if (!Array.isArray(parsed)) {
        return [];
      }

      var seenIds = new Set();
      return parsed.reduce(function (tasks, item) {
        if (
          item &&
          typeof item === "object" &&
          typeof item.id === "string" &&
          item.id.trim() &&
          typeof item.name === "string"
        ) {
          var name = normalizeTaskName(item.name);
          if (name && !seenIds.has(item.id)) {
            seenIds.add(item.id);
            tasks.push({ id: item.id, name: name });
          }
        }
        return tasks;
      }, []);
    } catch (error) {
      return [];
    }
  }

  function createTodoStore(storage) {
    if (!storage) {
      return {
        load: function () { return []; },
        save: function () { return false; }
      };
    }

    function load() {
      try {
        return parseStoredTasks(storage.getItem(STORAGE_KEY));
      } catch (error) {
        return [];
      }
    }

    function save(tasks) {
      try {
        storage.setItem(STORAGE_KEY, JSON.stringify(tasks));
        return true;
      } catch (error) {
        return false;
      }
    }

    return { load: load, save: save };
  }

  function createTask(tasks, name) {
    var normalizedName = normalizeTaskName(name);
    if (!normalizedName) {
      return null;
    }

    var id = createId();
    while (tasks.some(function (task) { return task.id === id; })) {
      id = createId();
    }
    return { id: id, name: normalizedName };
  }

  function removeTask(tasks, id) {
    return tasks.filter(function (task) {
      return task.id !== id;
    });
  }

  var api = {
    STORAGE_KEY: STORAGE_KEY,
    normalizeTaskName: normalizeTaskName,
    createId: createId,
    parseStoredTasks: parseStoredTasks,
    createTodoStore: createTodoStore,
    createTask: createTask,
    removeTask: removeTask
  };

  if (typeof module !== "undefined" && module.exports) {
    module.exports = api;
  }

  if (typeof document === "undefined") {
    return;
  }

  var form = document.querySelector("#todo-form");
  var input = document.querySelector("#task-input");
  var list = document.querySelector("#task-list");
  var storage = null;
  try {
    storage = root.localStorage;
  } catch (error) {
    storage = null;
  }
  var store = createTodoStore(storage);
  var tasks = store.load();

  function render() {
    list.replaceChildren();

    tasks.forEach(function (task) {
      var item = document.createElement("li");
      var name = document.createElement("span");
      var deleteButton = document.createElement("button");

      item.className = "task-item";
      name.className = "task-name";
      name.textContent = task.name;
      deleteButton.type = "button";
      deleteButton.className = "delete-task";
      deleteButton.textContent = "Delete";
      deleteButton.setAttribute("aria-label", "Delete " + task.name);

      deleteButton.addEventListener("click", function () {
        tasks = removeTask(tasks, task.id);
        store.save(tasks);
        render();
      });

      item.append(name, deleteButton);
      list.append(item);
    });
  }

  form.addEventListener("submit", function (event) {
    event.preventDefault();
    var task = createTask(tasks, input.value);
    if (!task) {
      return;
    }

    tasks.push(task);
    store.save(tasks);
    input.value = "";
    render();
    input.focus();
  });

  render();
})(typeof window !== "undefined" ? window : globalThis);
