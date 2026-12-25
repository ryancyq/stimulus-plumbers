# frozen_string_literal: true

module StimulusPlumbers
  # Subclasses define AVAILABILITY, `parse`, and `first_error`.
  class AvailabilityValidator < ActiveModel::EachValidator
    def check_validity!
      if options[:with]
        validate_with!
      else
        validate_availability!(build_availability(options))
      end
    end

    def validate_each(record, attribute, value)
      return if before_type_cast(record, attribute, value).blank?

      key = parse(value)
      error, details = key ? first_error(key, availability(record)) : :invalid
      record.errors.add(attribute, error, **options.slice(:message, :strict), **details.to_h) if error
    end

    private

    # `with:` names a record method that returns the options, called on each validation.
    def availability(record)
      build_availability(options[:with] ? record.public_send(options[:with]) : options)
    end

    def build_availability(source)
      self.class::AVAILABILITY.new(**source.slice(*self.class::AVAILABILITY::OPTIONS))
    end

    def validate_with!
      raise ArgumentError, "with: must name a method" unless options[:with].is_a?(Symbol) || options[:with].is_a?(String)
      raise ArgumentError, "with: takes no inline options" if options.slice(*self.class::AVAILABILITY::OPTIONS).any?
    end

    # Subclasses raise ArgumentError when static options cannot be used together.
    def validate_availability!(_availability)
    end

    def localize_time(clock)
      hour, minute = clock.split(":").map(&:to_i)
      format = I18n.t("stimulus_plumbers.availability.time_format", default: "%H:%M")
      I18n.l(::Time.utc(2000, 1, 1, hour, minute), format: format)
    end

    # A value that failed to cast reads as nil; the value before casting tells it from a blank one.
    def before_type_cast(record, attribute, value)
      method = :"#{attribute}_before_type_cast"
      record.respond_to?(method) ? record.public_send(method) : value
    end
  end
end
