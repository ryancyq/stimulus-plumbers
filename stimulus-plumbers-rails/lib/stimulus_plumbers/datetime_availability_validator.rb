# frozen_string_literal: true

require_relative "availability_validator"

# Rails resolves `datetime_availability:` to this top-level class.
class DatetimeAvailabilityValidator < StimulusPlumbers::AvailabilityValidator
  AVAILABILITY = StimulusPlumbers::Datetimes::Availability
  # How far a bound's first or last moment is looked for without the other bound.
  SEARCH_DAYS  = 366
  CLOCK        = (0...1440).map { |minutes| StimulusPlumbers::Times.key(*minutes.divmod(60)) }.freeze

  private

  def validate_availability!(availability)
    raise ArgumentError, "min and max offer no date-time" if availability.empty?
  end

  # Names only moments the field offers.
  def first_error(key, availability)
    return unless availability.disabled?(key)
    return [:unavailable] if availability.empty?

    early_error(key, availability) || late_error(key, availability) || day_error(key, availability)
  end

  def early_error(key, availability)
    min = availability.min
    return unless min

    start = date_of(min)
    first = offered_moment(availability, start.upto(availability.max ? date_of(availability.max) : start + SEARCH_DAYS), :first)
    moment_error(:too_early, first) if key < (first || min)
  end

  def late_error(key, availability)
    max = availability.max
    return unless max

    start = date_of(max)
    last  = offered_moment(availability, start.downto(availability.min ? date_of(availability.min) : start - SEARCH_DAYS), :last)
    moment_error(:too_late, last) if key > (last || max)
  end

  def day_error(key, availability)
    range, times = day_range(key, availability)
    return [:unavailable] unless range

    before, after = nearest(key, availability, range, times)
    return [:unavailable] unless before && after

    [:step_mismatch, { before: localize_time(before), after: localize_time(after) }]
  end

  # The offered times on either side of key within its range, continuing across midnight.
  def nearest(key, availability, range, times)
    before, after = around(key[11, 5], times)
    before ||= neighbour(availability, key, -1, "23:59")&.last if range.first == "00:00"
    after  ||= neighbour(availability, key, 1, "00:00")&.first if range.last == "23:59"
    [before, after]
  end

  def neighbour(availability, key, days, time)
    day_range(moment_on(date_of(key) + days, time), availability)&.last
  end

  # The range of key's daily window holding key, with its offered times; nil outside the window.
  def day_range(key, availability)
    time  = key[11, 5]
    range = day_of(availability, date_of(key))&.ranges&.find { |start, finish| time.between?(start, finish) }
    [range, offered_times(availability, date_of(key)).select { |each| each.between?(*range) }] if range
  end

  # The first or last moment offered on the first of dates that offers one.
  def offered_moment(availability, dates, side)
    calendar = availability.date_availability
    date     = dates.find { |each| !calendar.disabled?(each) && offered_times(availability, each).any? }
    date && moment_on(date, offered_times(availability, date).public_send(side))
  end

  def around(time, times)
    [times.reverse.find { |each| each < time }, times.find { |each| each > time }]
  end

  def moment_error(error, moment)
    moment ? [error, { count: localize(moment) }] : [:unavailable]
  end

  def offered_times(availability, date)
    day = day_of(availability, date)
    day ? CLOCK.reject { |time| day.disabled?(time) } : []
  end

  def day_of(availability, date)
    availability.day_availability(date) unless availability.date_availability.disabled?(date)
  end

  def moment_on(date, time)
    "#{date.iso8601}T#{time}"
  end

  def date_of(key)
    StimulusPlumbers::Datetimes.date_of(key)
  end

  def parse(value)
    StimulusPlumbers::Datetimes.parse_key(value)
  end

  def localize(key)
    date = I18n.l(date_of(key))
    time = localize_time(key[11, 5])
    I18n.t("stimulus_plumbers.availability.datetime_format", date: date, time: time, default: "#{date} #{time}")
  end
end
