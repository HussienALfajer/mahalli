# Short message

Says what has just been done, and goes by itself.

Code: `showMessage` in `apps/client/lib/src/design/values.dart`; the look is in the theme, `apps/client/lib/src/design/look.dart`.

![On a phone](../../../apps/client/test/approved/components/short-message-touch.png)

![On Windows](../../../apps/client/test/approved/components/short-message-desk.png)

## When to use it

- After saving, copying, sending.

## When not to

- For an error. It would be gone before it is read: a [notice band](notice-band.md).
- For anything that has to be answered.

## Properties

| Property | What it does |
|---|---|
| `messenger` | Taken before the work starts, because the screen may be gone when it ends |
| `text` | One line |
| `isNotice` | It tells what happened to the person, not what they did: an information mark instead of the green check |

## States

| State | Looks and behaves |
|---|---|
| Shown | White with a black edge and a green check mark, above the main button and never on it |
| Another one comes | It replaces the one before it. Messages that wait for each other name an old entry |
| After four seconds | Gone |

## Words

- What was done, with its number: «حُفظت الحركة A-000005».

## How it is checked

- Its images above, in both sizes, are compared on every run of `apps/client/test/component_sheet_test.dart`.
- That the last message wins: `apps/client/test/behaviour_test.dart`; that nothing else shows one: `scripts/source-rules.mjs`.
