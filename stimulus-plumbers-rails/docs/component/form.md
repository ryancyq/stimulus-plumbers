# Form

`StimulusPlumbers::Form::Builder` extends Rails' `ActionView::Helpers::FormBuilder` with accessible, themed form fields.

## Setup

```ruby
# config/application.rb — use globally
config.action_view.default_form_builder = StimulusPlumbers::Form::Builder
```

```erb
<%# or per form %>
<%= form_with model: @user, builder: StimulusPlumbers::Form::Builder do |f| %>
  …
<% end %>
```

---

## Two-level API

| Level                                 | What it renders                                                   | When to use                                  |
| ------------------------------------- | ----------------------------------------------------------------- | -------------------------------------------- |
| **Level 1** — native helper overrides | Input element only (theme classes, no label/hint/error container) | When you control surrounding markup manually |
| **Level 2** — full-field helpers      | Label + input + hint + error, fully wired for accessibility       | Default choice                               |

---

## Level 1 — Native helpers

Standard Rails helpers are overridden to apply theme CSS classes. All native HTML options (`placeholder:`, `autocomplete:`, `class:`, `data:`, etc.) are forwarded.

```erb
<%= f.text_field     :name %>
<%= f.email_field    :email %>
<%= f.number_field   :age %>
<%= f.text_area      :bio %>
<%= f.file_field     :avatar %>
<%= f.date_field     :birthday %>
<%= f.time_field     :meeting_time %>
<%= f.select         :country, country_options %>
<%= f.collection_select :country, Country.all, :code, :name %>
<%= f.time_zone_select  :timezone %>
<%= f.weekday_select    :weekday %>
<%= f.search_field   :query %>
<%= f.range_field    :volume %>
<%= f.check_box      :agree %>
<%= f.radio_button   :plan, "basic" %>
```

Special options on native helpers:

| Helper           | Option             | Effect                                                             |
| ---------------- | ------------------ | ------------------------------------------------------------------ |
| `password_field` | `revealable: true` | Wraps input in an `input-revealable` controller                    |
| `search_field`   | `clearable: true`  | Wraps input in an `input-clearable` controller with a clear button |
| `range_field`    | —                  | Themed track and thumb; no controller wiring, readout, or fill     |

### f.submit

`f.submit` renders a themed `<button type="submit">` without a field container.

```erb
<%= f.submit "Save" %>
<%= f.submit "Save", icon_leading: "save" %>
<%= f.submit "Continue", icon_trailing: "arrow-right" %>
<%= f.submit "Save", icon_leading: "save", hide_label: true %>
```

| Option                             | Description                                                                                                                                                                      |
| ---------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `type:` / `variant:`               | Button theme type and variant.                                                                                                                                                   |
| `icon_leading:` / `icon_trailing:` | Decorative icon name placed before or after the submit text.                                                                                                                     |
| `hide_label: true`                 | Visually hides the button's own text span while keeping it available to screen readers. This differs from `Form::Field#hide_label`, which hides an associated `<label>` element. |

Submit buttons need an accessible name: pass non-blank text, or an `aria` label such as `aria: { label: "Save changes" }`.

---

## Level 2 — Full-field helpers

Three methods render a complete, accessible field:

| Method                                                                            | `as:` values                                                                                                                                                                                                      |
| --------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `f.field(attr, as:, **opts)`                                                      | `:text` `:email` `:number` `:url` `:tel` `:color` `:month` `:week` `:range` `:datetime_local` `:text_area` `:file` `:password` `:date` `:time` `:datetime` `:select` `:search` `:code` `:credit_card` `:progress` |
| `f.collection_field(attr, as:, collection:, value_method:, text_method:, **opts)` | `:collection_select` `:grouped_collection_select`                                                                                                                                                                 |
| `f.choice(attr, as:, **opts)`                                                     | `:radio` `:check_box`                                                                                                                                                                                             |

### Shared field options

| Option       | Type                                  | Default                   | Description                                                                          |
| ------------ | ------------------------------------- | ------------------------- | ------------------------------------------------------------------------------------ |
| `label`      | String                                | translated attribute name | Override label / legend text                                                         |
| `hint`       | String                                | `nil`                     | Hint text rendered below the field                                                   |
| `error`      | String / Array                        | `nil`                     | Override error message(s); suppresses `model.errors[attribute]`                      |
| `required`   | Boolean                               | `false`                   | Adds `required` + `aria-required="true"`; a combobox field gets only `aria-required` |
| `hide_label` | Boolean                               | `false`                   | Renders label visually hidden (screen-reader accessible)                             |
| `layout`     | `:stacked` / `:inline`                | `:stacked`                | Label above input vs beside it                                                       |
| `floating`   | `:filled` / `:outlined` / `:standard` | `nil`                     | Floating-label style (text-like inputs only; `nil` = standard label above)           |

