# Row with a switch

Something that is on or off for somebody, such as a permission.

Code: `SwitchRow` in `apps/client/lib/src/design/rows.dart`.

![On a phone](../../../apps/client/test/approved/components/switch-row-touch.png)

![On Windows](../../../apps/client/test/approved/components/switch-row-desk.png)

## When to use it

- For a list of things that are each on or off. The value counts when the form is saved.

## When not to

- For one of several: a [choice tile](choice-tile.md).
- For something that happens at once and matters: a button, with a question before it.

## Properties

| Property | What it does |
|---|---|
| `label` | What is on or off |
| `value` | On or off |
| `onChanged` | Null: the value stands there as the word «نعم» or «لا» |
| `note` | Below the label: why it cannot be changed, or what it does when the label alone does not say it. With such an explanation the label is as strong as the title of a [row that opens something](link-row.md) |

## States

| State | Looks and behaves |
|---|---|
| Off | A white track with a grey edge |
| On | A black track; the knob stands on the other side, so colour is not the only sign |
| Cannot be changed by this person | A word instead of the switch, never a pale switch |
| Under the pointer, pressed, keyboard | As a [row that opens something](link-row.md). The whole row is the target |

## Words

- The label names the thing, not the act: «الاسترجاع», not «تفعيل الاسترجاع».

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- `employee`, `new-employee-manager-end` and `employee-suspended` among the images of the screens.
