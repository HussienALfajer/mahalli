# Choice tile

One of a few large things to choose from: a person's name, one of two ways to begin.

Code: `ChoiceTile`, `OptionTile` in `apps/client/lib/src/design/controls.dart`.

![On a phone](../../../apps/client/test/approved/components/choice-tile-touch.png)

![On Windows](../../../apps/client/test/approved/components/choice-tile-desk.png)

## When to use it

- Up to about nine choices that are worth a large target.
- When a choice needs a second line: a role, an explanation.
- `OptionTile`: a setting with two to five values, one below the other, that is saved with the press: «ما يراه الزبون», «السعر المعتمد».

## When not to

- For many choices: a [list](list-row.md) with a search.
- To do something at once that cannot be undone.

## Properties

`ChoiceTile`

| Property | What it does |
|---|---|
| `child` | What stands inside; it brings its own padding |
| `onTap` | Chooses it. Null: it cannot be chosen now, and what stands inside says why |
| `isChosen` | At most one of a group |
| `states` | Shows a state in the component sheet without a pointer. No screen sets it |

`OptionTile` is as wide as its panel and brings its own words and mark.

| Property | What it does |
|---|---|
| `title` | The value, in the words of the shop |
| `about` | Below it: what it means, or better an example with the shop's own numbers |
| `isChosen` | The value that counts now: it also has a check mark |
| `onTap` | Chooses it. Null: it cannot be chosen now |
| `whyNot` | Takes the place of `about` while it cannot be chosen, and says what to do first |

## States

| State | Looks and behaves |
|---|---|
| Usual | White with a `lineStrong` edge |
| Under the pointer | `page` |
| Pressed | `selected`, with the usual edge |
| Keyboard | The black ring |
| Chosen | `selected` and a black edge of 2. The edge is what tells it on a poor screen; an `OptionTile` has a check mark too |
| Cannot be chosen now | The title is muted, and the second line says what is missing: «سجّل هذا السعر أولًا.» When it is the value that counts, its title stays black |

## Words

- The first line is the choice, the second says what follows: «إنشاء محل جديد», «لأول جهاز عمل في المحل. لا يحتاج إلى إنترنت.»

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- `start`, `sign-in`, `rate-in-use`, `customer-sees` among the images of the screens.
