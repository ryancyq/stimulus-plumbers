import { availabilityErrors as dateErrors, dateKey, daysBetween, parseDateKey } from '../date';
import { availabilityErrors as timeErrors, isEmpty, parseTimeKey, timeKey, trimRanges, windowRanges } from '../time';

const KEY_PATTERN = /^(\d{4}-\d{2}-\d{2})T(\d{2}:\d{2})$/;

export function parseDateTimeKey(value) {
  const match = KEY_PATTERN.exec(value ?? '');
  const date = match && parseDateKey(match[1]);
  const time = match && parseTimeKey(match[2]);
  return date && time ? { date, time } : null;
}

export function dateTimeKey({ date, time }) {
  return `${dateKey(date)}T${timeKey(time)}`;
}

export function dayAvailability(date, availability = {}) {
  const { min, max, time = {} } = availability;
  const prefix = `${dateKey(date)}T`;
  const from = min?.startsWith(prefix) ? min.slice(11) : null;
  const to = max?.startsWith(prefix) ? max.slice(11) : null;
  return { min: time.min ?? null, step: time.step ?? 1, ranges: trimRanges(windowRanges(time), from, to) };
}

export function dateAvailability(availability = {}) {
  const { min, max, disabledDates = [], disabledWeekdays = [], disabledMonths = [], disabledYears = [] } = availability;
  const first = min?.slice(0, 10) ?? null;
  // A min after max gives the calendar min's date, disabled, rather than a reversed range.
  const reversed = first != null && max != null && first > max.slice(0, 10);
  const last = reversed ? first : (max?.slice(0, 10) ?? null);
  const empty = [first, last]
    .filter((key, index, keys) => key != null && keys.indexOf(key) === index && !disabledDates.includes(key))
    .filter((key) => reversed || noTimeOn(parseDateKey(key), availability));
  return {
    min: first,
    max: last,
    disabledDates: [...disabledDates, ...empty],
    disabledWeekdays,
    disabledMonths,
    disabledYears,
  };
}

export function availabilityErrors(availability = {}) {
  const { min, max, time = {}, ...dates } = availability;
  const errors = [];
  if (min != null && !parseDateTimeKey(min)) errors.push('min must be a date-time key');
  if (max != null && !parseDateTimeKey(max)) errors.push('max must be a date-time key');
  errors.push(...dateErrors(dates), ...timeErrors(time).map((error) => `time.${error}`));
  return errors;
}

export function availabilityWarnings(availability = {}) {
  const { min, max } = availability;
  if (min == null || max == null || availabilityErrors(availability).length) return [];
  if (min > max) return ['min is after max'];
  return noTimeBetween(availability) ? ['min and max leave no time in the daily window'] : [];
}

function noTimeBetween(availability) {
  const { min, max } = availability;
  const first = parseDateKey(min.slice(0, 10));
  const last = parseDateKey(max.slice(0, 10));
  return daysBetween(first, last) <= 1 && [first, last].every((date) => noTimeOn(date, availability));
}

function noTimeOn(date, availability) {
  return isEmpty(dayAvailability(date, availability));
}
