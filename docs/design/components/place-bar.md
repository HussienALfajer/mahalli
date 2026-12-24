# Bar

The places of the application on a phone, at the bottom of the first page of every place (decision 0016).

Code: `PlaceBar` in `apps/client/lib/src/design/places.dart`.

![On a phone](../../../apps/client/test/approved/components/place-bar-touch.png)

![On Windows](../../../apps/client/test/approved/components/place-bar-desk.png)

## When to use it

- Once, by the frame. It has at most five entries, and «المزيد» is always the last.

## When not to

- On a page that is opened inside a place: that has the arrow back, and its height belongs to the content and the main button.
- On Windows: the [side menu](side-menu.md).

## Properties

| Property | What it does |
|---|---|
| `entries` | As in the side menu |

## States

| State | Looks and behaves |
|---|---|
| Place | A muted icon above its word |
| Open place | `selected` and a black bar of 4 on top. A place that is found under «المزيد» keeps «المزيد» open |
| Large text | A word that does not fit becomes smaller, so that every place stays in one line |

## Words

- One word. The icon alone is never enough.

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- On every image of a place on a phone, with two to five entries.
- `apps/client/test/frame_test.dart`.
