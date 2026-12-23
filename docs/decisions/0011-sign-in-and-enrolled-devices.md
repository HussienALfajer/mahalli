# 0011 A PIN names the person, a key names the device

- Status: accepted
- Date: 2026-12-23
- Decides: D-07, the part needed before the walking skeleton. The device passcode and the storage of identity documents stay open and are due before M3
- Accepted by: the owner, on 2026-12-23 (chose 4 digits for staff and 6 for the owner, and accepted that a lost device hands over its unsent sales before its data is erased)

## Context

Each employee signs in with a personal PIN and is signed out automatically (F-EMP-003). Sign-in has to work with no connection (F-OFF-001), on a cashier computer that several people share and on a phone that one person carries. The audit log is only worth something if the name in it is right (F-EMP-004).

Earlier records passed on two things. The server opens a shop's file by the verified identity of the device and never by the content of a request (0010), so a device must have an identity. A lost device must be removable (0009). The database key already sits in the system key store of each device, and a recovery password can open the file when that is lost (0006).

A PIN is short. Whatever is done with it, a program that holds the stored check value can try every PIN. This record therefore asks what a PIN can protect, and what must be protected by something else.

## Options considered

What the PIN does:

- **A. The PIN names the person; the device key protects the data.** The database opens with the key of 0006. The PIN decides who is working and what they may do. Works offline, and adding or removing an employee touches no key.
- **B. The PIN opens the database.** Sounds stronger. Every PIN would have to unlock the same key, and trying all PINs against a copied file takes hours at most, so the strength is only apparent.
- **C. Sign-in on the server.** Central control. Nobody could sign in without internet, which the scope forbids.

How a person is found:

- **D. Choose a name, then type the PIN.** Two employees may have the same PIN without knowing it.
- **E. Type the PIN only.** One step less. The PIN must then be unique, so the message "already used" tells an employee that somebody else's PIN has just been found.

How the stored check value is made:

