# frozen_string_literal: true

require_relative "availability_validator"

# Top-level so `validates :attr, datetime_availability: {...}` resolves via Rails' symbol lookup.
class DatetimeAvailabilityValidator < StimulusPlumbers::AvailabilityValidator
  AVAILABILITY = StimulusPlumbers::Datetimes::Availability
  CLOCK        = (0...1440).map { |minutes| StimulusPlumbers::Times.key(*minutes.divmod(60)) }.freeze

  def check_validity!
    raise ArgumentError, "min and max offer no date-time" if super.empty?
  end

  private

  # Names only moments the field offers.
  def first_error(key, availability)
    return unless availability.disabled?(key)
    return [:unavailable] if availability.empty?

    bound_error(key, availability) || day_error(key, availability)
  end

  def bound_error(key, availability)
    if availability.min && key < availability.min
      named(:too_early, availability.min, offered_times(availability, availability.min).first)
    elsif availability.max && key > availability.max
      named(:too_late, availability.max, offered_times(availability, availability.max).last)
    end
  end

  def day_error(key, availability)
    range, times = day_range(key, availability)
    return [:unavailable] unless range

    before, after = nearest(key, availability, range, times)
    return [:step_mismatch, { before: localize_time(before), after: localize_time(after) }] if before && after

    edge_error(key, availability, before, after)
  end

  # The offered times on either side of key within its range, continuing across midnight.
  def nearest(key, availability, range, times)
    before, after = around(key[11, 5], times)
    before ||= neighbour(availability, key, -1, "23:59")&.last if range.first == "00:00"
    after  ||= neighbour(availability, key, 1, "00:00")&.first if range.last == "23:59"
    [before, after]
  end

  # Only min's and max's dates have a first or last time.
  def edge_error(key, availability, before, after)
    if after && availability.min&.start_with?(key[0, 11])
      named(:too_early, key, after)
    elsif before && availability.max&.start_with?(key[0, 11])
      named(:too_late, key, before)
    else
      [:unavailable]
    end
  end

  # The range of key's daily window holding key, with its offered times; nil outside the window.
  def day_range(key, availability)
    time  = key[11, 5]
    range = day_of(availability, key)&.ranges&.find { |start, finish| time.between?(start, finish) }
    [range, offered_times(availability, key).select { |each| each.between?(*range) }] if range
  end

  def neighbour(availability, key, days, time)
    date = StimulusPlumbers::Datetimes.date_of(key) + days
    day_range("#{date.iso8601}T#{time}", availability)&.last
  end

  def around(time, times)
    [times.reverse.find { |each| each < time }, times.find { |each| each > time }]
  end

  def named(error, key, time)
    time ? [error, { count: localize("#{key[0, 11]}#{time}") }] : [:unavailable]
  end

  def offered_times(availability, key)
    day = day_of(availability, key)
    day ? CLOCK.reject { |time| day.disabled?(time) } : []
  end

  def day_of(availability, key)
    date = StimulusPlumbers::Datetimes.date_of(key)
    availability.day_availability(date) unless availability.date_availability.disabled?(date)
  end

  def parse(value)
    StimulusPlumbers::Datetimes.parse_key(value)
  end

  def localize(key)
    "#{I18n.l(StimulusPlumbers::Datetimes.date_of(key))} #{localize_time(key[11, 5])}"
  end
end
