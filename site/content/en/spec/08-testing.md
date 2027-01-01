---
source_hash: 4d044242dc038372a9740fef4e9e16075d56e87203755e7d70c8c2e5d32831b0
title: "8. Testing"
---
# 8. Testing

Kitsune is designed to be testable: dependency inversion and contracts make replacing an implementation trivial. This chapter defines where the tests live, how they relate to the barrel rule and which test doubles the architecture recognizes.

## 8.1 Location of the tests

The tests live **outside the code folder** (§4.1), in the one the language uses for them, and so **Kitsune does not control them**: not their hierarchy, not their barrels, not their names.

A tests layer is not created inside the production code. Doing so would put the test code into the final packaging and drag its dependencies into the production graph, besides contradicting the convention of most ecosystems.

**The example is from a Dart project**: the production code in `lib/`, the tests in `test/`, and the `_test.dart` suffix. Each language has its own convention for the tests folder and the name of its files, and its own is followed. **The tests folder is recommended to mirror the production path**: it is not mandatory, but it makes the test of each piece easy to find.

```text
root/
├── lib/  (or the project's code folder)
│   ├── configs/
│   ├── core/
│   └── interface/
└── test/                        ← outside lib/: Kitsune does not control it
    └── core/
        └── uses/
            └── services/
                └── tasks/
                    └── tasks_service_use_test.dart   ← mirrors core/uses/services/tasks/
```

**The architecture tests** (§8.4) go through all the production code and mirror no container, so they live in a folder of their own, outside the mirror.

## 8.2 The barrel and the tests

The barrel governs the coupling between **production** containers, inside the code folder. **The tests are not part of that graph** and live outside it (§8.1), so **they can import whatever they need**: a barrel, or a file from inside a container. With many test files, forcing them through the barrels would cost more than it protects.

**What is recommended** is to go in by the barrel when it is enough, because then a test does not break when the inside of another container changes, and to go in from inside only in the container under test. Whoever develops decides.

> [!NOTE]
>
> **Barrel rule in tests**
>
> The barrel governs production code, not the tests.
>
> A test imports whatever it needs: by the barrel or from inside.
>
> What is recommended: by the barrel, except in the container under test.

## 8.3 Test doubles

