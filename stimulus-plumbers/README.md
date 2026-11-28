# @stimulus-plumbers/controllers

[![Version][npm_badge]][npm]
[![CI][ci_badge]][ci]
[![Coverage][coverage_badge]][coverage]

Accessible Stimulus controllers following WCAG 2.1+ standards.

For a plain-JS / non-Rails setup, see [docs/guide.md](docs/guide.md).

## Requirements

- Node.js >= 22
- `@hotwired/stimulus` ^2.0 or ^3.0 (peer dependency)

## Installation

```bash
npm install @stimulus-plumbers/controllers
```

## Setup

Register the controllers you need with your Stimulus application:

```javascript
import { Application } from '@hotwired/stimulus';
import {
  ComboboxController,
  ComboboxTurboController,
  ComboboxFetchController,
  InputCodeController,
  InputFormatterController,
  InputClearableController,
  InputRevealableController,
  ComboboxDateController,
  ComboboxTimeController,
  ComboboxDatetimeController,
  CalendarController,
  CalendarTurboController,
  ChecklistController,
  ModalController,
  ModalTurboController,
  PopoverController,
  PopoverFetchController,
  ProgressController,
  DismisserController,
  FlipperController,
  ClipboardController,
  PannerController,
  PasswordStrengthController,
  ReorderableController,
  TimelineController,
  VisibilityController,
} from '@stimulus-plumbers/controllers';

const application = Application.start();

application.register('combobox', ComboboxController);
application.register('combobox-turbo', ComboboxTurboController);
application.register('combobox-fetch', ComboboxFetchController);
application.register('input-code', InputCodeController);
application.register('input-formatter', InputFormatterController);
application.register('input-clearable', InputClearableController);
application.register('input-revealable', InputRevealableController);
application.register('combobox-date', ComboboxDateController);
application.register('combobox-time', ComboboxTimeController);
application.register('combobox-datetime', ComboboxDatetimeController);
application.register('calendar', CalendarController);
application.register('calendar-turbo', CalendarTurboController);
application.register('checklist', ChecklistController);
application.register('modal', ModalController);
application.register('modal-turbo', ModalTurboController);
application.register('popover', PopoverController);
application.register('popover-fetch', PopoverFetchController);
application.register('progress', ProgressController);
application.register('dismisser', DismisserController);
application.register('flipper', FlipperController);
application.register('clipboard', ClipboardController);
application.register('panner', PannerController);
application.register('password-strength', PasswordStrengthController);
application.register('reorderable', ReorderableController);
application.register('timeline', TimelineController);
application.register('visibility', VisibilityController);
```

## Controllers

