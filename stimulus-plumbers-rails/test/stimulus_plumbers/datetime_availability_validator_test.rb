# frozen_string_literal: true

require "test_helper"

class DatetimeAvailabilityValidatorTest < ActiveSupport::TestCase
  class Booking
    include ActiveModel::Validations

    class << self
      def model_name
        ActiveModel::Name.new(self, nil, "Booking")
      end
    end

    attr_accessor :at, :opening

    def initialize(at, opening: nil)
      @at      = at
      @opening = opening
    end
  end

  SLOTS = {
    min: "2026-11-03T09:00", max: "2026-12-31T17:00", disabled_weekdays: [0],
    time: { min: "09:00", max: "22:00", step: 15 }
  }.freeze

  def booking_class(**options)
    Class.new(Booking) { validates :at, datetime_availability: options }
  end

  def booking_class_with(&availability)
    Class.new(Booking) do
      validates :at, datetime_availability: :availability
      define_method(:availability, &availability)
    end
  end

  def errors_for(value, klass: booking_class(**SLOTS), **attributes)
    booking = klass.new(value, **attributes)
    booking.validate
    booking.errors[:at]
  end

  def test_an_available_moment_passes
    assert_empty errors_for("2026-11-03T21:15")
    assert_empty errors_for(Time.utc(2026, 12, 31, 17, 0))
  end

  def test_a_moment_outside_min_and_max_names_the_bound
    assert_equal ["must be 2026-11-03 9:00 AM or later"], errors_for("2026-11-03T08:45")
    assert_equal ["must be 2026-12-31 5:00 PM or earlier"], errors_for("2026-12-31T17:15")
  end

  def test_a_moment_is_named_in_the_datetime_format
    I18n.backend.translations(do_init: true)
    I18n.backend.store_translations(:en, stimulus_plumbers: { availability: { datetime_format: "%<time>s on %<date>s" } })

    assert_equal ["must be 9:00 AM on 2026-11-03 or later"], errors_for("2026-11-03T08:45")
  ensure
    I18n.backend.reload!
  end

  def test_bounds_name_the_nearest_offered_moment
    off_step = booking_class(min: "2026-11-04T09:07", max: "2026-11-04T16:50", time: { step: 15 })
    outside  = booking_class(min: "2026-11-04T06:00", time: { min: "09:00", max: "17:00" })

    assert_equal ["must be 2026-11-04 9:15 AM or later"], errors_for("2026-11-04T09:10", klass: off_step)
    assert_equal ["must be 2026-11-04 4:45 PM or earlier"], errors_for("2026-11-04T16:47", klass: off_step)
    assert_equal ["must be 2026-11-04 9:00 AM or later"], errors_for("2026-11-04T05:00", klass: outside)
  end

  def test_a_bound_date_with_no_time_left_names_the_nearest_date_offering_one
    window  = { min: "22:10", max: "02:00", step: 15 }
    skipped = booking_class(min: "2026-11-04T23:58", disabled_dates: ["2026-11-05"], time: window)
    max     = booking_class(max: "2026-11-05T00:05", disabled_dates: ["2026-11-04"], time: window)
    closed  = booking_class(min: "2026-11-04T23:58", disabled_years: [2026, 2027], time: window)

    assert_equal ["must be 2026-11-06 12:10 AM or later"], errors_for("2026-11-04T22:30", klass: skipped)
    assert_equal ["must be 2026-11-03 11:55 PM or earlier"], errors_for("2026-11-04T23:58", klass: max)
    assert_equal ["is not available"], errors_for("2026-11-04T22:30", klass: closed)
  end

  def test_off_the_step_names_the_nearest_times_when_both_exist
    full_day = booking_class(time: { step: 15 })
    wrapped  = booking_class(time: { min: "22:10", max: "02:00", step: 15 })
    hourly   = booking_class(time: { min: "09:00", max: "16:59", step: 60 })

    assert_equal ["must be 10:15 AM or 10:30 AM"], errors_for("2026-11-04T10:20")
    assert_equal ["must be 11:45 PM or 12:00 AM"], errors_for("2026-11-04T23:50", klass: full_day)
    assert_equal ["must be 11:55 PM or 12:10 AM"], errors_for("2026-11-05T00:05", klass: wrapped)
    assert_equal ["is not available"], errors_for("2026-11-04T16:30", klass: hourly)
  end

  def test_a_disabled_date_is_unavailable
    assert_equal ["is not available"], errors_for("2026-11-08T10:00")
  end

  def test_a_moment_outside_the_daily_window_is_unavailable
    assert_equal ["is not available"], errors_for("2026-11-04T08:00")
    assert_equal ["is not available"], errors_for("2026-11-04T22:05")
  end

  def test_a_wrapped_daily_window_judges_each_date_by_its_own_clock
    klass = booking_class(disabled_weekdays: [0], time: { min: "22:00", max: "02:00" })

    assert_empty errors_for("2026-11-07T01:00", klass: klass)
    assert_equal ["is not available"], errors_for("2026-11-07T03:00", klass: klass)
    assert_equal ["is not available"], errors_for("2026-11-08T01:00", klass: klass)
    assert_empty errors_for("2026-11-09T01:00", klass: klass)
  end

  def test_a_blank_value_passes
    assert_empty errors_for(nil)
    assert_empty errors_for("")
  end

  def test_a_value_that_is_not_a_date_time_key_is_invalid
    assert_equal ["is invalid"], errors_for("2026-11-04T10:00:00")
    assert_equal ["is invalid"], errors_for("2026-11-04")
  end

  def test_a_value_that_failed_to_cast_is_invalid
    klass = Class.new(booking_class(**SLOTS)) { define_method(:at_before_type_cast) { "2026-02-30T10:00" } }

    assert_equal ["is invalid"], errors_for(nil, klass: klass)
  end

  def test_a_time_is_read_by_its_own_clock
    Time.use_zone("Asia/Singapore") do
      assert_empty errors_for(Time.zone.local(2026, 11, 4, 10, 0))
      assert_equal ["is not available"], errors_for(Time.utc(2026, 11, 4, 2, 0))
    end
  end

  def test_a_named_method_gives_each_record_its_options
    klass = booking_class_with { { min: opening } }

    assert_equal ["must be 2026-11-04 10:00 AM or later"],
                 errors_for("2026-11-04T09:00", klass: klass, opening: "2026-11-04T10:00")
  end

  def test_named_options_that_leave_no_time_leave_every_moment_unavailable
    klass = booking_class_with { { min: opening, max: "2026-11-04T11:00", time: { min: "12:00", max: "17:00" } } }

    assert_equal ["is not available"], errors_for("2026-11-04T12:00", klass: klass, opening: "2026-11-04T10:00")
  end

  def test_the_step_counts_from_the_daily_window_min
    klass = booking_class(time: { min: "09:10", max: "17:00", step: 15 })

    assert_empty errors_for("2026-11-04T09:25", klass: klass)
    assert_equal ["must be 9:25 AM or 9:40 AM"], errors_for("2026-11-04T09:30", klass: klass)
  end

  def test_unusable_static_options_raise_when_declared
    assert_raises(ArgumentError) { booking_class(time: { step: 45 }) }
  end

  def test_static_options_that_offer_nothing_raise_when_declared
    assert_raises(ArgumentError) { booking_class(min: "2026-12-31T17:00", max: "2026-11-03T09:00") }
    assert_raises(ArgumentError) { booking_class(min: "2026-11-04T10:00", max: "2026-11-04T11:00", time: { min: "12:00" }) }
  end
end
