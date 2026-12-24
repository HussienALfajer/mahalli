# Side menu

The places of the application on Windows, at the start of every screen, and below them the person who is working (decision 0016).

Code: `SideMenu` in `apps/client/lib/src/design/places.dart`.

![On a phone](../../../apps/client/test/approved/components/side-menu-touch.png)

![On Windows](../../../apps/client/test/approved/components/side-menu-desk.png)

## When to use it

- Once, by the frame around every screen of somebody who has signed in.

## When not to

- On a phone: the [bar](place-bar.md).
- For the parts of one place. They stand inside it.

## Properties

| Property | What it does |
|---|---|
| `shopName` | Above the places, two lines at most |
| `entries` | The open places in their order. Each has `label`, `icon`, `isOpen` and `onTap` |
| `person`, `role` | Who is working |
| `onPerson` | Opens «حسابي» |
| `onSignOut` | Signs out |
| `sync` | The [sync line](sync-line.md) |

## States

| State | Looks and behaves |
|---|---|
| Place | A muted icon and its word on white |
| Open place | `selected`, a black icon and a black bar of 4 at its start |
| Under the pointer, pressed, keyboard | As a [row that opens something](link-row.md) |
| The window is too low | The places scroll; the person and the sync line stay |
| A page with nothing to press | Tab goes from there to the first place |

## Words

- The arrow of signing out points out of the screen to the left: `signOutIcon`, because the one of Material does not turn in a right-to-left screen.
- One word for a place, the same as its title. What somebody may not open is absent, never grey (decision 0016, point 7).

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- On every image of the screens on Windows.
- `apps/client/test/frame_test.dart`: the places of each role, and going through them with Tab.
