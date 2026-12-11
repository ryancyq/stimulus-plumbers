# frozen_string_literal: true

require "test_helper"
require_relative "../../form_builder_model"

class DatetimeTest < ActionView::TestCase
  def setup
    @form = FormBuilderModel.new
  end

  def build_native_date(**opts)
    html = view.form_with(model: @form, builder: StimulusPlumbers::Form::Builder, url: "/session") do |f|
      f.date_field(:birthday, **opts)
    end
    parse_html(html)
  end

  def build_native_time(**opts)
    html = view.form_with(model: @form, builder: StimulusPlumbers::Form::Builder, url: "/session") do |f|
      f.time_field(:meeting_time, **opts)
    end
    parse_html(html)
  end

  def build_date_combobox(**opts)
    html = view.form_with(model: @form, builder: StimulusPlumbers::Form::Builder, url: "/session") do |f|
      f.field(:birthday, as: :date, **opts)
    end
    parse_html(html)
  end

  def build_time_combobox(**opts)
    html = view.form_with(model: @form, builder: StimulusPlumbers::Form::Builder, url: "/session") do |f|
      f.field(:meeting_time, as: :time, **opts)
    end
    parse_html(html)
  end

  def build_datetime_combobox(**opts)
    html = view.form_with(model: @form, builder: StimulusPlumbers::Form::Builder, url: "/session") do |f|
      f.field(:appointment, as: :datetime, **opts)
    end
    parse_html(html)
  end

  def test_date_native_renders_date_input
    assert_css build_native_date, "input[type='date']"
  end

  def test_date_native_does_not_render_combobox_trigger
    assert_no_css build_native_date, "input[role='combobox']"
  end

  def test_date_renders_label
    assert_css build_date_combobox, "label[for='sign_in_form_birthday']"
  end

  def test_date_label_has_id
    assert_css build_date_combobox, "label[id='sign_in_form_birthday_label']"
  end

  def test_date_dialog_has_aria_labelledby_referencing_label
    assert_css build_date_combobox, "[role='dialog'][aria-labelledby='sign_in_form_birthday_label']"
  end

  def test_date_renders_combobox_trigger
    assert_css build_date_combobox, "input[role='combobox']"
  end

  def test_date_renders_hidden_value_input
    assert_css build_date_combobox, "input[hidden][readonly][name='sign_in_form[birthday]']"
  end

  def test_date_renders_calendar_popover
    assert_css build_date_combobox, "[role='dialog']"
  end

  def test_date_combobox_has_input_formatter_format_value
    assert_css build_date_combobox, "[data-input-formatter-format-value='date']"
  end

  def test_date_renders_custom_label_text
    assert_includes build_date_combobox(label: "Date of Birth").text, "Date of Birth"
  end

  def test_date_renders_details_hint
    assert_css build_date_combobox(hint: "Select your birthday"), "#sign_in_form_birthday_hint"
  end

  def test_date_renders_error_message
    @form.errors.add(:birthday, "is invalid")

    assert_css build_date_combobox, "p[role='alert']"
    assert_includes build_date_combobox.text, "is invalid"
  end

  def test_date_pre_populates_hidden_input_from_model_value
    @form.define_singleton_method(:birthday) { "2000-06-15" }

    assert_equal "2000-06-15",
                 build_date_combobox.at_css("input[hidden][readonly][name='sign_in_form[birthday]']")["value"]
  end

  def test_date_fills_the_input_from_model_value
    @form.define_singleton_method(:birthday) { "2000-06-15" }

    assert_equal "2000-06-15", build_date_combobox.at_css("input[role='combobox']")["value"]
  end

  def test_date_renders_error_message_with_error_override
    assert_includes build_date_combobox(error: "Invalid date").text, "Invalid date"
  end

  def test_date_input_is_labelled_and_described_by_the_field
    @form.errors.add(:birthday, "is invalid")
    input = build_date_combobox(hint: "Select your birthday").at_css("input[role='combobox']")

    assert_equal "sign_in_form_birthday", input["id"]
    assert_equal "sign_in_form_birthday_label", input["aria-labelledby"]
    assert_equal "sign_in_form_birthday_hint sign_in_form_birthday_error", input["aria-describedby"]
    assert_equal "true", input["aria-invalid"]
  end

  def test_date_forwards_format_and_min
    doc = build_date_combobox(format: { month: "long" }, min: "2026-09-03")

    container = doc.at_css("[data-controller~='combobox-date']")

    assert_equal({ "locale" => "en", "month" => "long" }, JSON.parse(container["data-input-formatter-options-value"]))
    assert_css doc, "[data-controller='calendar'][data-calendar-min-value='2026-09-03']"
  end

  def test_date_resolves_proc_and_symbol_options_against_the_object
    @form.weekday = 6
    @form.define_singleton_method(:latest_birthday) { Date.new(2026, 9, 30) }
    calendar = build_date_combobox(
      min:               -> { Date.new(2026, 9, 1) },
      max:               :latest_birthday,
      disabled_weekdays: ->(form) { [form.weekday] }
    ).at_css("[data-controller='calendar']")

    assert_equal "2026-09-01", calendar["data-calendar-min-value"]
    assert_equal "2026-09-30", calendar["data-calendar-max-value"]
    assert_equal "[6]", calendar["data-calendar-disabled-weekdays-value"]
  end

  def test_time_resolves_proc_and_symbol_options_against_the_object
    @form.define_singleton_method(:opening) { "09:00" }
    container = build_time_combobox(min: :opening, max: -> { "17:00" }, step: ->(_form) { 15 })
                .at_css("[data-controller~='combobox-time']")

    assert_equal "09:00", container["data-combobox-time-min-value"]
    assert_equal "17:00", container["data-combobox-time-max-value"]
    assert_equal "15", container["data-combobox-time-step-value"]
  end

  def test_datetime_renders_a_labelled_combobox_submitting_the_attribute
    @form.appointment = "2026-11-03T22:00"
    doc = build_datetime_combobox(label: "Appointment")

    assert_css doc,
               "[data-controller~='combobox-datetime'] input[role='combobox'][aria-labelledby='sign_in_form_appointment_label']"
    assert_css doc, "input[hidden][readonly][name='sign_in_form[appointment]'][value='2026-11-03T22:00']"
  end

  def test_datetime_resolves_proc_options_against_the_object
    container = build_datetime_combobox(min: -> { "2026-11-03T22:00" }, time: { step: 15 })
                .at_css("[data-controller~='combobox-datetime']")

    assert_equal "2026-11-03T22:00", container["data-combobox-datetime-min-value"]
    assert_equal "15", container["data-combobox-datetime-step-value"]
  end

  def test_datetime_gives_the_controller_its_date_rules
    container = build_datetime_combobox(disabled_weekdays: [0, 6]).at_css("[data-controller~='combobox-datetime']")

    assert_equal "[0,6]", container["data-combobox-datetime-disabled-weekdays-value"]
    assert_nil container["data-combobox-datetime-disabled-dates-value"]
  end

  def test_datetime_points_the_controller_at_its_calendar
    container = build_datetime_combobox.at_css("[data-controller~='combobox-datetime']")

    assert_equal "#sign_in_form_appointment_calendar", container["data-combobox-datetime-calendar-outlet"]
  end

  def test_datetime_disables_the_date_proc_options_leave_no_time_on
    doc = build_datetime_combobox(
      min: -> { "2026-11-03T10:00" }, max: "2026-11-03T11:00", time: { min: "12:00", max: "17:00" }
    )

    assert_equal '["2026-11-03"]', doc.at_css("[data-controller~='calendar']")["data-calendar-disabled-dates-value"]
  end

  def test_time_native_renders_time_input
    assert_css build_native_time, "input[type='time']"
  end

  def test_time_native_does_not_render_combobox_trigger
    assert_no_css build_native_time, "input[role='combobox']"
  end

  def test_time_renders_label
    assert_css build_time_combobox, "label[for='sign_in_form_meeting_time']"
  end

  def test_time_label_has_id
    assert_css build_time_combobox, "label[id='sign_in_form_meeting_time_label']"
  end

  def test_time_dialog_has_aria_labelledby_referencing_label
    assert_css build_time_combobox, "[role='dialog'][aria-labelledby='sign_in_form_meeting_time_label']"
  end

  def test_time_renders_combobox_trigger
    assert_css build_time_combobox, "input[role='combobox']"
  end

  def test_time_renders_hidden_value_input
    assert_css build_time_combobox, "input[hidden][readonly][name='sign_in_form[meeting_time]']"
  end

  def test_time_renders_dialog_popover
    assert_css build_time_combobox, "[role='dialog']"
  end

  def test_time_combobox_has_input_formatter_format_value
    assert_css build_time_combobox, "[data-input-formatter-format-value='time']"
  end

  def test_time_renders_custom_label_text
    assert_includes build_time_combobox(label: "Meeting time").text, "Meeting time"
  end

  def test_time_renders_details_hint
    assert_css build_time_combobox(hint: "Use 24-hour format"), "#sign_in_form_meeting_time_hint"
  end

  def test_time_renders_error_message
    @form.errors.add(:meeting_time, "is invalid")

    assert_css build_time_combobox, "p[role='alert']"
    assert_includes build_time_combobox.text, "is invalid"
  end

  def test_time_pre_selects_columns_from_model_value
    @form.define_singleton_method(:meeting_time) { "14:30" }

    assert_css build_time_combobox, "ul[aria-label='Hour']   li[data-value='2'][aria-selected='true']"
    assert_css build_time_combobox, "ul[aria-label='Minute'] li[data-value='30'][aria-selected='true']"
    assert_css build_time_combobox, "ul[aria-label='AM/PM'] li[data-value='PM'][aria-selected='true']"
  end

  def test_time_format_h23_renders_two_columns
    doc = build_time_combobox(format: { hourCycle: "h23" })

    assert_equal 2, doc.css("ul[role='listbox']").length
    assert_no_css doc, "ul[aria-label='AM/PM']"
  end

  def test_time_step_15_reduces_minute_options
    doc = build_time_combobox(step: 15)

    assert_equal 4, doc.css("ul[aria-label='Minute'] li").length
  end

  def test_time_renders_error_message_with_error_override
    assert_includes build_time_combobox(error: "Invalid time").text, "Invalid time"
  end
end
