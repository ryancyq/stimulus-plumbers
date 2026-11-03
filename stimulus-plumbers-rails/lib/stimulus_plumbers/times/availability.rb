# frozen_string_literal: true

module StimulusPlumbers
  module Times
    class Availability
      OPTIONS = %i[min max step].freeze
      STEPS   = [1, 2, 3, 4, 5, 6, 10, 12, 15, 20, 30, 60].freeze

      attr_reader :min, :max, :step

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

      def hour_disabled?(hour)
        (0..59).all? { |minute| disabled?(Times.key(hour, minute)) }
      end

      # The minutes of each hour on the step, counted from min.
      def minutes
        (offset...60).step(step).to_a
      end

      private

      def outside_window?(key)
        @ranges.none? { |start, finish| key.between?(start, finish) }
      end

      def wraps?
        min && max && min > max
      end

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

      def parse_key!(value, name)
        Times.parse_key(value) || raise(ArgumentError, "#{name} must be a time or time key")
      end
    end
  end
end
