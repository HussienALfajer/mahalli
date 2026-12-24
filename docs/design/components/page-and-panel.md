# Page and panel

The frame of a screen. It puts the main button where the hand is.

Code: `AppPage`, `PlacePage`, `MainBar`, `Panel`, `RowGroup`, `Bar` in `apps/client/lib/src/design/page.dart`.

![On a phone](../../../apps/client/test/approved/components/page-and-panel-touch.png)

![On Windows](../../../apps/client/test/approved/components/page-and-panel-desk.png)

## When to use it

- `AppPage`: every form and every message that fills a screen.
- `PlacePage`: the first page of a place, and a list that is opened from one. Its content scrolls by itself.
- `RowGroup`: rows inside an `AppPage`.
- `MainBar`: the main button of a phone's screen that is not an `AppPage`, such as a list.
- `Panel`: a white surface on the grey page, on Windows.
- `Bar`: a white bar along the top or the bottom of a phone's screen.

## When not to

- A panel inside a panel. Use space or a `line`; `RowGroup` does that on Windows, where an `AppPage` is a panel itself.

## Properties

`AppPage`

| Property | What it does |
|---|---|
| `title` | What is done here |
| `children` | The content, with `s16` between |
| `main` | The main button |
| `aside` | A way out that is not the main one, such as signing out. After everything else, so that the keyboard reaches it last |

`PlacePage`

| Property | What it does |
|---|---|
| `title` | The place, in the same word as in the menu and the bar; on the home of a phone the name of the shop |
| `about` | Below the title |
| `sync` | The [sync line](sync-line.md). On Windows the side menu has it already |
| `bands` | What needs attention, above the content |
| `child` | The content |
| `main` | The main button: beside the title on Windows, at the bottom of a phone |
| `bar` | The [bar](place-bar.md), on a phone |

`MainBar`, `Panel`, `RowGroup`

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
| Windows | One panel of 480, the title above it. The main button stands in the foot of the panel and stays while the content scrolls |
| Windows, opened from another screen | The title stands where a place has its title, whatever the height of the page: nothing moves under the pointer when the form grows. Below the panel stays room for a [short message](short-message.md) |
| Windows, nothing behind it | In the middle of the window |
| Opened from another screen | An arrow before the title goes back |

## Words

- The title and the main button say the same thing: «حركة جديدة», «حفظ الحركة».

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- Every screen on a small phone with large text and in the smallest window: `apps/client/test/screens_small_test.dart`, `apps/client/test/screens_window_test.dart`.
