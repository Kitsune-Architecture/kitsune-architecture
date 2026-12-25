---
source_hash: 4c5e723bf29bcde3e970ad9882075863ed3d848d51a8ce1285bbe0a1af55ce53
title: "8. Testing"
---
# 8. Testing

Kitsune is designed to be testable: dependency inversion and contracts make replacing an implementation trivial. This chapter defines where the tests live, how they relate to the barrel rule, and what test doubles the architecture recognizes.

## 8.1 Location of the tests

The tests live in their own folder at the root of the package, a sibling of the production code and outside the three layers. That folder is explicitly declared as a non-container zone: it is exempt from Kitsune's hierarchy and only mirrors the structure of the production code to ease navigation.

A tests layer is not created inside the production code. Doing so would put the test code into the final packaging and drag its dependencies into the production graph, besides contradicting the convention of most ecosystems.

```text
root/
├── lib/  (or the production code directory)
│   ├── configs/
│   ├── core/
│   └── interface/
└── test/                        ← non-container zone, outside the hierarchy
    └── core/
        └── services/
            └── tasks/
                └── tasks_service_use_test.dart   ← mirrors the production path
```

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
