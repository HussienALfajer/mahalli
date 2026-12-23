# List row

One of many. On a phone a row has two lines; on Windows it is the row of a table.

Code: `ListRow`, `ListHead` in `apps/client/lib/src/design/rows.dart`.

![On a phone](../../../apps/client/test/approved/components/list-row-touch.png)

![On Windows](../../../apps/client/test/approved/components/list-row-desk.png)

## When to use it

- For invoices, devices, tickets, customers: everything there can be many of.

## When not to

- For three or four large choices: [choice tiles](choice-tile.md).

## Properties

`ListRow`

| Property | What it does |
|---|---|
| `child` | The content. On Windows, cells in the same widths as the head |
| `isChosen` | The row whose details are open |

`ListHead`

| Property | What it does |
|---|---|
| `child` | The titles of the columns, `small` and muted. An amount's title names the currency |

## States

| State | Looks and behaves |
|---|---|
| Usual | White; a `line` between rows. No stripes: on a poor screen they look like chosen rows |
| Chosen | `selected`, and a black bar of 4 at its start |
| Head | White with a `lineStrong` line below |

## Words

- The first line says what it is, the second what tells it from its neighbours: the number, the date.
- A list that shows only a part says so; it does not end as if it were complete.

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- `entries-local` among the images of the screens, on both.
- No row can be pressed yet. The first list that opens something adds that state here.
