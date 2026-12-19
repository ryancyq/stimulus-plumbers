# frozen_string_literal: true

require_relative "availability_validator"

# Top-level so `validates :attr, date_availability: {...}` resolves via Rails' symbol lookup.
class DateAvailabilityValidator < StimulusPlumbers::AvailabilityValidator
  AVAILABILITY = StimulusPlumbers::Dates::Availability

  def check_validity!
    raise ArgumentError, "min is after max" if super.reversed?
  end

  private

  # A min after max offers no date, so neither bound is named.
  def first_error(key, availability)
    return unless availability.disabled?(key)
    return [:unavailable] if availability.reversed?

    bound_error(key, availability.min, availability.max) || [:unavailable]
  end

  def bound_error(key, min, max)
    if min && key < min
      [:too_early, { count: I18n.l(min) }]
    elsif max && key > max
      [:too_late, { count: I18n.l(max) }]
    end
  end

  def parse(value)
    StimulusPlumbers::Dates.parse_key(value)
  end
end
