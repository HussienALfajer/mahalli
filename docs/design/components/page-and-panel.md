# Page and panel

The frame of a screen. It puts the main button where the hand is.

Code: `AppPage`, `MainBar`, `Panel`, `Bar` in `apps/client/lib/src/design/page.dart`.

![On a phone](../../../apps/client/test/approved/components/page-and-panel-touch.png)

![On Windows](../../../apps/client/test/approved/components/page-and-panel-desk.png)

## When to use it

- `AppPage`: every form and every message that fills a screen.
- `MainBar`: the main button of a phone's screen that is not an `AppPage`, such as a list.
- `Panel`: a white surface on the grey page, on Windows.
- `Bar`: a white bar along the top or the bottom of a phone's screen.

## When not to

- A panel inside a panel. Use space or a `line`.

## Properties

`AppPage`

| Property | What it does |
|---|---|
| `title` | What is done here |
| `children` | The content, with `s16` between |
| `main` | The main button |

`MainBar`, `Panel`

| Property | What it does |
|---|---|
| `child` | The content |

`Bar`

| Property | What it does |
|---|---|
| `child` | The content |
| `padding` | Around the content |
| `atTop` | Whether its line is below or above |

## States

| State | Looks and behaves |
|---|---|
| Phone | The title above, the content scrolls, the main button stays at the bottom and moves up with the keyboard |
| Windows | One panel of 480 in the middle, the title above it, the main button at its end |
| Opened from another screen | An arrow before the title goes back |

## Words

- The title and the main button say the same thing: «حركة جديدة», «حفظ الحركة».

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- Every screen on a small phone with large text and in the smallest window: `apps/client/test/screens_small_test.dart`, `apps/client/test/screens_window_test.dart`.