| Controller          | Description                                                                                                                     | Docs                                                                       |
| ------------------- | ------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------- |
| `combobox`          | Listbox combobox: keyboard, active option, selection, and dismissal on a manual popover                                         | [docs/component/combobox.md](docs/component/combobox.md#combobox)          |
| `combobox-turbo`    | Remote results for `combobox` through a Turbo Frame                                                                             | [docs/component/combobox.md](docs/component/combobox.md#combobox-turbo)    |
| `combobox-fetch`    | Remote results for `combobox` through `fetch`, without Turbo                                                                    | [docs/component/combobox.md](docs/component/combobox.md#combobox-fetch)    |
| `input-code`        | Draws a code input's characters, caret, and selection in cells                                                                  | [docs/component/input-code.md](docs/component/input-code.md)               |
| `input-formatter`   | Formats and displays values                                                                                                     | [docs/component/input-formatter.md](docs/component/input-formatter.md)     |
| `input-clearable`   | Input with clear button                                                                                                         | [docs/component/input-clearable.md](docs/component/input-clearable.md)     |
| `input-revealable`  | Obscured input with reveal toggle                                                                                               | [docs/component/input-revealable.md](docs/component/input-revealable.md)   |
| `combobox-date`     | Read-only date input whose popover holds a `calendar`                                                                           | [docs/component/combobox.md](docs/component/combobox.md#combobox-date)     |
| `combobox-time`     | Read-only time input whose popover holds hour, minute, and AM/PM columns                                                        | [docs/component/combobox.md](docs/component/combobox.md#combobox-time)     |
| `combobox-datetime` | Read-only date-time input whose popover holds a calendar and the time columns                                                   | [docs/component/combobox.md](docs/component/combobox.md#combobox-datetime) |
| `calendar`          | Calendar grid — draws periods with `Intl` or enhances server markup; at most one Tab stop, grid keyboard, selection, navigation | [docs/component/calendar.md](docs/component/calendar.md#calendar)          |
| `calendar-turbo`    | Loads `calendar` periods through a Turbo Frame                                                                                  | [docs/component/calendar.md](docs/component/calendar.md#calendar-turbo)    |
| `checklist`         | Select-all checkbox for native checkbox items                                                                                   | [docs/component/checklist.md](docs/component/checklist.md)                 |
| `modal`             | Native `<dialog>` lifecycle adapter                                                                                             | [docs/component/modal.md](docs/component/modal.md)                         |
| `modal-turbo`       | Turbo Frame adapter for `modal`                                                                                                 | [docs/component/modal.md](docs/component/modal.md#turbo-modal)             |
| `popover`           | Native HTML Popover lifecycle adapter                                                                                           | [docs/component/popover.md](docs/component/popover.md)                     |
| `popover-fetch`     | Loads a popover region through `fetch` when the panel opens, without Turbo                                                      | [docs/component/popover.md](docs/component/popover.md#popover-fetch)       |
| `progress`          | Value-driven progress bar/segmented/ring/meter                                                                                  | [docs/component/progress.md](docs/component/progress.md)                   |
| `dismisser`         | Click-outside dismissal                                                                                                         | [docs/component/dismisser.md](docs/component/dismisser.md)                 |
| `flipper`           | Floating element positioning                                                                                                    | [docs/component/flipper.md](docs/component/flipper.md)                     |
| `clipboard`         | Copy-to-clipboard and paste interception                                                                                        | [docs/component/clipboard.md](docs/component/clipboard.md)                 |
| `panner`            | Keeps content element within viewport on resize                                                                                 | [docs/component/panner.md](docs/component/panner.md)                       |
| `password-strength` | Live password meter and requirements checklist                                                                                  | [docs/component/password-strength.md](docs/component/password-strength.md) |
| `reorderable`       | Drag (pointer) or keyboard (`Alt+Arrow`) reordering for a vertical list                                                         | [docs/component/reorderable.md](docs/component/reorderable.md)             |
| `timeline`          | Manages expandable timeline event items with keyboard navigation                                                                | [docs/component/timeline.md](docs/component/timeline.md)                   |
| `visibility`        | Show/hide a content element, kept within viewport, with click-outside dismissal                                                 | [docs/component/visibility.md](docs/component/visibility.md)               |

## Utilities

| Export                                                                                     | Description                                                                        | Docs                                                                   |
| ------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| `setExpanded`, `setHidden`, `announce`, `generateId`, `ensureId`, `connectTriggerToTarget` | ARIA state helpers                                                                 | [docs/utility/accessibility.md](docs/utility/accessibility.md)         |
| `getFocusableElements`, `focusFirst`                                                       | Focus management                                                                   | [docs/utility/accessibility.md](docs/utility/accessibility.md)         |
| `RovingTabIndex`, `ActiveDescendant`, `isActivationKey`, `isArrowKey`                      | Keyboard interaction                                                               | [docs/utility/accessibility.md](docs/utility/accessibility.md)         |
| `Requestor`                                                                                | Fetch wrapper with lifecycle events                                                | [docs/utility/requestor.md](docs/utility/requestor.md)                 |
| `fuzzyMatcher`                                                                             | Fuzzy subsequence matching                                                         | [docs/utility/matcher.md](docs/utility/matcher.md)                     |
| `Formatter`, `FORMATTER_TYPES`                                                             | Input formatter plumber (attach to a controller; used by `input-formatter`)        | [docs/plumber/formatter.md](docs/plumber/formatter.md)                 |
| `PasswordStrength`, `attachPasswordStrength`, `STRENGTH_TYPES`                             | Password strength scoring plumber                                                  | [docs/plumber/password_strength.md](docs/plumber/password_strength.md) |
| `Dialog`, `attachDialog`                                                                   | Native `<dialog>` lifecycle plumber                                                | [docs/plumber/dialog.md](docs/plumber/dialog.md)                       |
| `Popover`, `attachPopover`                                                                 | Native popover lifecycle plumber                                                   | [docs/plumber/popover.md](docs/plumber/popover.md)                     |
| `FragmentLoader`, `attachFragmentLoader`                                                   | Fetches HTML and swaps in the element with the target's id                         | [docs/plumber/fragment_loader.md](docs/plumber/fragment_loader.md)     |

## Method naming convention

Controllers follow a consistent naming pattern:

| Pattern      | Parameter | Role                                                                 | Example                                                                  |
| ------------ | --------- | -------------------------------------------------------------------- | ------------------------------------------------------------------------ |
| `x(value)`   | raw value | Programmatic API — pure logic, callable directly                     | `select('2026-09-15')`, `format('4242…')`, `setValue(40)`                |
| `onX(event)` | DOM event | Event adapter — extracts payload, calls programmatic API             | `onSelect(event)`, `onChange(event)`, `onPaste(event)`, `onInput(event)` |
| `past()`     | —         | Plumber callback — called by plumber after async operation completes | `shown()`, `dismissed()`, `flipped()`                                    |

Wire event adapters, or methods that take no arguments, via `data-action`; call programmatic APIs directly from other controllers or outlets.

## Extending controllers

A subclass that overrides `disconnect()` must call `super.disconnect()`, which disposes the controller's plumbers.

## Development

```bash
npm install

npm test              # run all tests (Vitest)
node --run test:ui       # Vitest UI
node --run test:coverage # coverage report
node --run lint          # ESLint
node --run format:write  # Prettier (write)
node --run build         # build dist/
```

## License

MIT © Ryan Chang

[npm_badge]: https://img.shields.io/npm/v/@stimulus-plumbers/controllers.svg
[npm]: https://www.npmjs.com/package/@stimulus-plumbers/controllers
[ci_badge]: https://github.com/ryancyq/stimulus-plumbers/actions/workflows/ci-stimulus.yml/badge.svg
[ci]: https://github.com/ryancyq/stimulus-plumbers/actions/workflows/ci-stimulus.yml
[coverage_badge]: https://codecov.io/gh/ryancyq/stimulus-plumbers/graph/badge.svg?token=Z77H6M5GER&flag=javascript
[coverage]: https://codecov.io/gh/ryancyq/stimulus-plumbers