The test doubles of a service rule are first-class citizens of the architecture: they implement the contract, live in the tests zone, and are injected in the place where the injection would put the real implementation. They serve to test **interface/** and the coordination of its logic without running **core/**.

To test a service use against a real infrastructure resource, the recommendation is to use an ephemeral in-memory instance of that resource and inject it before building the service. This requires the infrastructure to offer a substitution point for tests, even when in production it is accessed in a centralized way.

- **What is replaced is how the resource is opened, not one already open.** The substitution point receives which one is asked for, for example its folder, and so a test has two at once.
- **The resources are replaced all at once, and then new service uses are created.** One created before can mix two resources and answer without an error.
- **A cut halfway is caused by a double of infra/** that fails in the operation it has to. The service use has no parameter for the tests (R52).
- **A resource replaced in one thread may not be seen in another.** Where the language separates them, the same substitution puts the work in the thread of the test.

| What is tested | What it is replaced with |
|---|---|
| The logic of interface/ and the entry point | A double of the consumer or of the service rule, injected in place of the real one. |
| The consumer | A double of the service rule. |
| The service use | The real resource in an ephemeral in-memory instance, injected into the infrastructure. |
| The adapter and the origin | They are tested directly, since they are pure transformations with no dependencies. |
| The policy rule | Nothing: it is tested directly, like the adapter. It is a pure rule with no dependencies. |

## 8.4 Architecture tests

The dependency and structure rules **are verified with tests** that walk the production code, in the test zone. They can be verified statically:

- **The containers**: R1 to R10. **The fixed form is whole**, with a single `injections/` container in **interface/**, directly in it or directly in the container for what is global that its map names (§8.5); in **core/** and **configs/**, domains hang from each container of a type; **every named container has its barrel**; one file of its own or its `container/`, and `container/` as the last level with two or more files; and **that every import goes in by the barrel it should** (§3.3).
- **The names**: R11 and R39 in the whole project, **from the inside out**: each barrel and each file carries every container that holds it, up to the first-level one of core/ or interface/ (in configs/, up to configs/), without skipping any; in interface/, a container that groups a type of element goes in only as the type of the element the file is and in its own barrel, and one named like the element that holds it is not repeated (§6.2.1). **No two files of interface/ have the same name**, at any level (R53), **and no file in a `container/` of infra/ is named like its barrel** (§4.3.4). **In core/ and configs/ the position says which container goes in the singular**, and it is checked whole; **in interface/**, where the project names its containers, it is checked that the right ones are there, in their order, and that **injections/ and those its map says group a type** (`element`) go in the singular, and the rest as they are (§8.5). And **one main class per file**, also in the three layers: the only one that carries the suffix of an element; a closed type, with its base and its variants, counts as one, and that of the response is one (§6.3). **The barrels of what is fixed and the two files of responses/ are checked with the names the Base fixes** (R1, §3.4), and so are the classes of those two files. **An element of `rules/data/` that lacks the suffix is recognized by who uses it** (§6.3.2). In the other structures, and if it is only passed to an adapter, it is looked at in review.
- **The map**: §8.5. **interface/ has the form of its map** in `kitsune.json`: each container, where the map has it; the map is whole, and **each container says what it is for**, also those of **configs/** and the structures of **infra/**.
- **Dependencies**: R12, R13, R14, R15, R16, R17, R21, R23, R34, R38, R42, R43, R44, R47, R54 and R55 (what imports what and where what is instantiated): among them, **that configs/ depends on no layer** (R55) **and that rules/ does not read configs/** (R31). **The flow goes down** (R17): rules/ does not know uses/ or infra/, an origin or an adapter does not know a service, and the response knows nobody; **a consumer only holds service rules**, never a service use (R15). **An origin does not know a data rule or an adapter** (R23): it stores the raw data, and converting it belongs to the adapter. **That it transforms it in another way**, such as reading a date from a text, is looked at in review. **What is looked at is the names a file uses, not only what it imports**: a barrel above reaches everything. **And any name of the other domain**, not only the ones with the suffix of the element: a member of it, such as an enum, does not carry it (§6.3). **From infra/ to infra/ it is checked that there are no cycles** (R16); **that it is used for its own resource and not for a use case cannot be recognized by the shape of the code**: it is looked at in review.
- **The services and the consumers**: R29, R33 and R52. **Only a service use creates the universal response** (R29). **Every public type of `core/uses/services/` is a service use that implements a service rule, and only one**, and its name ends in the chain of its rule; **every service rule has at least one service use**; and if it has several, none is named with the chain of its rule alone. **The constructor of a service use has no parameters**, and each parameter is a fault. **What is public in a service use is its contract**, and its file has nothing else public. **A private type keeps its limits** (§2.3.1): from outside it, at most one operation of its own is called, and nobody keeps it. **That it chooses among several jobs depending on what it receives is not recognized by the form of the code**: it is looked at in review. A one-to-one consumer receives the service use of a single service rule; one that receives those of several is a coordinator, and is named as such (R49).
- **The outside packages**: **the list of packages the code folder imports**, with the libraries of the language itself that touch data or the platform, each one with its layer and its reason, and **that each one is only imported in the layers it belongs to** (§4.5, R31): rules/ only imports pure packages. **The list also marks whether a package touches a resource** (in Dart, `dart:io`, an HTTP client, the connection of the database), and **what touches a resource is only used in infra/** (R51). The layer is not enough: uses/ and infra/ are both in core/. **What only gives the format**, like the type of a row, **the list says by its name**, not by its library: the same one can also bring what opens the connection. **uses/** uses those names and no others; **rules/, where the service rule lives, none** (R31). A generated type is valid if everything it receives from a package is declared.
- **What infra/ hands over** (§5.2.4): **each public operation of its own, against the closed list**, and what is not recognized is a fault. **That a type that receives the operations of a package does not leave infra/**, nor does a re-exported exception of the resource (§5.3); that in **core/** there is no value whose type is not checked; and that **uses/** does not turn a value into a function. **If the language has a rule of its own that sees what is not written, the project turns it on**, and the test looks at whether it is on. **That an operation receives an order in the language of the resource is not recognized by the form of the code**: it is looked at in review.
- **Time and randomness** (R51): the system clock, in all the code outside **infra/**; measuring, waiting and randomness, in **core/** and in **configs/**, which keeps how long a wait lasts and does not wait. **That a randomness of interface/ ends up in a piece of data** is looked at in review.
- **The shared kernel**: **the list of domains declared as kernel**, each one with its reason, which R38 and R43 allow to be imported; that a domain of the kernel **knows none that is not in it**; and that it **only has data rules and policies** (R50): a domain of the list only appears in `core/rules/data/` and in `core/rules/policies/`, and in no other structure of **core/** or of **configs/**. **The list only opens two doors, that of R38 and that of R43**: the test that no service imports another (R34) does not look at it.
- **The coordination**: **the list of declared pairs** (which coordinating consumer, or which atomic case, uses which other domain; inside its domain it is not needed), **without cycles**; **that only a declared atomic case uses the pieces of another domain** (R35); and **that each receipt is only built by its domain and only exposed by a coordinating consumer** (R48, R49).
- **The inventory of the data rules**: **the list of what each data rule has with a body** (its factories, its statics, a getter too, and its methods with parameters, except copyWith), each one **classified**: it builds its data, reads or writes its stored form, consults its own fields or coordinates, helps another one or is a request interface/ puts together (R22). **A factory that only redirects has no body, and it is only declared if it is a request**: the list also says what interface/ can build. **The test does not know whether something decides**: it makes whoever adds it answer that, and what decides is a policy (R41).
- **A place in a data rule**: **that it does not carry where it was read from** (R22) **cannot be recognized by the shape of the code**: a field named like a folder can be the data. It is looked at in review, with the question of R22.
- **The failures**: R30. **Every failure class lives in `core/rules/responses/failures/`**, and nowhere else, and **is one of the five base types or refines one of them** (§4.3). The test recognizes a failure by its type, not by its name or its container, so it also finds one that is out of place. **No list of failures is needed**: the place and the type already say which ones there are.
- **The message of a failure**: **interface/ does not read the message of a failure**, and **a failure of core/ carries no written text**, neither a sentence nor the text of an exception, its own or someone else's. **That core/ does not write sentences for people some other way**, like a policy that returns why something is not valid as text, **cannot be recognized by the shape of the code**: it is looked at in review (§5.3.1). It is not searched for by the language of the literals: core/ has texts that are correct, and a sentence can be in any language.

**None of these tests asks how interface/ is organized**, beyond what its map says (§8.5). They look at the containers, their barrels, their names and what each file imports, and hold the same for any form. **The project can add its own**, like those a recommended form recommends (§4.4.2).

**How they are written is up to the language**: an import analysis, a linter rule, or a test that walks the file tree. What the Base fixes is **what** is checked, not with what.

**Where they live**: in a folder of their own in the test zone, **outside the mirror** of §8.1; in a Dart project, `test/architecture/`. The mirror exists for navigating, and a test that walks all the production code mirrors no container: splitting it would force breaking into pieces the rules that look at two layers at once, such as R12 or R13.

**A project that adopts Kitsune with existing code can be born with a list of exceptions** in its `kitsune.json` (§8.5), its known breaches, which **can only be emptied**: what makes the tests fail is a fault that is not in the list and an exception that no longer occurs, which is deleted.

**A fault is recognized by its rule, its file, where it is inside it and its instruction**: what fails, what is asked of it on the spot and what it is given to. **Not by its line**, which changes when something else moves, **nor only by its count**, which lets one be fixed and another equal one be added without anybody seeing it. The line is printed to find it. What repeats the same in the same place carries its count.

**There are two things a declared fault covers up**, and that is why those are fixed first: in a method that already holds the resource, another use that does not name it; and what goes through a declared door, like a field that keeps the clock. In a project without exceptions neither of them exists.

**Each rule is translated into what the test can see.** The Base says what is forbidden; the test has to say **how it is recognized** in that language and that framework. This also holds for §4.4, *"interface/ never implements business logic or makes business decisions"*: the project writes what shape that logic takes there (for example, building or transforming a data rule of the domain from the interface), and the test looks for it. **Beware of what is written the same and does something else**: in a language with patterns, destructuring a data rule is written like building it, and only reads. Since its unnamed constructor is private (R22), building is recognized by the named factory. **A rule without a translation is watched by no one.**

**A violation that does not fit the work in progress is declared, not hidden.** It goes into the list of exceptions, by rule and file, **with the work that will resolve it written beside it**, and the list still cannot grow any other way. It is not a deviation: it has a destination and a test that keeps it from growing.

**A case no rule covers is not a fault, and does not go in that list**: it is an open case (§1.4.1), and has its own, `openCases`. **The tests show it every time they run**, with a reminder on each case that does not have its `issue`, and **do not fail because of it**. It does not disable any rule either: if the code of an open case breaks one, the test of that rule fails all the same.

## 8.5 The map of interface/

**The form of interface/ is decided by the project** (R3), and that is why neither a test nor whoever opens the project for the first time, a person or an agent, can guess it: **what each container is, what it holds and what it is for**. The project writes it in **`kitsune.json`**, at the root of the project, outside the code folder (§4.1): **its map**. The architecture tests check **interface/** against it, and whoever is going to add something reads it to know where it goes.

**Every Kitsune project has its `kitsune.json`.** It says that the project follows Kitsune and which version of the Base, and it has a part per layer, each one with a note that says who fixes its form. The form of **configs/** and **core/** is fixed by the Base, and the tests check it without asking. **In them the project only creates two kinds of container, and the map says what each of those holds**: the containers of **configs/**, one per type of configuration (§4.2), and the structures of **infra/**, one per resource (§4.3.4). About the rest of **core/** it says nothing: its structures are fixed by the Base, and what the project creates in them are domains, which the Base already knows by where they are. **interface/** has the whole map. The code of the project does not read it. **The lists of §8.4 also go in it**: the packages, the shared kernel, the pairs, the receipts, the inventory of the data rules, the exceptions and the open cases, each one under its key and with its reason. That way a project has **a single Kitsune file**, validated whole with the same schema.

```json
{
  "$schema": "https://kitsune-architecture.github.io/kitsune-architecture/schemas/kitsune-3.0.json",
  "base": "3.0",
  "language": "en",
  "note": "This project follows Kitsune Architecture 3.0. …",
  "configs": {
    "note": "Technical configuration … The Base fixes its form …",
    "map": {
      "constants": { "does": "Fixed values the whole application reads." }
    }
  },
  "core": {
    "note": "Business logic … The Base fixes all of it but the structures of infra/ …",
    "infra": {
      "map": {
        "database": { "does": "The local database where the tasks are kept." }
      }
    }
  },
  "interface": {
    "note": "Entry and exit … The project decides its form (R3) …",
    "global": "shared",
    "holds": ["layouts", "shared"],
    "map": {
      "layouts": {
        "element": "layout",
        "does": "A frame that several pages share.",
        "holds": ["pages", "views"]
      },
      "pages": { "element": "page", "does": "A screen." },
      "views": {
        "element": "view",
        "does": "A region of a layout.",
        "ownFolders": true
      },
      "shared": {
        "does": "What several layouts or pages use.",
        "holds": ["components", "injections"]
      },
      "components": { "element": "component", "does": "A reusable piece." }
    }
  }
}
```

| Key | What it says |
|---|---|
| `$schema` | The address of its schema (below), which carries the version of the Base. |
| `base` | The version of the Base the project follows. A test of another version says so and checks nothing. |
| `language` | **The language of the project**, by its code (`en`, `es`…). **If it is missing, it is `en`.** The sentences of this file (the `note`, the `does` and the reasons of the lists), the comments and documentation of the code, and what the project leaves in its history (commit messages, branch names and *pull requests*) are written in it. **A single value changes all of that.** It does not change the names of the code (§6), and it is not the language the product comes out in: the texts whoever uses it sees belong to its translation. Whoever writes in the project, a person or an agent, writes in that language. **The history before the adoption is not rewritten, nor is it a fault**; the comments and documentation of the code are put in it. The tests do not guess the language of a sentence: it is looked at in review. |
| `note` | A sentence per file and one per layer: what the layer is and who fixes its form. It is the first thing whoever opens the file reads. **If the project follows a recommended form**, like Kitsune for screens, the note of `interface` says so, with its version. |
| `configs.map` | Each container of **configs/**, by its name, with its `does` sentence: what it holds. |
| `core.infra.map` | Each structure of **infra/**, by its name, with its `does` sentence: which resource it is. |
| `interface.global` | The container of **interface/** where the project gathers what is global. The **injections/** container lives directly in it or directly in **interface/** (R1). If it is missing, **injections/** lives directly in **interface/**. |
| `interface.holds` | The containers that hang directly from **interface/**. |
| `interface.map` | Each container of **interface/**, by its name, with what it is: |
| `element` | If present, the container **groups a type of element**, and this is the type, in the singular: `views` → `view`. What hangs directly from it is always an element of that type, even if it is named like another container of the map (`app/router/pages/` is a router), and it goes into names only as the type of the element the file is, and into its own barrel (R39, §6.2.1). If absent, the container **names a thing**, and goes into names as it is. |
| `does` | A sentence: what it is for. **Mandatory**: it is what whoever arrives reads. |
| `holds` | The containers each of its elements can have or, if it names a thing, it can have itself. If it is missing, none: only its file and its `container/`. |
| `ownFolders` | If it is `true`, each element can also have **folders of its own**, free, like the parts of a view that grows. What hangs from them is not looked at by the map; the Base does look at it. |
| `packages`, `kernel`, `coordinators`, `atomic`, `proofs`, `inventory`, `exceptions` | **The lists of §8.4**, each one optional: the layer of each outside package, whether it touches a resource and, of each library of its own, the names that only give the format (`format`); the domains of the shared kernel; the coordinating consumers and the atomic cases, with the domains they use; the receipts and their domain; what each data rule has with a body, classified, and the requests that only redirect (R22); and the exceptions, grouped by rule and file, with the work that will solve them and each fault by its place (`in`) and its instruction (`what`). **Each declaration carries its reason** (`why`, or `resolvedBy` in an exception): to declare is to decide. The schema gives their form. |
| `openCases` | **The open cases** (§1.4.1), optional: what no rule covers and how the project solved it. Each one carries `case`, the case and the rules that were looked at; `solution`, what the project did and where; `why`, its reason; and, when it is sent to Kitsune, `issue`, its address. |

**injections/ is fixed by the Base**, and always goes in the singular (`projects_injection_shared`): **it is never a key of the map**, and it appears in the `holds` of where it lives, **interface/** or the container for what is global.

**The schema.** The keys, their types and what each one means are in a JSON schema (JSON Schema) published on the Kitsune site, **one per version of the Base**, and it does not change once published: `schemas/kitsune-3.0.json`. An editor that reads `$schema` completes the keys and marks the one that does not exist; an agent reads it to know what each one means; the tests validate the file with it before checking the project.

**How it is checked:**

- **It is a closed list.** The keys are fixed by the Base, in its schema; the values, by the project. A key that is not in the schema makes the tests fail. A new key arrives with a new version of the Base; the project never adds it.
- **The map asks for more, never for less.** No key disables a rule, and nothing in the map allows what the Base forbids: a second **injections/**, or one outside its two places, fails all the same. The exceptions have their own list, `exceptions`, which can only be emptied, and the open cases theirs, `openCases`, which allows nothing: it only informs (§8.4).
- **The map is whole.** Each name of a `holds` is in the map, each container of the map can be reached from **interface/**, and `global` hangs directly from **interface/**.
- **interface/ has the form of its map.** Each container is where the map has it; one the map does not have there makes the tests fail, and the error says what that place holds according to the map. **What the map allows and the project does not use yet is not a fault**: the map says what there can be. The container for what is global, on the other hand, exists.
- **Each container says what it is for**: the `does` of each container of **interface/** and **configs/** and of each structure of **infra/** is written, and each container of **configs/** and each structure of **infra/** is in the map.
- **The map changes on purpose.** Whoever changes the form of **interface/**, a person or an agent, also changes the map and writes what the new container does; if they do not, the tests fail and say what to change. **The map can be written by hand or learned from the project**: what learns it only adds, does not change what a person wrote and writes nothing if the project does not comply with the Base. What only needs declaring does not stop it: it lists it, and the tests fail until it is declared.
