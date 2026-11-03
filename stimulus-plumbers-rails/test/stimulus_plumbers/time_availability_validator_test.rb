# frozen_string_literal: true

require "test_helper"

class TimeAvailabilityValidatorTest < ActiveSupport::TestCase
  class Shift
    include ActiveModel::Validations

    class << self
      def model_name
        ActiveModel::Name.new(self, nil, "Shift")
      end
    end

    attr_accessor :at, :opening

    def initialize(at, opening: nil)
      @at      = at
      @opening = opening
    end
  end

  OPENING = { min: "09:00", max: "17:00", step: 15 }.freeze

  def shift_class(**options)
    Class.new(Shift) { validates :at, time_availability: options }
  end

  def shift_class_with(&availability)
    Class.new(Shift) do
      validates :at, time_availability: :availability
      define_method(:availability, &availability)
    end
  end

  def errors_for(value, klass: shift_class(**OPENING), **attributes)
    shift = klass.new(value, **attributes)
    shift.validate
    shift.errors[:at]
  end

  def test_an_available_time_passes
    assert_empty errors_for("09:15")
    assert_empty errors_for(Time.utc(2000, 1, 1, 17, 0))
  end

  def test_a_time_before_min_is_too_early
    assert_equal ["must be 9:00 AM or later"], errors_for("08:45")
  end

  def test_a_time_after_max_is_too_late
    assert_equal ["must be 5:00 PM or earlier"], errors_for("17:15")
  end

  def test_too_late_names_the_last_time_on_the_step
    klass = shift_class(min: "09:00", max: "17:50", step: 15)

    assert_equal ["must be 5:45 PM or earlier"], errors_for("17:50", klass: klass)
    assert_equal ["must be 5:45 PM or earlier"], errors_for("18:00", klass: klass)
  end

  def test_the_day_ends_at_midnight
    klass = shift_class(min: "00:10", step: 15)

    assert_equal ["must be 11:55 PM or earlier"], errors_for("23:58", klass: klass)
  end

  def test_a_min_after_max_wraps_past_midnight
    klass = shift_class(min: "22:00", max: "02:00", step: 15)

    assert_empty errors_for("23:00", klass: klass)
    assert_empty errors_for("01:30", klass: klass)
    assert_equal ["must be from 10:00 PM to 2:00 AM"], errors_for("03:00", klass: klass)
    assert_equal ["must be 11:00 PM or 11:15 PM"], errors_for("23:10", klass: klass)
    assert_equal ["must be 11:45 PM or 12:00 AM"], errors_for("23:50", klass: klass)
  end

  def test_a_wrapped_window_names_the_last_time_on_the_step
    klass = shift_class(min: "22:10", max: "01:50", step: 15)

    assert_equal ["must be from 10:10 PM to 1:40 AM"], errors_for("01:45", klass: klass)
  end

  def test_a_time_off_the_step_names_the_nearest_times
    assert_equal ["must be 9:15 AM or 9:30 AM"], errors_for("09:20")
  end

  def test_the_step_counts_from_min
    klass = shift_class(min: "09:10", max: "17:00", step: 15)

    assert_empty errors_for("09:10", klass: klass)
    assert_equal ["must be 9:10 AM or 9:25 AM"], errors_for("09:15", klass: klass)
    assert_equal ["must be 4:55 PM or earlier"], errors_for("16:58", klass: klass)
  end

  def test_seconds_are_ignored
    assert_empty errors_for(Time.utc(2000, 1, 1, 9, 15, 30))
  end

  def test_a_blank_value_passes
    assert_empty errors_for(nil)
    assert_empty errors_for("")
  end

  def test_a_value_that_is_not_a_time_key_is_invalid
    assert_equal ["is invalid"], errors_for("9:15")
  end

  def test_a_value_that_failed_to_cast_is_invalid
    klass = Class.new(shift_class(**OPENING)) { define_method(:at_before_type_cast) { "25:00" } }

    assert_equal ["is invalid"], errors_for(nil, klass: klass)
  end

  def test_a_time_is_read_by_its_clock
    Time.use_zone("Asia/Singapore") do
      assert_empty errors_for(Time.utc(2000, 1, 1, 9, 30))
      assert_empty errors_for(Time.zone.local(2026, 11, 3, 9, 30))
      assert_equal ["must be 9:00 AM or later"], errors_for(Time.zone.local(2026, 11, 3, 8, 30))
    end
  end

  def test_a_named_method_gives_each_record_its_options
    klass = shift_class_with { { min: opening } }

    assert_equal ["must be 10:00 AM or later"], errors_for("09:00", klass: klass, opening: "10:00")
  end

  def test_unusable_static_options_raise_when_declared
    assert_raises(ArgumentError) { shift_class(step: 45) }
    assert_raises(ArgumentError) { shift_class(min: "9:00") }
  end
end
