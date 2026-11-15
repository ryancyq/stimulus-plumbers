import { Controller } from '@hotwired/stimulus';
import { setHidden } from '../accessibility/aria';

export default class extends Controller {
  static targets = ['input', 'clear'];

  initialize() {
    this._onInput = this._setClearHidden.bind(this);
    this._onEscape = this._clearOnEscape.bind(this);
  }

  connect() {
    this._setClearHidden();
  }

  inputTargetConnected(input) {
    input.addEventListener('input', this._onInput);
    input.addEventListener('form:reset', this._onInput);
    input.addEventListener('keydown', this._onEscape);
  }

  inputTargetDisconnected(input) {
    input.removeEventListener('input', this._onInput);
    input.removeEventListener('form:reset', this._onInput);
    input.removeEventListener('keydown', this._onEscape);
  }

  clear() {
    if (!this.hasInputTarget) return;
    this.inputTarget.value = '';
    this._setClearHidden();
    this.inputTarget.focus();
    this.inputTarget.dispatchEvent(new Event('input', { bubbles: true }));
    this.inputTarget.dispatchEvent(new Event('change', { bubbles: true }));
  }

  _setClearHidden() {
    if (!this.hasInputTarget || !this.hasClearTarget) return;
    setHidden(this.clearTarget, this.inputTarget.value.length === 0);
  }

  _clearOnEscape(event) {
    if (event.key !== 'Escape') return;
    // An open combobox owns Escape.
    if (event.defaultPrevented || this.inputTarget.getAttribute('aria-expanded') === 'true') return;
    if (this.inputTarget.value === '') return;
    event.preventDefault();
    this.clear();
  }
}