Labels and legends default to the text `f.label` renders: `helpers.label.<object_name>.<attribute>`, then the model's `human_attribute_name` (`activerecord.attributes.*` / `activemodel.attributes.*`), then the humanized attribute name when the form has no model. In `fields_for`, the nested object supplies the name.

---

## f.field

```erb
<%= f.field :name,     as: :text %>
<%= f.field :email,    as: :email,    label: "E-mail", required: true %>
<%= f.field :bio,      as: :text_area, hint: "Tell us about yourself." %>
<%= f.field :avatar,   as: :file %>
<%= f.field :password, as: :password, revealable: true %>
<%= f.field :password, as: :password do |p| %>
  <% p.enforce min_length: 12, max_length: 64 %>
<% end %>
<%= f.field :verification_code, as: :code, length: 6 %>
<%= f.field :card_number, as: :credit_card %>
<%= f.field :email,    as: :email,    floating: :filled %>
<%= f.field :country,  as: :select,
      choices: [["Australia", "au"], ["Canada", "ca"], ["United States", "us"]],
      include_blank: "Select a country" %>
<%= f.field :tags,     as: :search,
      choices: ["ruby", "rails", "hotwire"], clearable: true %>
```

`f.field` can take a block when its renderer declares `&block`; that declaration opts the renderer into the block DSL. For example, the password renderer yields a `Password::Requirements` that accepts `enforce(**options)` and `rule(...)` configuration — see **Password** below. Strength renders a `password-strength` container holding the input, a native `<meter>`, a polite live level, a rules heading, and a rules list. The input references the rules list with `aria-describedby`. The meter, level, and rule states render the empty-password result, so rules an empty password already meets (such as `negate: true`) start as met.

`choices:` takes the standard Rails shape — an array of `[label, value]` pairs (or a flat array of strings).

**Floating label variants** — label starts inside the input, animates above on focus/fill. Compatible with text-like inputs only.

| `floating:` value | Style                                     |
| ----------------- | ----------------------------------------- |
| `:filled`         | Filled background, bottom border only     |
| `:outlined`       | Full border, label clips through on float |
| `:standard`       | Bottom border only, no background         |

