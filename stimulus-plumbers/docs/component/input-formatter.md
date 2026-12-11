# input-formatter

Formats values written to an input element. Handles structured display formatting for credit cards, phone numbers, currencies, dates, times, and date-times.

> [`combobox-date`](combobox.md#combobox-date), [`combobox-time`](combobox.md#combobox-time), and [`combobox-datetime`](combobox.md#combobox-datetime) wire `onChange` to their `changed` events.

## Targets

| Target  | Element                  | Description                                                               |
| ------- | ------------------------ | ------------------------------------------------------------------------- |
| `input` | `<input>` or any element | Write destination — sets `.value` for `<input>`, `.textContent` otherwise |

## Values

| Value     | Type   | Default   | Description                                                          |
| --------- | ------ | --------- | -------------------------------------------------------------------- |
| `format`  | String | `"plain"` | Formatter type — see [Formatters](#formatters) for valid identifiers |
| `options` | Object | `{}`      | Formatter-specific options (e.g. `{ locale: "en-US" }` for currency) |

## Methods

| Method                 | Wired via                                                                     | Description                                                                                                                                                                                                                                                                                                                                                    |
| ---------------------- | ----------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `format(value)`        | —                                                                             | Programmatic API — normalises, formats, writes to `input` target, dispatches `formatted`                                                                                                                                                                                                                                                                       |
| `onChange(event)`      | `combobox-date:changed`, `combobox-time:changed`, `combobox-datetime:changed` | Event adapter — extracts `event.detail.value`, calls `format(value)`                                                                                                                                                                                                                                                                                           |
| `onPaste(event)`       | `clipboard:pasted`                                                            | Event adapter — normalises and validates pasted text; when valid, calls `format(value)` and cancels the event so the native paste is skipped                                                                                                                                                                                                                   |
| `onInput(event)`       | `input` DOM event                                                             | Event adapter — re-formats from the input's current value, unless an input method is composing; the caret stays after the same kept characters; with `beforeinput` wired, when the value was at the formatter's cap, characters inserted at the caret replace the ones after it; a deletion that removed only a separator removes the kept character beyond it |
| `onBeforeinput(event)` | `beforeinput` DOM event                                                       | Event adapter — records the value, selection, and input type an edit starts from, unless an input method is composing                                                                                                                                                                                                                                          |
| `onCompositionstart()` | `compositionstart` DOM event                                                  | Event adapter — records the value and selection a composition starts from                                                                                                                                                                                                                                                                                      |
| `onCompositionend()`   | `compositionend` DOM event                                                    | Event adapter — re-formats the composed value as `onInput` does and dispatches `input`, unless the composition changed nothing                                                                                                                                                                                                                                 |
| `onFormReset()`        | `form:reset` on the input                                                     | Re-formats the restored value without dispatching `filled`                                                                                                                                                                                                                                                                                                     |

## Dispatches

| Event                       | Detail      | When                                                                                                                                                                         |
| --------------------------- | ----------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `input-formatter:formatted` | `{ value }` | After every write to the `input` target                                                                                                                                      |
| `input-formatter:filled`    | `{ value }` | When a valid value reaches the formatter's `filledLength` — auto-submit hook. Fires once per fill, on the transition into "full"; not on connect with an already-full value. |

## Formatters

`format` names a [built-in formatter](../plumber/formatter.md#built-in-types) or one added with [`Formatter.register`](../plumber/formatter.md#custom-formatters); the formatter doc says what each does. `options` takes:

| `format`       | `options` keys                                                  |
| -------------- | --------------------------------------------------------------- |
| `"plain"`      | —                                                               |
| `"creditCard"` | `groups`, `separator`                                           |
| `"phone"`      | —                                                               |
| `"currency"`   | `locale`, `currency`, `fractionDigits`                          |
| `"date"`       | `locale`, `timeZone`, `year`, `month`, `day`                    |
| `"time"`       | `locale` and Intl options such as `hourCycle` or `timeStyle`    |
| `"datetime"`   | `locale` and Intl options such as `dateStyle` or `timeStyle`    |
| `"code"`       | `charset` (`"digits"`, `"letters"`, `"alphanumeric"`), `length` |

## Examples

### Credit card formatting

```html
<input
  type="text"
  autocomplete="cc-number"
  inputmode="numeric"
  data-controller="input-formatter"
  data-input-formatter-target="input"
  data-input-formatter-format-value="creditCard"
  data-input-formatter-options-value='{"separator":"-"}'
  data-action="input->input-formatter#onInput beforeinput->input-formatter#onBeforeinput compositionstart->input-formatter#onCompositionstart compositionend->input-formatter#onCompositionend form:reset->input-formatter#onFormReset"
/>
```

### One-time code entry

See [input-code](input-code.md), which draws the code in cells.
