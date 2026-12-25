# frozen_string_literal: true

require_relative "availability_validator"

# Rails resolves `date_availability:` to this top-level class.
class DateAvailabilityValidator < StimulusPlumbers::AvailabilityValidator
  AVAILABILITY = StimulusPlumbers::Dates::Availability

  private

  def validate_availability!(availability)
    raise ArgumentError, "min is after max" if availability.reversed?
  end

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
