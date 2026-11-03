# frozen_string_literal: true

module StimulusPlumbers
  module Times
    class Availability
      OPTIONS = %i[min max step].freeze
      STEPS   = [1, 2, 3, 4, 5, 6, 10, 12, 15, 20, 30, 60].freeze

      attr_reader :min, :max, :step, :ranges

      def initialize(min: nil, max: nil, step: 1)
        @min = min && parse_key!(min, :min)
        @max = max && parse_key!(max, :max)
        raise ArgumentError, "step must be one of #{STEPS.join(", ")}" unless STEPS.include?(step)

        @step   = step
        @ranges = window_ranges
      end

      def disabled?(key)
        outside_window?(key) || !on_step?(minutes_of(key))
      end

      def outside_window?(key)
        ranges.none? { |start, finish| key.between?(start, finish) }
      end

      def wraps?
        min && max && min > max
      end

      def hour_disabled?(hour)
        (0..59).all? { |minute| disabled?(Times.key(hour, minute)) }
      end

      def empty?
        HOURS.all? { |hour| hour_disabled?(hour) }
      end

      # The minutes of each hour on the step, counted from min.
      def minutes
        (offset...60).step(step).to_a
      end

      def last
        finish = minutes_of(max || "23:59")
        key_at(finish - ((finish - offset) % step))
      end

      # The times on the step before and after an off-step key; nil when outside the window.
      def nearest(key)
        start = minutes_of(key) - ((minutes_of(key) - offset) % step)
        [start, start + step].map { |minutes| key_in_window(minutes) }
      end

      def trim(from: nil, to: nil)
        trimmed = ranges.map { |start, finish| [[start, from].compact.max, [finish, to].compact.min] }
        dup.tap { |copy| copy.ranges = trimmed.select { |start, finish| start <= finish } }
      end

      protected

      attr_writer :ranges

      private

      def window_ranges
        start  = min || "00:00"
        finish = max || "23:59"
        wraps? ? [["00:00", finish], [start, "23:59"]] : [[start, finish]]
      end

      def offset
        min ? minutes_of(min) % step : 0
      end

      def on_step?(minutes)
        ((minutes - offset) % step).zero?
      end

      def minutes_of(key)
        (key[0, 2].to_i * 60) + key[3, 2].to_i
      end

      # Only a window that wraps continues past midnight.
      def key_in_window(minutes)
        return if minutes >= 1440 && !wraps?

        key = key_at(minutes)
        key unless outside_window?(key)
      end

      def key_at(minutes)
        Times.key(*(minutes % 1440).divmod(60))
      end

      def parse_key!(value, name)
        Times.parse_key(value) || raise(ArgumentError, "#{name} must be a time or time key")
      end
    end
  end
end
