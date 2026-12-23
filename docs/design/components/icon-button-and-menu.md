# Icon button and menu

Small things beside the work: copy, back, and the menu of what is done rarely.

Code: Material's `IconButton`, `PopupMenuButton` and `PopupMenuItem`, dressed by the theme in `apps/client/lib/src/design/look.dart`.

![On a phone](../../../apps/client/test/approved/components/icon-button-and-menu-touch.png)

![On Windows](../../../apps/client/test/approved/components/icon-button-and-menu-desk.png)

## When to use it

- For an icon everybody knows: back, copy, delete a digit, more.
- The menu holds what is done once a month: connecting the shop, licences, signing out.

## When not to

- For anything done every day. It gets a button with words.
- For an action nobody would guess from the picture.

## Properties

| Property | What it does |
|---|---|
| `tooltip` | Required. It is the name for a screen reader, and appears under the pointer |
| `icon` | Outlined icons, 24 |
| `onPressed` | Null: it cannot be pressed now |

## States

| State | Looks and behaves |
|---|---|
| Usual | Muted icon, no box; the space around it still answers to a finger |
| Under the pointer | `selected` |
| Pressed | `line` |
| Keyboard | The black ring |
| Cannot be pressed | A pale icon |
| Menu open | White, a thin edge, a shadow. It closes with Escape or a tap beside it |

## Words

- The entries of a menu are actions, like buttons: «ربط المحل بالخادم».
- The menu itself is «المزيد».

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- `menu` among the images of the screens.
