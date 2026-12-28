var test = require("node:test");
var assert = require("node:assert/strict");
var todo = require("../src/app.js");

test("normalizes task names", function () {
  assert.equal(todo.normalizeTaskName("  Buy milk  "), "Buy milk");
  assert.equal(todo.normalizeTaskName("   "), "");
  assert.equal(todo.normalizeTaskName(null), "");
});

test("loads only valid persisted tasks and ignores malformed JSON", function () {
  assert.deepEqual(todo.parseStoredTasks("not-json"), []);
  assert.deepEqual(todo.parseStoredTasks(JSON.stringify({ tasks: [] })), []);
  assert.deepEqual(
    todo.parseStoredTasks(
      JSON.stringify([
        { id: "1", name: "  First  " },
        { id: "2", name: " " },
        { id: 3, name: "Invalid" },
        { id: "", name: "Empty ID" },
        { id: "1", name: "Duplicate ID" },
        { id: "__proto__", name: "Proto" },
        { id: "constructor", name: "Constructor" },
        { id: "toString", name: "To String" }
      ])
    ),
    [
      { id: "1", name: "First" },
      { id: "__proto__", name: "Proto" },
      { id: "constructor", name: "Constructor" },
      { id: "toString", name: "To String" }
    ]
  );
});

test("rejects empty additions and removes only the selected task ID", function () {
  assert.equal(todo.createTask([{ id: "existing", name: "Existing" }], "   "), null);
  assert.equal(todo.createTask([], "<img src=x onerror=alert(1)>").name, "<img src=x onerror=alert(1)>");

  var tasks = [
    { id: "1", name: "Repeat" },
    { id: "2", name: "Repeat" }
  ];
  assert.deepEqual(todo.removeTask(tasks, "1"), [{ id: "2", name: "Repeat" }]);
});

test("stores and restores tasks through an adapter", function () {
  var values = {};
  var storage = {
    getItem: function (key) {
      return Object.prototype.hasOwnProperty.call(values, key) ? values[key] : null;
    },
    setItem: function (key, value) {
      values[key] = value;
    }
  };
  var store = todo.createTodoStore(storage);

  assert.deepEqual(store.load(), []);
  assert.equal(store.save([{ id: "1", name: "Buy milk" }]), true);
  assert.deepEqual(store.load(), [{ id: "1", name: "Buy milk" }]);
});

test("storage failures keep operations usable", function () {
  var store = todo.createTodoStore({
    getItem: function () {
      throw new Error("blocked");
    },
    setItem: function () {
      throw new Error("blocked");
    }
  });

  assert.deepEqual(store.load(), []);
  assert.equal(store.save([{ id: "1", name: "Task" }]), false);
});

test("missing storage API keeps operations usable", function () {
  var store = todo.createTodoStore(null);
  assert.deepEqual(store.load(), []);
  assert.equal(store.save([{ id: "1", name: "Task" }]), false);
});

function createFakeElement(tagName) {
  return {
    tagName: tagName,
    className: "",
    textContent: "",
    type: "",
    children: [],
    attributes: {},
    listeners: {},
    append: function () {
      var children = Array.prototype.slice.call(arguments);
      this.children.push.apply(this.children, children);
    },
    replaceChildren: function () {
      this.children = [];
    },
    setAttribute: function (name, value) {
      this.attributes[name] = value;
    },
    addEventListener: function (name, listener) {
      this.listeners[name] = listener;
    },
    focus: function () {}
  };
}

function bootFakeDom(initialStorage) {
  var form = createFakeElement("form");
  var input = createFakeElement("input");
  var list = createFakeElement("ul");

  var document = {
    querySelector: function (selector) {
      if (selector === "#todo-form") return form;
      if (selector === "#task-input") return input;
      if (selector === "#task-list") return list;
      return null;
    },
    createElement: createFakeElement
  };

  var storage = {
    getItem: function () { return initialStorage === undefined ? null : initialStorage; },
    setItem: function (key, value) {
      initialStorage = value;
    }
  };

  var windowObject = { localStorage: storage, crypto: globalThis.crypto };
  global.document = document;
  global.window = windowObject;

  delete require.cache[require.resolve("../src/app.js")];
  require("../src/app.js");

  return { form: form, input: input, list: list, getStorage: function () { return initialStorage; } };
}

test("DOM flow adds trimmed text safely and deletes only the selected task", function () {
  var dom = bootFakeDom(null);
  dom.input.value = "  Buy milk  ";
  dom.form.listeners.submit({ preventDefault: function () {} });

  assert.equal(dom.list.children.length, 1);
  var item = dom.list.children[0];
  assert.equal(item.children[0].textContent, "Buy milk");
  assert.equal(item.children[0].innerHTML, undefined);

  dom.input.value = "  Buy milk  ";
  dom.form.listeners.submit({ preventDefault: function () {} });
  assert.equal(dom.list.children.length, 2);

  item.children[1].listeners.click();
  assert.equal(dom.list.children.length, 1);
  assert.equal(dom.list.children[0].children[0].textContent, "Buy milk");

  delete global.document;
  delete global.window;
});

test("DOM reload restores valid tasks and throwing localStorage keeps the app usable", function () {
  var dom = bootFakeDom(
    JSON.stringify([{ id: "restored-1", name: "<b>text, not HTML</b>" }])
  );
  assert.equal(dom.list.children.length, 1);
  assert.equal(dom.list.children[0].children[0].textContent, "<b>text, not HTML</b>");

  delete global.document;
  delete global.window;

  var throwingForm = createFakeElement("form");
  var throwingInput = createFakeElement("input");
  var throwingList = createFakeElement("ul");
  var throwingDocument = {
    querySelector: function (selector) {
      if (selector === "#todo-form") return throwingForm;
      if (selector === "#task-input") return throwingInput;
      if (selector === "#task-list") return throwingList;
      return null;
    },
    createElement: createFakeElement
  };
  var throwingWindow = { crypto: globalThis.crypto };
  Object.defineProperty(throwingWindow, "localStorage", {
    get: function () { throw new Error("blocked"); }
  });
  global.document = throwingDocument;
  global.window = throwingWindow;
  delete require.cache[require.resolve("../src/app.js")];
  require("../src/app.js");

  throwingInput.value = "In memory";
  throwingForm.listeners.submit({ preventDefault: function () {} });
  assert.equal(throwingList.children.length, 1);
  assert.equal(throwingList.children[0].children[0].textContent, "In memory");

  delete global.document;
  delete global.window;
});
