---
source_hash: 99a2a8c03c4e8b7911ffa97bb45a755aaec8c71d4425366e67c82c9ec438c09e
title: "8. Testing"
---
# 8. Testing

Kitsune is designed to be testable: dependency inversion and contracts make replacing an implementation trivial. This chapter defines where the tests live, how they relate to the barrel rule, and what test doubles the architecture recognizes.

## 8.1 Location of the tests

The tests live in their own folder at the root of the package, a sibling of the production code and outside the three layers. That folder is explicitly declared as a non-container zone: it is exempt from Kitsune's hierarchy and only mirrors the structure of the production code to ease navigation.

A tests layer is not created inside the production code. Doing so would put the test code into the final packaging and drag its dependencies into the production graph, besides contradicting the convention of most ecosystems.

**The example is from a Dart project**: the production code in `lib/`, the tests in `test/`, and the `_test.dart` suffix. Each language has its own convention for the tests folder and the name of its files, and its own is followed; what does not change is that the tests zone mirrors the production path.

```text
root/
├── lib/  (or the production code directory)
│   ├── configs/
│   ├── core/
│   └── interface/
└── test/                        ← non-container zone, outside the hierarchy
    └── core/
        └── uses/
            └── services/
                └── tasks/
                    └── tasks_service_use_test.dart   ← mirrors core/uses/services/tasks/
```

**The mirror has one declared exception: architecture tests** (§8.4). They walk all the production code and mirror no container, so **they live in a folder of their own in the test zone, outside the mirror and exempt from the hierarchy**, just like the test zone as a whole.

## 8.2 The barrel and the tests

The barrel governs the coupling between production containers. From that purpose two bounded permissions for tests are derived, which do not weaken the general rule.

- A test may import, in white-box fashion, the internal elements of the single container it is testing.
- It must consume any other container only through its barrel, exactly like the production code.

This exception is automatically validatable: by mirroring the path, a tool can deduce which container is under test and allow its internals only to that test, flagging any access to the internals of other containers. In practice many elements are already reachable through the barrel because the flow requires it, so white-box access is only needed for the truly private.

> [!NOTE]
>
> **Barrel rule in tests**
>
> The test of container X  → may access the internals of X.
>
> That same test           → accesses any other container only through its barrel.
>
> The purpose of the barrel is to govern production coupling.
>
> Tests are not part of that graph, which is why the exception is legitimate and bounded.

## 8.3 Test doubles

The test doubles of a service rule are first-class citizens of the architecture: they implement the contract, live in the tests zone, and are injected in the place where the injection would put the real implementation. They serve to test interface/ and the coordination of logic/ without executing core/.

To test a service use against a real infrastructure resource, the recommendation is to use an ephemeral in-memory instance of that resource and inject it before building the service. This requires the infrastructure to offer a substitution point for tests, even when in production it is accessed in a centralized way.

| What is tested | What it is replaced with |
|---|---|
| logic/ and the entry point | A double of the consumer or of the service rule, injected in place of the real one. |
| The consumer | A double of the service rule. |
| The service use | The real resource in an ephemeral in-memory instance, injected into the infrastructure. |
| The adapter and the origin | They are tested directly, since they are pure transformations with no dependencies. |
| The policy rule | Nothing: it is tested directly, like the adapter. It is a pure rule with no dependencies. |

## 8.4 Architecture tests

The dependency and structure rules **are verified with tests** that walk the production code, in the test zone. They can be verified statically:

- **Structure**: R7, R8, and R10 (`container/` and barrels).
- **Dependencies**: R12, R13, R14, R16, R21, R34, R38, R42, R43, R44, and R47 (what imports what and where what is instantiated).
- **The shared kernel**: **the list of domains declared as kernel**, each one with its reason, which R38 and R43 allow to be imported; and that a kernel domain **knows none that is not**.
- **Coordination**: **the list of declared pairs** (which coordinating consumer, or which atomic case, uses which domain), **without cycles**, and **that each receipt is built only by its own domain** (R48, R49).
- **The message of a failure**: **interface/ does not read the message of a failure**; **a failure from core/ carries no written text**, neither a sentence nor the text of an exception, its own or an outside one; and **core/ has no literals in the language of its users outside a declared list**, each entry with its reason: the content created in the project, which carries the project's language and not the interface's, and what is not a sentence. **With the second check alone, a sentence comes back another way**: a policy that returns why something is not valid.

**How they are written is up to the language**: an import analysis, a linter rule, or a test that walks the file tree. What the Base fixes is **what** is checked, not with what.

**Where they live**: in a folder of their own in the test zone, **outside the mirror** of §8.1; in a Dart project, `test/architecture/`. The mirror exists for navigating, and a test that walks all the production code mirrors no container: splitting it would force breaking into pieces the rules that look at two layers at once, such as R12 or R13.

**A project that adopts Kitsune with existing code can start with a list of exceptions**, its known violations, which **can only shrink**: a new exception makes the tests fail.

**Each rule is translated into what the implementation can see.** The Base says what is forbidden; the test has to say **how it is recognized** in that language and that framework. It also holds for §4.4, *"interface/ never contains business logic"*: each implementation writes what form that logic takes there (for example, building or transforming a domain data rule from the interface), and the test looks for it. **A rule without a translation is watched by no one.**

**A violation that does not fit the work in progress is declared, not hidden.** It goes into the list of exceptions, file by file, **with the work that will resolve it written beside it**, and the list still cannot grow any other way. It is not a deviation: it has a destination and a test that keeps it from growing.
