# Choice tile

One of a few large things to choose from: a person's name, one of two ways to begin.

Code: `ChoiceTile` in `apps/client/lib/src/design/controls.dart`.

![On a phone](../../../apps/client/test/approved/components/choice-tile-touch.png)

![On Windows](../../../apps/client/test/approved/components/choice-tile-desk.png)

## When to use it

- Up to about nine choices that are worth a large target.
- When a choice needs a second line: a role, an explanation.

## When not to

- For many choices: a [list](list-row.md) with a search.
- To do something at once that cannot be undone.

## Properties

| Property | What it does |
|---|---|
| `child` | What stands inside; it brings its own padding |
| `onTap` | Chooses it |
| `isChosen` | At most one of a group |
| `states` | Shows a state in the component sheet without a pointer. No screen sets it |

## States

| State | Looks and behaves |
|---|---|
| Usual | White with a `lineStrong` edge |
| Under the pointer | `page` |
| Pressed | `selected`, with the usual edge |
| Keyboard | The black ring |
| Chosen | `selected` and a black edge of 2. The edge is what tells it on a poor screen |

## Words

- The first line is the choice, the second says what follows: «إنشاء محل جديد», «لأول جهاز عمل في المحل. لا يحتاج إلى إنترنت.»

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- `start`, `sign-in` among the images of the screens.
