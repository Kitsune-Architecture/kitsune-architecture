---
source_hash: 0581eebaf403dc9ad6936cbe80ad992469a67cb582366064a997ad60cc4a72f7
title: "Editing patterns"
version: "1.0"
spec: "3.0"
---
# 8 · Editing patterns

**How an interactive edit enters the core**: a text editor, a canvas, a properties panel. `kitsune_task_flow` has none (its forms send a name and that is all), so this chapter does not come from the example: they are **patterns**, not rules. They apply the Base to a case where it is easy to go wrong, because an editing screen has a lot of state and the temptation to decide in it is great.

**The risk they avoid**: that the screen ends up deciding how the data changes. Then there are two places that decide (the screen and the core), and what is seen and what is stored can disagree.

The code examples are illustrative, for an imaginary notes domain.

## 8.1 The edit enters through a command of the domain

**Each gesture that edits is translated into a command, and all of them enter through a single immediate operation** of the domain:

```dart
// In the domain's consumer: one operation for every edit.
ResponseRule<EditedNotesDataRule> edit(
  ContentNotesDataRule content,
  SelectionNotesDataRule selection,
  CommandNotesDataRule command,
);
```

- **The command is a data of the domain**: typing, splitting a paragraph, pasting, applying a style, moving an image. It lives in `core/rules/data/` like any data rule.
- **The service distributes it among its policies**, and the response is **the new content and the selection it leaves**.
- **The logic translates the gesture into a command** and adopts the response through **its single door**: one method that receives the result and updates the state.

**Why a single operation**: each new command is one more case of the same `switch`, not one more method in the consumer, in the service and in the logic. And the response always has the same shape, so the logic always adopts it the same way.

## 8.2 Undo belongs to the logic

**Undo and redo are the screen's history, not the data's**: the logic keeps the states it adopted and goes back to one. Since every change enters through the same door, the history comes for free: each adopted response is a step.

## 8.3 Ids are minted by the service

**A view does not invent ids.** A new paragraph, a pasted image: their id is set by the service when it applies the command. If the screen minted them, two screens could mint the same one.

## 8.4 Views do not build

**A view does not build or modify data rules**, not even for something as small as a default value. An architecture test watches it (*Business logic does not go in the interface*, in [Kitsune for screens](../../../implementations/screens/kitsune-screens.md#11-business-logic-does-not-go-in-the-interface)):

- **a default value is a getter** of the data rule or a response of the core, not a constructor in the view;
- **a form sends a command**, not a data rule assembled by hand;
- **what is provisional in a gesture** (how it would look while dragging) **asks for the same operation without writing**: the screen asks on every movement and, on release, that is written.

## 8.5 What the screen needs to paint, as a function

There are product rules the screen needs **to paint**: how much fits in a line, where a page breaks, how much indentation a paragraph admits. **They are not rewritten in the interface: the view receives them as a function, and that function asks the core for it through its consumer.**

```dart
// In the logic: the function the view receives asks the consumer.
int pageBreakOf(String text) => _notes.pageBreakOf(text).resolve(
  onSuccess: (at, _) => at,
  onFailure: (_) => text.length,
);

// In the page: the view receives the rule; it does not copy it.
PageViewEditor(breakOf: logic.pageBreakOf)
```

That way **what is seen and what is stored cannot disagree**: both come from the same policy, which only its service invokes ([R42](../../../spec/07-rules.md#r42)). **The operation is immediate** ([§5.6](../../../spec/05-data-flow.md#56-real-time)), because it waits for nothing, and that is why it can be asked for while painting.

## 8.6 A gesture says what it did; the core decides what changes

**The screen sends what the person did**, not the result it computed: *they dropped this marker at this position*, not *the left margin becomes 3 cm*. **What changes is decided by the domain**: which margin, of which section, with which limits.

**The command carries the change, not the value**: *rotate right*, *flip*, *remove the border*, instead of *the angle is 90*. The panel names **what** changes, and the policy decides **how**. If tomorrow the product changes its mind about how an image rotates, the policy changes and no screen does.

## 8.7 Is it a policy or does it belong to the data?

A query that resolves **the data's own coordinates** (which end of a selection comes first) belongs to the data rule itself, if it only reads. **If it chooses, it is a policy, even if it only reads**. The question that decides it:

> **Would the answer change if the product changed its mind about how it behaves?** If it would, it is a policy, and the screen asks for it through the consumer.
