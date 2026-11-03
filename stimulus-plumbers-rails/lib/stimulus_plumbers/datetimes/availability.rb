# frozen_string_literal: true

module StimulusPlumbers
  module Datetimes
    class Availability
      DATE_OPTIONS = (Dates::Availability::OPTIONS - %i[min max]).freeze
      OPTIONS      = [:min, :max, *DATE_OPTIONS, :time].freeze

      attr_reader :min, :max, :dates, :time

      def initialize(min: nil, max: nil, time: {}, **dates)
        @min = min && parse_key!(min, :min)
        @max = max && parse_key!(max, :max)
        @dates = Dates::Availability.new(**dates)
        @time  = parse_time!(time)
      end

      # A min after max, or one leaving no time in the daily window, offers no date-time.
      def empty?
        return false unless min && max

        min > max || no_time_between?
      end

      def disabled?(key)
        (min && key < min) || (max && key > max) || dates.disabled?(Datetimes.date_of(key)) || time.disabled?(key[11, 5])
      end

      def day_availability(date)
        prefix = "#{date.iso8601}T"
        time.trim(from: (min[11, 5] if min&.start_with?(prefix)), to: (max[11, 5] if max&.start_with?(prefix)))
      end

      # A min after max gives the calendar min's date, disabled, rather than a reversed range.
      def date_availability
        first = min && Datetimes.date_of(min)
        last  = max && Datetimes.date_of(max)
        return calendar_dates(first, first, [first]) if first && last && first > last

        calendar_dates(first, last, [first, last].compact.uniq.select { |date| no_time_on?(date) })
      end

      private

      def calendar_dates(first, last, empty)
        rules = DATE_OPTIONS.to_h { |name| [name, dates.public_send(name)] }
        Dates::Availability.new(min: first, max: last, **rules.merge(disabled_dates: dates.disabled_dates | empty))
      end

      def no_time_between?
        first = Datetimes.date_of(min)
        last  = Datetimes.date_of(max)
        last - first <= 1 && [first, last].all? { |date| no_time_on?(date) }
      end

      def no_time_on?(date)
        day_availability(date).empty?
      end

      def parse_key!(value, name)
        Datetimes.parse_key(value) || raise(ArgumentError, "#{name} must be a time or date-time key")
      end

      def parse_time!(options)
        Times::Availability.new(**options)
      rescue ArgumentError => e
        raise ArgumentError, "time.#{e.message}"
      end
    end
  end
end
