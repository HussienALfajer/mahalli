# Sync line

Whether the other work devices have what was done here (F-OFF-002). One line that never stops anybody.

Code: `SyncLine` in `apps/client/lib/src/design/sync_line.dart`.

![Data on this phone only](../../../apps/client/test/approved/phone/entries-local.png)

![Synced](../../../apps/client/test/approved/phone/entries-connected.png)

![Offline](../../../apps/client/test/approved/phone/entries-offline.png)

![Stopped](../../../apps/client/test/approved/phone/entries-sync-stopped.png)

## When to use it

- On every main screen, near the title; at the end of the sign-in screen.

## When not to

- Inside a form. What is typed there is not saved yet, so it has nothing to say about it.

## Properties

| Property | What it does |
|---|---|
| None | It reads the state of the open shop by itself |

## States

| State | Looks and behaves |
|---|---|
| Not connected to a server | «البيانات على هذا الهاتف فقط», muted |
| Synced | «آخر مزامنة: الآن», then the time, then the date; muted |
| Connected, nothing exchanged yet | «لم تكتمل أول مزامنة بعد», muted. It lasts a moment and has no picture |
| Offline | «بلا إنترنت، العمل مستمر», amber |
| Stopped | «توقفت المزامنة», red. A [notice band](notice-band.md) below says why and what to do |

## Words

- Being offline is said together with what still works.

## How it is checked

- The images above are compared on every run of `apps/client/test/screens_phone_test.dart`; the component sheet has none, because the line needs a shop.
