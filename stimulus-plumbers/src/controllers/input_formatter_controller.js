import { Controller } from '@hotwired/stimulus';
import { attachFormatter, attachCharacterCells } from '../plumbers';

export default class extends Controller {
  static targets = ['input', 'cell'];
  static values = {
    format: { type: String, default: 'plain' },
    options: { type: Object, default: {} },
    groups: { type: Array, default: [] },
  };

  connect() {
    attachFormatter(this, { type: this.formatValue, options: this.formatterOptions });
    this.attachCells();
    this.primeFilledState();
    this.format(this.readValue());
  }

  formatValueChanged() {
    if (!this.formatter) return;
    attachFormatter(this, { type: this.formatValue, options: this.formatterOptions });
    this.attachCells();
    this.primeFilledState();
    this.format(this.readValue());
  }

  optionsValueChanged() {
    if (!this.formatter) return;
    attachFormatter(this, { type: this.formatValue, options: this.formatterOptions });
    this.attachCells();
    this.primeFilledState();
    this.format(this.readValue());
  }

  groupsValueChanged() {
    if (!this.formatter) return;
    attachFormatter(this, { type: this.formatValue, options: this.formatterOptions });
    this.attachCells();
    this.format(this.readValue());
  }

  onChange(event) {
    this.format(event?.detail?.value ?? '');
  }

  // Fires for cells already in the DOM before connect() too, but this.formatter is unset
  // at that point — connect()'s own attachCells() call handles the initial batch, so this
  // only re-attaches for cells added afterward (e.g. Turbo Stream/morph).
  cellTargetConnected() {
    if (!this.formatter) return;
    this.attachCells();
    this.drawCells(this.formatter.normalize(this.readValue()));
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

  get formatterOptions() {
    return this.groupsValue.length > 0 ? { ...this.optionsValue, groups: this.groupsValue } : this.optionsValue;
  }

  attachCells() {
    if (!this.hasCellTarget) return;
    const hints = this.formatter.cells();
    if (!hints) {
      this.detachCells();
      return;
    }
    const hasGroupsOverride = this.groupsValue.length > 0;
    attachCharacterCells(this, {
      groups: hasGroupsOverride ? this.groupsValue : (hints.groups ?? []),
      length: hasGroupsOverride ? 0 : (hints.length ?? 0),
    });
  }

  detachCells() {
    if (!this.hasCellTarget) return;
    this.cellTargets.forEach((cell) => {
      cell.textContent = '';
      cell.removeAttribute('data-filled');
      cell.removeAttribute('data-caret');
    });
    delete this.characterCells;
  }

  onInput() {
    const origin = this._editOrigin;
    this._editOrigin = null;
    const [value, kept] = (origin && this._separatorDeletion(origin)) || [this.readValue(), this._keptBeforeCaret()];
    this.format(value);
    if (kept !== null && document.activeElement === this.inputTarget) this._placeCaret(kept);
  }

  onBeforeinput(event) {
    const selection = this._selection();
    this._editOrigin = selection && { ...selection, inputType: event.inputType };
  }

  // Reformats without dispatching `filled`.
  onFormReset() {
    this.primeFilledState();
    this.format(this.readValue());
  }

  onFocus() {
    this.drawCells(this.formatter?.normalize(this.readValue()) ?? '');
  }

  onBlur() {
    this.drawCells(this.formatter?.normalize(this.readValue()) ?? '');
  }

  drawCells(value) {
    if (!this.hasCellTarget) return;
    const focused = this.hasInputTarget && document.activeElement === this.inputTarget;
    this.characterCells?.draw(value, { focused });
  }

  readValue() {
    if (!this.hasInputTarget) return '';
    return this.inputTarget instanceof HTMLInputElement ? this.inputTarget.value : this.inputTarget.textContent;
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

  _writeFormatted(raw) {
    if (!this.formatter) return;

    const value = this.formatter.normalize(raw);
    const formatted = this.formatter.format(value);

    if (this.hasInputTarget) {
      if (this.inputTarget instanceof HTMLInputElement) {
        this.inputTarget.value = formatted;
      } else {
        this.inputTarget.textContent = formatted;
      }
    }

    this.dispatch('formatted', { detail: { value: formatted } });
    this.drawCells(value);

    const full = this.isFull(value);
    if (full && !this.wasFull) {
      this.dispatch('filled', { detail: { value } });
    }
    this.wasFull = full;
  }

  /** Whether value has reached the formatter's configured cell length and is valid.
   *  Prefers the attached CharacterCells' active() count — which already resolves
   *  groups/cell-count/override precedence (see attachCells()) — over the formatter's
   *  raw hint, since some hints (e.g. creditCard) have no fixed length of their own. */
  isFull(value) {
    const expected = this.characterCells?.active() ?? this.formatter?.cells()?.length ?? 0;
    return expected > 0 && value.length === expected && this.formatter.validate(value);
  }

  /** Records the current filled state without dispatching, so system-driven (re)draws
   *  — connect with a prefilled value, format/options changes — never fire `filled` on
   *  their own; only a subsequent user-driven transition into "full" does. */
  primeFilledState() {
    this.wasFull = this.isFull(this.formatter.normalize(this.readValue()));
  }
}
