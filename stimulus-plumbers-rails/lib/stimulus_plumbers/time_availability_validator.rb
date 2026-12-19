# frozen_string_literal: true

require_relative "availability_validator"

# Top-level so `validates :attr, time_availability: {...}` resolves via Rails' symbol lookup.
class TimeAvailabilityValidator < StimulusPlumbers::AvailabilityValidator
  AVAILABILITY = StimulusPlumbers::Times::Availability

  private

  # Names only times the field offers.
  def first_error(key, availability)
    return unless availability.disabled?(key)

    before, after = availability.nearest(key)
    return window_error(key, availability) if availability.outside_window?(key) || after.nil?

    [:step_mismatch, { before: localize_time(before), after: localize_time(after) }]
  end

  def window_error(key, availability)
    last = localize_time(availability.last)
    if availability.wraps?
      [:outside_window, { min: localize_time(availability.min), max: last }]
    elsif availability.min && key < availability.min
      [:too_early, { count: localize_time(availability.min) }]
    else
      [:too_late, { count: last }]
    end
  end

  def parse(value)
    StimulusPlumbers::Times.parse_key(value)
  end
end
