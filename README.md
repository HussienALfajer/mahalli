# Mahalli (محلّي)

A management system for small and medium mobile phone shops in Syria: device stock by IMEI, used devices and trade-in, repair, top-up, sales, debts, cash boxes in two currencies, staff control and reports. It works offline, speaks the trade's Arabic, and runs on Android and Windows with a sync server the shop's data does not depend on.

**State:** project definition complete; the walking skeleton is built: one Flutter client for Android and Windows, a Dart sync server, and encrypted SQLite databases, with one trial record and no product feature yet. The current position is in [docs/progress/STATUS.md](docs/progress/STATUS.md).

## How this repository is worked on

The project is built through [Claude Code](https://code.claude.com/docs), mostly with Claude Opus 5.6. The repository is arranged so that a session can start with no memory of earlier ones:

- [CLAUDE.md](CLAUDE.md) is loaded into every session: the commands, the rules that the code cannot tell you, and a map of the documents.
- [.claude/](.claude/) holds the enforced rules (deny rules and two hooks in `settings.json`), topic rules, three procedures (`/start-session`, `/write-spec`, `/close-slice`) and a reviewer subagent.
- [docs/](docs/) holds the product definition, the decisions, the roadmap, the slice specs and the delivery state.

Requirements: Git, Node.js 20 or later, and the Flutter version pinned in `.fvmrc` (`fvm install`). Building for Windows needs Visual Studio with C++, building for Android needs the Android SDK. Every pull request runs the same check on GitHub, on Windows and on Linux.

```sh
node scripts/setup.mjs             # once after cloning: the stored SQLite libraries and the packages
node scripts/verify.mjs            # the repository check: documents, source rules, analysis, tests, builds
node scripts/e2e.mjs               # the journey on Windows, an Android emulator and a real server
node scripts/catalogue.mjs stats   # features by module, phase and status
```

## Documents

| Read | To learn |
|---|---|
| [docs/product/brief.md](docs/product/brief.md) | What the product is, who it is for, and its principles |
| [docs/product/modules.md](docs/product/modules.md) | The 18 modules and 179 features, with a file per module |
| [docs/product/constraints.md](docs/product/constraints.md) | Nine facts about Syria that constrain the design |
| [docs/product/open-questions.md](docs/product/open-questions.md) | What is not confirmed yet, and the assumption used meanwhile |
| [docs/product/competitors.md](docs/product/competitors.md) | The competitors and the ten gaps they leave |
| [docs/roadmap/roadmap.md](docs/roadmap/roadmap.md) | The three releases and the build order of the first |
| [docs/architecture/drivers.md](docs/architecture/drivers.md) | Quality attributes and the engineering invariants |
| [docs/decisions/README.md](docs/decisions/README.md) | Decisions made, and the technology decisions still to make |
| [docs/specs/README.md](docs/specs/README.md) | How a slice is specified, built and closed |
| [GLOSSARY.md](GLOSSARY.md) | The vocabulary, English and Arabic |
| [docs/research/README.md](docs/research/README.md) | The Arabic research reports behind all of the above |

## Working language

Documents and code are in English; the product's interface is Arabic; the owner and Claude Code talk in Arabic. The reasons are in [decision 0001](docs/decisions/0001-documentation-and-delivery-method.md).
