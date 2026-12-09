import { Controller } from '@hotwired/stimulus';
import { attachFormatter } from '../plumbers';

export default class extends Controller {
  static targets = ['input'];
  static values = {
    format: { type: String, default: 'plain' },
    options: { type: Object, default: {} },
  };

  connect() {
    attachFormatter(this, { type: this.formatValue, options: this.optionsValue });
    this.primeFilledState();
    this.format(this.readValue());
  }

  formatValueChanged() {
    if (!this.formatter) return;
    attachFormatter(this, { type: this.formatValue, options: this.optionsValue });
    this.primeFilledState();
    this.format(this.readValue());
  }

  optionsValueChanged() {
    if (!this.formatter) return;
    attachFormatter(this, { type: this.formatValue, options: this.optionsValue });
    this.primeFilledState();
    this.format(this.readValue());
  }

  onChange(event) {
    this.format(event?.detail?.value ?? '');
  }

  format(value) {
    if (!this.formatter) return;
    this._writeFormatted(value);
  }

  onPaste(event) {
    const raw = event.detail?.text ?? '';
    if (!this.formatter || !raw) return;
    const value = this.formatter.normalize(raw);
    if (!this.formatter.validate(value)) return;
    event.preventDefault();
    this.format(value);
  }

  onInput(event) {
    if (!this.formatter || event?.isComposing) return;
    this._applyEdit();
  }

  onBeforeinput(event) {
    if (event.isComposing) return;
    const selection = this._selection();
    this._editOrigin = selection && { ...selection, inputType: event.inputType };
  }

  onCompositionstart() {
    this._editOrigin = this._selection();
  }

  onCompositionend() {
    if (!this.formatter) return;
    if (this.readValue() === this._editOrigin?.raw) {
      this._editOrigin = null;
      return;
    }
    this._applyEdit();
    // The input events during the composition carried the composed text, not this value.
    if (this.hasInputTarget) this.inputTarget.dispatchEvent(new Event('input', { bubbles: true }));
  }

  // Reformats without dispatching `filled`.
  onFormReset() {
    this.primeFilledState();
    this.format(this.readValue());
  }

  readValue() {
    if (!this.hasInputTarget) return '';
    return this.inputTarget instanceof HTMLInputElement ? this.inputTarget.value : this.inputTarget.textContent;
  }

  // At the cap, inserted characters replace the ones after the caret; a deletion of only a separator
  // deletes the kept character beyond it.
  _applyEdit() {
    const origin = this._editOrigin;
    this._editOrigin = null;
    const edited = origin && (this._capReplacement(origin) || this._separatorDeletion(origin));
    const [value, kept] = edited || [this.readValue(), this._keptBeforeCaret()];
    const focused = this.hasInputTarget && document.activeElement === this.inputTarget;
    this._writeFormatted(value, focused ? kept : null);
  }

  // Only for text inserted at the recorded caret; anything else reformats as is.
  _capReplacement({ raw, start, end }) {
    const after = this.readValue();
    if (
      start !== end ||
      after.length <= raw.length ||
      !after.startsWith(raw.slice(0, start)) ||
      !after.endsWith(raw.slice(end))
    ) {
      return null;
    }
    const value = this.formatter.normalize(raw);
    const added = this.formatter.normalize(after.slice(start, start + after.length - raw.length));
    if (added === '' || this.formatter.normalize(value + added) !== value) return null;

    const kept = this.formatter.normalize(raw.slice(0, start)).length;
    if (kept >= value.length) return [value, value.length];
    return [value.slice(0, kept) + added + value.slice(kept + added.length), kept + added.length];
  }

  // A deletion that removed only characters normalize drops, such as a separator, removes the
  // kept character beyond them instead.
  _separatorDeletion({ raw, start, end, inputType = '' }) {
    const forward = /^delete.*Forward$/.test(inputType);
    const backward = /^delete.*Backward$/.test(inputType);
    const after = this.readValue();
    const value = this.formatter.normalize(raw);
    const prefix = this.formatter.normalize(raw.slice(0, start));
    if (!(forward || backward) || start !== end || after.length >= raw.length) return null;
    if (this.formatter.normalize(after) !== value || !value.startsWith(prefix)) return null;

    const removed = raw.length - after.length;
    const kept = prefix.length;
    if (forward && after === raw.slice(0, start) + raw.slice(start + removed)) {
      return [value.slice(0, kept) + value.slice(kept + 1), kept];
    }
    if (backward && kept > 0 && after === raw.slice(0, start - removed) + raw.slice(start)) {
      return [value.slice(0, kept - 1) + value.slice(kept), kept - 1];
    }
    return null;
  }

  // The input's value and selection, or null while it has no caret.
  _selection() {
    if (!this.hasInputTarget || !(this.inputTarget instanceof HTMLInputElement)) return null;
    const { value, selectionStart, selectionEnd } = this.inputTarget;
    return selectionStart === null ? null : { raw: value, start: selectionStart, end: selectionEnd };
  }

  // The characters normalize keeps before the caret, or null while the input has no caret.
  _keptBeforeCaret() {
    if (!this.formatter || !this.hasInputTarget || document.activeElement !== this.inputTarget) return null;
    if (!(this.inputTarget instanceof HTMLInputElement)) return null;
    const { selectionStart, value } = this.inputTarget;
    return selectionStart === null ? null : this.formatter.normalize(value.slice(0, selectionStart)).length;
  }

  // Moves the caret to just after the `kept`-th kept character.
  _placeCaret(kept) {
    const { value } = this.inputTarget;
    let offset = 0;
    while (offset < value.length && this.formatter.normalize(value.slice(0, offset)).length < kept) offset += 1;
    this.inputTarget.setSelectionRange(offset, offset);
  }

  // A `kept` count puts the caret after that many kept characters before `formatted` dispatches.
  _writeFormatted(raw, kept = null) {
    if (!this.formatter) return;

    const value = this.formatter.normalize(raw);
    const formatted = this.formatter.format(value);

    if (this.hasInputTarget) {
      if (this.inputTarget instanceof HTMLInputElement) {
        this.inputTarget.value = formatted;
        if (kept !== null) this._placeCaret(kept);
      } else {
        this.inputTarget.textContent = formatted;
      }
    }

    this.dispatch('formatted', { detail: { value: formatted } });

    const full = this.isFull(value);
    if (full && !this.wasFull) {
      this.dispatch('filled', { detail: { value } });
    }
    this.wasFull = full;
  }

  isFull(value) {
    const length = this.formatter.filledLength(value);
    return length > 0 && value.length === length && this.formatter.validate(value);
  }

  /** Records the current filled state without dispatching, so system-driven (re)draws
   *  — connect with a prefilled value, format/options changes — never fire `filled` on
   *  their own; only a subsequent user-driven transition into "full" does. */
  primeFilledState() {
    this.wasFull = this.isFull(this.formatter.normalize(this.readValue()));
  }
}