**Date** (`as: :date`) — [`sp_combobox_date`](combobox.md#sp_combobox_date), labelled and described by the field; it takes the same options (`format:`, `open_on_focus:`, `calendar:`, `min:`, `max:`, `disabled_*:`). Use `f.date_field` for a plain `<input type="date">`.

**Time** (`as: :time`) — [`sp_combobox_time`](combobox.md#sp_combobox_time), labelled and described by the field; it takes the same options (`format:`, `min:`, `max:`, `step:`, `open_on_focus:`). Use `f.time_field` for a plain `<input type="time">`.

**Date and time** (`as: :datetime`) — [`sp_combobox_datetime`](combobox.md#sp_combobox_datetime), labelled and described by the field; it takes the same options (`format:`, `calendar:`, `min:`, `max:`, `disabled_*:`, `time:`, `open_on_focus:`). Use `f.datetime_local_field` for a plain `<input type="datetime-local">`.

The browser does not validate these read-only inputs: `required:` sets `aria-required` and a presence validator enforces it, and `min:`, `max:`, `step:`, `disabled_*:`, and `time:` limit the dates and times offered, so validate the value in the model.
The builder resolves a Proc, Symbol, or callable `min:`, `max:`, `step:`, `disabled_*:`, or `time:` against the form object, as validator options resolve against the record.

**Server enforcement.** Share one hash between the field and the model's `date_availability:`, `time_availability:`, or `datetime_availability:` validator so they cannot drift:

```ruby
class Booking < ApplicationRecord
  SLOTS = { min: -> { Date.current }, disabled_weekdays: [0, 6] }.freeze
  HOURS = { min: "09:00", max: "17:00", step: 15 }.freeze
  VISITS = { min: -> { Time.current }, disabled_weekdays: [0], time: HOURS }.freeze

  validates :starts_on, date_availability: SLOTS
  validates :starts_at, time_availability: HOURS
  validates :visit_at, datetime_availability: VISITS
end
```

```erb
<%= f.field :starts_on, as: :date, **Booking::SLOTS %>
<%= f.field :starts_at, as: :time, **Booking::HOURS %>
<%= f.field :visit_at, as: :datetime, **Booking::VISITS %>
```

| Error             | Message                         | When                                                                                                                                                                                                                                                                                                                   |
| ----------------- | ------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `:invalid`        | Rails' "is invalid"             | Not a date, a time, or a `YYYY-MM-DD`, `HH:MM`, or `YYYY-MM-DDTHH:MM` key                                                                                                                                                                                                                                              |
| `:too_early`      | "must be %{count} or later"     | Before `min`; for a date-time, before the first time offered from `min` on                                                                                                                                                                                                                                             |
| `:too_late`       | "must be %{count} or earlier"   | After `max`; for a time, after the last one on `step:`; for a date-time, after the last time offered up to `max`                                                                                                                                                                                                       |
| `:outside_window` | "must be from %{min} to %{max}" | Outside a `min`–`max` that wraps past midnight, or after its last time on `step:`                                                                                                                                                                                                                                      |
| `:unavailable`    | "is not available"              | A date `disabled_*:` excludes, a time outside `time:`, a date with no time left, any other date-time before its date's first time or after its last, a date-time before `min` or after `max` with no time offered up to the other bound or, without one, within 366 days, or any value when `min` and `max` offer none |
| `:step_mismatch`  | "must be %{before} or %{after}" | A time off `step:` or `time: { step: }`, naming the times on either side                                                                                                                                                                                                                                               |

A blank value passes; pair the validator with `presence:` to require one. A value that fails to cast to a date or time is `:invalid` when the model has `<attribute>_before_type_cast`, as Active Record does; otherwise it reads as blank. Times and date-times are read by their clock without seconds; dates as in [`sp_calendar`](calendar.md). `%{count}`, `%{min}`, `%{max}`, `%{before}`, and `%{after}` are `I18n.l` of the date, the time in `stimulus_plumbers.availability.time_format`, or both for a date-time's `%{count}`; a time error names only times the field offers. `time:` resolves as a whole. Unusable static options, or a static date or date-time `min` and `max` that offer nothing, raise `ArgumentError` when the model loads, and a Proc or Symbol that resolves to an unusable option raises when the model validates or the field renders; `message:`, `strict:`, `if:`, `unless:`, and `on:` work as in Rails. The shared hash suits `f.field as: :date`, `as: :time`, and `as: :datetime` only: `f.time_field` reads `step` in seconds.

**Select** (`as: :select`) — select-only combobox ([`sp_combobox_dropdown`](combobox.md#sp_combobox_dropdown)) backed by `combobox`.

| Option          | Values         | Default | Description                                                   |
| --------------- | -------------- | ------- | ------------------------------------------------------------- |
| `choices`       | Array          | `[]`    | `[label, value]` pairs                                        |
| `include_blank` | Boolean/String | `nil`   | Prepends a blank option; String overrides its label           |
| `prompt`        | Boolean/String | `nil`   | Prepends a disabled placeholder option                        |
| `selected`      | Value          | `nil`   | Pre-selected value; defaults to the attribute's current value |

Use `f.select` for a native `<select>`.

**Search** (`as: :search`) — editable combobox ([`sp_combobox_typeahead`](combobox.md#sp_combobox_typeahead)) backed by `combobox`.

| Option         | Values                       | Default     | Description                               |
| -------------- | ---------------------------- | ----------- | ----------------------------------------- |
| `choices`      | Array                        | `[]`        | Options to choose from                    |
| `value_policy` | `:freeform` \| `:restricted` | `:freeform` | `:freeform` submits the typed text        |
| `clearable`    | Boolean                      | `false`     | Adds a clear button that resets the input |

`match:`, `min_length:`, `source:`, and `param:` pass through to [`sp_combobox_typeahead`](combobox.md#sp_combobox_typeahead).
Use `f.search_field` for a native `<input type="search">`.

**Password** (`as: :password`) — reveal-toggle container backed by `input-revealable`.

| Option         | Values                   | Default              | Description                                      |
| -------------- | ------------------------ | -------------------- | ------------------------------------------------ |
| `revealable`   | Boolean                  | `false`              | Adds a show/hide toggle button on the input      |
| `autocomplete` | String                   | `"current-password"` | Native autocomplete value                        |
| `requirements` | `Password::Requirements` | `nil`                | Prebuilt rule set that drives the strength meter |

Use `f.password_field` for a plain `<input type="password">` (also accepts `revealable:`).

**Strength rules.** Declare rules inline with a block, or pass a shared `requirements:` object. `enforce(min_length:, max_length:, uppercase:/lowercase:/digit:/symbol:)` enables built-ins — a character-class option takes `true` (≥1), an Integer (≥N), or a Range (`N..M` occurrences); the length rule requires **both** `min_length` and `max_length`. `rule(key, label, pattern:, min:, max:, negate:)` adds a custom rule (`negate: true` forbids matches).

```erb
<%= f.field :password, as: :password do |p| %>
  <% p.enforce min_length: 12, max_length: 64, digit: true %>
  <% p.rule :no_spaces, "No spaces", pattern: /\s/, negate: true %>
<% end %>
```

**Server enforcement.** Build one `Password::Requirements` and share it between the form meter and the model validator so they cannot drift:

```ruby
PASSWORD_RULES = StimulusPlumbers::Password::Requirements.build do |r|
  r.enforce(min_length: 12, max_length: 64, digit: true)
end

# model — PasswordStrengthValidator; valid? iff every enabled rule passes
validates :password, password_strength: { with: PASSWORD_RULES }
```

```erb
<%= f.field :password, as: :password, requirements: PASSWORD_RULES %>
```

The validator also accepts inline options (`password_strength: { min_length: 12, max_length: 64, digit: true }`) and a custom `message:`. For the rule-descriptor wire contract and meter behaviour, see the [JS controller doc](../../../stimulus-plumbers/docs/component/password-strength.md).

**Code** (`as: :code`) — character-cell entry backed by `input-formatter` and the `character-cells` plumber. The native input remains the accessible control; cells are decorative.

| Option         | Values                                   | Default                | Description                                              |
| -------------- | ---------------------------------------- | ---------------------- | -------------------------------------------------------- |
| `length`       | positive Integer                         | required               | Number of cells and input maximum length                 |
| `charset`      | `:digits` / `:letters` / `:alphanumeric` | `:digits`              | Allowed code characters                                  |
| `groups`       | Array of positive Integers               | `[]`                   | Visual cell groups; must add up to `length`              |
| `separator`    | String / `nil`                           | `nil`                  | Character between groups; `nil` shows the break as a gap |
| `autocomplete` | String                                   | `"one-time-code"`      | Native autocomplete value                                |
| `inputmode`    | String                                   | `"numeric"` for digits | Native input mode                                        |

**Credit card** (`as: :credit_card`) — grouped card-number entry backed by `input-formatter` and the `character-cells` plumber (grouped mode). Renders one cell per group; `maxlength` is their sum plus one space per group break.

| Option         | Values                     | Default        | Description                                                                     |
| -------------- | -------------------------- | -------------- | ------------------------------------------------------------------------------- |
| `groups`       | Array of positive Integers | `[4, 4, 4, 4]` | Cell groups — one cell per group; the input value is spaced at each group break |
| `separator`    | String / `nil`             | `nil`          | Character between cells; `nil` renders none                                     |
| `autocomplete` | String                     | `"cc-number"`  | Native autocomplete value                                                       |
| `inputmode`    | String                     | `"numeric"`    | Native input mode                                                               |

Character-cell fields do not support `floating:` labels.

**Range** (`as: :range`) — native `<input type="range">` styled as a progress track with a thumb. Unlike the progress field it is a real control, so it keeps an ordinary `<label for>`.

| Option          | Values                               | Default     | Description                          |
| --------------- | ------------------------------------ | ----------- | ------------------------------------ |
| `format:`       | `:percent` / `:value` / `:value_max` | `nil`       | Adds a live readout beside the track |
| `min:` / `max:` | Number                               | `0` / `100` | Range bounds                         |

```erb
<%= f.field :volume, as: :range, format: :percent %>
```

The controller writes no `aria-*` — a native range already exposes its own slider semantics, and the readout is `aria-hidden` so the value isn't announced twice. The fill percentage is server-rendered onto the input, so it is correct before the controller connects.

Cross-browser caveat: WebKit has no filled-track pseudo-element, so the fill is a gradient driven by `--sp-progress-percent`; Firefox uses its native `::-moz-range-progress`. Use `f.range_field` for the same themed slider without the controller wiring, readout, or server-rendered fill.

**Progress** (`as: :progress`) — read-only indicator for a model attribute, rendered by [`sp_progress_bar`](progress.md#sp_progress_bar). It submits nothing and is never invalid.

| Option          | Values                               | Default     | Description                                                                                         |
| --------------- | ------------------------------------ | ----------- | --------------------------------------------------------------------------------------------------- |
| `format:`       | `:percent` / `:value` / `:value_max` | `nil`       | On-screen readout of the value                                                                      |
| `readout:`      | `:inside` / `:outside`               | `:inside`   | Readout placement — see [`sp_progress_bar`](progress.md#sp_progress_bar)                            |
| `segments:`     | positive Integer                     | `nil`       | Renders segmented instead of a single bar; excludes `format:`. Anything else raises `ArgumentError` |
| `min:` / `max:` | Number                               | `0` / `100` | Range bounds                                                                                        |

```erb
<%= f.field :completion, as: :progress, format: :percent %>
<%= f.field :profile_strength, as: :progress, segments: 5, max: 5 %>
```

Its label renders as a `<span>`, not a `<label>`, and names the bar via `aria-labelledby`. `<label for>` is only valid against a labelable element (`button`, `input`, `meter`, `output`, `progress`, `select`, `textarea`), and a `div[role="progressbar"]` is none of those — a `for=` pointing at it would silently leave the bar unnamed. For the same reason it takes no `required` or `aria-invalid`; `hint:` and `error:` still describe it via `aria-describedby`.

---

## f.collection_field

```erb
<%= f.collection_field :country, as: :collection_select,
      collection: Country.all, value_method: :code, text_method: :name %>

<%= f.collection_field :country, as: :grouped_collection_select,
      collection:         Continent.all,
      value_method:       :code,
      text_method:        :name,
      group_method:       :countries,
      group_label_method: :name %>
```

Groups render as `role="group"` labelled by their heading through `aria-labelledby`. Use native `f.collection_select` / `f.grouped_collection_select` to skip the field container.

---

## f.choice

Renders a `<fieldset>` / `<legend>` for accessible grouping, or a single checkbox with an explicit label.

```erb
<%# Single checkbox %>
<%= f.choice :agree, as: :check_box, required: true, hint: "You must accept the terms." %>

<%# Radio group %>
<%= f.choice :plan, as: :radio,
      collection: Plan.all, value_method: :id, text_method: :name %>

<%# Checkbox group %>
<%= f.choice :roles, as: :check_box,
      collection: Role.all, value_method: :id, text_method: :name %>
```

**Collection-only options:**

| Option    | Values                                                              | Default    | Description                           |
| --------- | ------------------------------------------------------------------- | ---------- | ------------------------------------- |
| `type`    | `:default` \| `:button` \| `:card`                                  | `:default` | Input/label presentation style        |
| `variant` | `:default` \| `:success` \| `:destructive` \| `:warning` \| `:info` | `:default` | Accent color for selected state       |
| `layout`  | `:stacked` \| `:inline`                                             | `:inline`  | Stack cards vertically or wrap inline |

**Card / button behaviour:**

- **Checkbox card** — input visible on the right; the card border highlights when checked
- **Radio card** — input visually hidden; the whole card is the clickable target and highlights when selected
- **Radio button** — input visually hidden; renders as an inline pill that highlights when selected

---

## Rendered HTML Structure

### Full field (Level 2)

```html
<div>
  <label for="user_email" id="user_email_label">E-mail</label>
  <input
    id="user_email"
    type="email"
    aria-describedby="user_email_hint user_email_error"
    aria-invalid="true"
    required
    aria-required="true"
  />
  <p id="user_email_hint">We'll never share your email.</p>
  <p id="user_email_error" role="alert">can't be blank</p>
</div>
```

### Floating label field

```html
<div>
  <div>
    <input id="user_email" placeholder=" " />
    <label for="user_email" id="user_email_label">Email</label>
  </div>
</div>
```

### Choice fieldset

```html
<fieldset aria-describedby="user_plan_hint">
  <legend>Plan <span aria-hidden="true">*</span></legend>
  <div>
    <p id="user_plan_hint">Choose the plan that fits your needs.</p>
    <label
      ><input type="radio" name="user[plan]" value="1" aria-required="true" />
      Basic</label
    >
    <label
      ><input type="radio" name="user[plan]" value="2" aria-required="true" />
      Pro</label
    >
  </div>
</fieldset>
```

---

## ARIA

Every full-field helper automatically:

- Links `<label for="…">` to the input `id` (or `<fieldset>` / `<legend>` for collections)
- Adds `aria-describedby` pointing to hint and/or error elements when present
- Sets `aria-invalid="true"` when the model has errors for the attribute
- Renders errors as `<p role="alert">` for screen reader announcement
- Adds `required` + `aria-required="true"` when `required: true`; collection fields set `aria-required="true"` on each individual input (not the `<fieldset>`)
- Renders a required mark (`*`, `aria-hidden="true"`) in the `<label>` or `<legend>`
