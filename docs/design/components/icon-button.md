# Icon button

A small thing beside the work: copy, back, sign out.

Code: Material's `IconButton`, dressed by the theme in `apps/client/lib/src/design/look.dart`.

![On a phone](../../../apps/client/test/approved/components/icon-button-touch.png)

![On Windows](../../../apps/client/test/approved/components/icon-button-desk.png)

## When to use it

- For an icon everybody knows: back, copy, delete a digit.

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

## Words

- The tooltip is a verb or the word of the place it goes to: «رجوع»، «تسجيل الخروج».
- What is done rarely with the whole shop stands in «الإعدادات», not behind an icon.

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- On every image with an arrow back.