- **F. Argon2id**, first choice of the [OWASP guidance](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html) (19 MiB, two passes). In plain Dart from the package [cryptography](https://pub.dev/packages/cryptography) (Apache 2.0), or through a native library ([sodium](https://pub.dev/packages/sodium), which needs extra build tools on Windows).
- **G. PBKDF2**, with the 600,000 rounds that the same guidance asks for.

How a device proves itself to the server:

- **H. A long random token**, given once when the device joins. The server keeps only its fingerprint. Nothing to calculate, and it does not depend on the clock.
- **I. A key pair that signs every request.** The secret never travels. Signed requests normally carry a time, and shop clocks are wrong (0008); without a time, each exchange needs an extra round trip on a slow connection.

All options come from pub.dev, reported as available from Syria (0003), and need nothing at run time. All can be tested here without a window.

### Trial in throwaway code

| Tried | Seen |
|---|---|
| Argon2id in plain Dart, compiled, on this fast computer | 108 ms. The result for the test values of the [standard](https://www.rfc-editor.org/rfc/rfc9106) is the published one |
| PBKDF2, 600,000 rounds, same package | 4,900 ms |
| Trying every PIN against a stored value, worked out from the 108 ms on one core | 4 digits: 18 minutes. 6 digits: 30 hours. A faster program needs far less |
| Guessing at the screen for a full day, with the waits of point 5 | 104 attempts: 1% of all 4-digit PINs, 0.01% of all 6-digit PINs |

[NIST's guidance](https://pages.nist.gov/800-63-4/sp800-63b.html) for a PIN used on the device itself requires at least 4 digits, recommends 6, and allows 10 wrong attempts in a row.

## Decision

We will use A, D, F in plain Dart, and H: a person signs in on the device alone, and the device joins the shop once.

### The person

1. **Sign-in is local, always.** Choose a name, type the PIN. The check value (Argon2id, with its own random salt) is part of the employee's record and syncs like it, so an employee can sign in on every device of the shop, offline.
2. **PIN length: 4 digits for staff and 6 for the owner.** Easy PINs (1234, 0000, a repeated digit, a year) are refused. The shop can ask for longer ones.
3. The screen where a PIN is chosen says plainly not to use the PIN of a bank card or an e-wallet, because anyone who holds the shop's key can work a PIN out.
4. **The interface calls it «رمز الدخول»**, never only «رمز», because the customer's passcode is «رمز القفل».
5. **Wrong attempts.** After five in a row the name waits 30 seconds, then one minute, doubling up to 15 minutes. After ten in a row a staff PIN is stopped until someone with permission sets a new one; the owner's keeps the 15-minute wait, so that the shop is never locked out for good. The count is written before the PIN is checked, so closing the program does not reset it. Every stop goes to the audit log.
6. **Forgotten PIN.** Staff: someone with permission gives a temporary PIN, which must be changed at the first sign-in. Owner: the recovery password of 0006 sets a new one, offline.
7. **Automatic sign-out** after five minutes without a touch or a key, as a setting for each device from 1 to 60 minutes. It also counts while the application is in the background, using a clock that runs while the phone sleeps; [the ordinary one stops then](https://developer.android.com/reference/android/os/SystemClock). Starting the application always asks for the PIN.
8. **Work in progress survives.** An unissued invoice stays with the person who began it, on that device, and is there at the next sign-in. The next person does not see it.
9. A permission is checked on the device when the operation is made. The operation carries the person and the device.

### The device

10. **Joining needs a connection once.** Someone with permission asks for a joining code on a device that is already in the shop. The code is short, works once and for 15 minutes, and is shown as a QR code and as text. The new device sends it, and receives its token, its series letter (0008) and the shop's operations. It makes its own database key; no key travels.
11. The token is kept in the system key store beside the database key. The server keeps its fingerprint. It is sent in a header over HTTPS and is never written to a log.
12. **Removing a device** takes effect on the server at once: it gets nothing more. When that device next reaches the server it locks its screen, sends the operations it still holds, and then erases its database key, which makes its data unreadable for good. Those late operations are kept, and the owner sees them listed as coming from a removed device.
13. **The interface never calls an enrolled device just «جهاز»**, because in a phone shop that word means merchandise. It is «جهاز عمل», in the plural «أجهزة العمل».

## Consequences

- The PIN keeps an honest shop honest and the audit log truthful. It does not stop an expert who holds an unlocked phone: the data is protected by the key store and the phone's own lock. On Windows the key is tied to the Windows account, so everyone who shares that account shares that protection.
- A stolen phone that never goes online again is never erased. The removal screen has to say so, and the help text has to recommend a screen lock.
- An employee who is dismissed can still sign in on a device that has not synced since. The list of work devices shows the last sync of each one.
- Sales that only the lost device held are lost with it. This is why sync runs right after a save (0009).
- A cashier types the PIN many times a day. If five minutes annoys people they will raise it to 60, or share one name, and the audit log loses its value. The first pilot has to watch for it.
- Replaced check values stay in the operation log for ever. They are of use only to somebody who already holds the shop's key.
- Without option I, whoever copies a token can speak as that device. The copy is noticed as soon as both send operations, because the numbers collide (0009).
- A fingerprint reader instead of a PIN is not in the approved scope and is not built.
- Passed to D-12: whether a second and third device of a connected shop also need the recovery copy of the key. Passed to D-11: the first joining code of a shop, which comes from the owner of Mahalli.
- Not tried: joining, removing and erasing; the time of the PIN check on a cheap phone, estimated at one second or less; the sleeping clock on a real phone.

## Confirmation

Built with the walking skeleton and in steps 2 and 3 of M0:

- A test signs in with the network switched off, on a device that received the employee by sync.
- A test kills the program during a wrong attempt, and proves that the count remains and that the waits follow point 5.
- A test compares the Argon2id result with the published test values.
- A test moves the application to the background, moves the time forward, and finds it signed out with the unissued invoice intact.
- A test uses one joining code from two devices at the same moment, and exactly one joins. Another uses a code after 15 minutes.
- A test removes a device that still holds unsent sales, and proves that they arrive, that the device receives nothing, and that its database no longer opens.
- A search in `scripts/verify.mjs` fails when the token or a PIN is written to a log.
- The low-end phone gate of 0003 also measures the PIN check: one second at most.

## Revisit when

- The PIN check takes longer than one second on the reference phone. The native library comes first, then a smaller setting from the OWASP list.
- The pilot shop shares one name among several people.
- A shop asks for sign-in that does not depend on something typed.
