# Empty, waiting, loading

There is nothing to show, not yet or not now.

Code: `EmptyState`, `WaitingState`, `LoadingRows` in `apps/client/lib/src/design/states.dart`.

![On a phone](../../../apps/client/test/approved/components/empty-waiting-loading-touch.png)

![On Windows](../../../apps/client/test/approved/components/empty-waiting-loading-desk.png)

## When to use it

- `EmptyState`: a list without entries.
- `WaitingState`: work that takes longer than a moment and that somebody has to know about.
- `LoadingRows`: a list that is being read.

## When not to

- When reading failed. An empty list then says something untrue: use a [notice band](notice-band.md).

## Properties

`EmptyState`

| Property | What it does |
|---|---|
| `icon` | What the entries are |
| `title` | That there are none yet |
| `body` | How the first one comes. May be left out when nothing is to be done |

`WaitingState`

| Property | What it does |
|---|---|
| `title` | What is being done |
| `body` | How long, and whether the application may be closed |

## States

| State | Looks and behaves |
|---|---|
| Empty | A muted icon, a title, one sentence. The main button of the screen creates the first entry |
| Waiting | A ring that turns, so that nobody takes it for a frozen screen |
| Loading | Grey bars in the shape of rows, only after a third of a second |

## Words

- «لا حركات بعد», not «لا توجد بيانات».

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- `entries-empty`, `fetching-shop` among the images of the screens.
