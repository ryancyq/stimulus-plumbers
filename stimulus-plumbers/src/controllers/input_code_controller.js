import { Controller } from '@hotwired/stimulus';
import { setAriaHidden } from '../accessibility/aria';

export default class extends Controller {
  static targets = ['input', 'cell'];

  connect() {
    this.draw();
  }

  cellTargetConnected(cell) {
    setAriaHidden(cell, true);
    this.draw();
  }

  // Puts the caret before the cell nearest the pointer.
  onClick(event) {
    const { selectionStart, selectionEnd, value } = this.inputTarget;
    if (selectionStart !== selectionEnd || !this._isOverInput(event)) return;
    const offset = Math.min(this._caretOffset(event.clientX, event.clientY), value.length);
    this.inputTarget.setSelectionRange(offset, offset);
    this.draw();
  }

  // A label click also reaches the input, with the pointer over the label.
  _isOverInput({ clientX, clientY }) {
    const { left, right, top, bottom } = this.inputTarget.getBoundingClientRect();
    return clientX >= left && clientX <= right && clientY >= top && clientY <= bottom;
  }

  // The index of the cell nearest (x, y); past the last cell's trailing edge, the cell count.
  _caretOffset(x, y) {
    const rects = this.cellTargets.map((cell) => cell.getBoundingClientRect());
    const distances = rects.map(({ left, right, top, bottom }) =>
      Math.hypot(Math.max(left - x, 0, x - right), Math.max(top - y, 0, y - bottom))
    );
    const nearest = distances.indexOf(Math.min(...distances));
    const last = rects[rects.length - 1];
    if (nearest !== rects.length - 1) return nearest;
    const rightToLeft = getComputedStyle(this.cellTargets[nearest]).direction === 'rtl';
    return (rightToLeft ? x < last.left : x > last.right) ? rects.length : nearest;
  }

  draw() {
    if (!this.hasInputTarget) return;
    const { value, selectionStart, selectionEnd } = this.inputTarget;
    const focused = document.activeElement === this.inputTarget;
    this.cellTargets.forEach((cell, index) => {
      const character = value[index];
      cell.textContent = character ?? '';
      cell.toggleAttribute('data-filled', character !== undefined);
      cell.toggleAttribute('data-caret', focused && selectionStart === selectionEnd && index === selectionStart);
      cell.toggleAttribute('data-selected', focused && index >= selectionStart && index < selectionEnd);
    });
  }
}
