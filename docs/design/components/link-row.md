# Row that opens something

A line of the home, a person, a setting: pressing it opens a page.

Code: `LinkRow`, `PressArea` in `apps/client/lib/src/design/rows.dart`.

![On a phone](../../../apps/client/test/approved/components/link-row-touch.png)

![On Windows](../../../apps/client/test/approved/components/link-row-desk.png)

## When to use it

- For what waits on the home, for lists whose entries have a page, and for settings. Rows stand in a [panel](page-and-panel.md) with a line between them.

## When not to

- For an action. That is a [button](button.md) with a verb. What can be answered on the spot has one inside the row: `button`. The one exception is an action that belongs to a list of rows, «تسجيل الخروج» under «المزيد»: `isAction`.
- For a table with columns: a [list row](list-row.md).

## Properties

`LinkRow`

| Property | What it does |
|---|---|
| `title` | What it is |
| `onTap` | Opens it |
| `icon` | Before the title |
| `kind` | The colour of the icon, by the kinds of the [status chip](status-chip.md); `quiet` when left out |
| `about` | The second line, `small` and muted |
| `chips` | Only where something asks for it. Below the title on a phone, beside it on Windows |
| `count` | How many there are, before the arrow |
| `isAction` | It does something at once, so it has no arrow |
| `button` | An outlined [button](button.md) below the words, for what can be answered without opening anything: «السعر لم يتغيّر». The rest of the row still opens the page |
| `states` | Shows a state in the component sheet. No screen sets it |

`PressArea` is the surface under it, under a [row with a switch](switch-row.md) and under the places.

| Property | What it does |
|---|---|
| `child` | The content |
| `onTap` | What happens |
| `isChosen` | The one that is open |
| `states` | As above |

## States

| State | Looks and behaves |
|---|---|
| Usual | White |
| Under the pointer | `page` |
| Pressed | `selected` |
| Keyboard | A black ring of 3 inside the row, because the panel would cut it off outside. Enter presses it |

## Words

- The title says what it is; the second line whom or what it is about. A line of the home that counts nothing is absent.

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- That the button answers and the row opens: `apps/client/test/exchange_rate_test.dart`.
- `home-waiting`, `home-rate-old`, `staff` and `settings` among the images of the screens.
