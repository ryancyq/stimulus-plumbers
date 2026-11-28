# frozen_string_literal: true

require "test_helper"
require_relative "../../form_builder_model"

class CodeTest < ActionView::TestCase
  def setup
    @form = FormBuilderModel.new
  end

  def build_field(**opts)
    html = view.form_with(model: @form, builder: StimulusPlumbers::Form::Builder, url: "/session") do |f|
      f.field(:verification_code, as: :code, length: 6, **opts)
    end
    parse_html(html)
  end

  def test_renders_label_and_accessible_input
    doc = build_field

    assert_css doc, "label[for='sign_in_form_verification_code']"
    assert_css doc, "input[type='text'][name='sign_in_form[verification_code]']"
  end

  def test_label_is_associated_with_the_input
    doc = build_field

    assert_equal doc.at_css("label")["for"], doc.at_css("input[type='text']")["id"]
  end

  def test_hint_and_error_are_associated_with_the_input
    @form.errors.add(:verification_code, "is invalid")
    described_by = build_field(hint: "Check your email").at_css("input[type='text']")["aria-describedby"]

    assert_includes described_by, "sign_in_form_verification_code_hint"
    assert_includes described_by, "sign_in_form_verification_code_error"
  end

  def test_wires_input_formatter_for_code
    doc = build_field

    assert_css doc, "[data-controller='input-formatter'][data-input-formatter-format-value='code']"
    container = doc.at_css("[data-controller='input-formatter']")

    assert_equal '{"charset":"digits","length":6}', container["data-input-formatter-options-value"]
  end

  def test_renders_one_cell_per_code_character
    assert_equal 6, build_field.css("[data-input-formatter-target='cell']").length
  end

  def test_cells_container_has_a_valid_class_attribute
    container = build_field.at_css("[data-input-formatter-target='cell']").parent

    refute container.key?("classes")
  end

  def test_input_has_otp_defaults
    input = build_field.at_css("input[type='text']")

    assert_equal "one-time-code", input["autocomplete"]
    assert_equal "numeric", input["inputmode"]
    assert_equal "6", input["maxlength"]
  end

  def test_input_wires_format_and_caret_actions
    input = build_field.at_css("input[type='text']")

    assert_includes input["data-action"], "input->input-formatter#onInput"
    assert_includes input["data-action"], "beforeinput->input-formatter#onBeforeinput"
    assert_includes input["data-action"], "focus->input-formatter#onFocus"
    assert_includes input["data-action"], "blur->input-formatter#onBlur"
  end

  def test_input_reformats_on_form_reset
    assert_includes build_field.at_css("input[type='text']")["data-action"], "form:reset->input-formatter#onFormReset"
  end

  def test_groups_are_passed_to_the_controller
    assert_css build_field(groups: [3, 3]), "[data-input-formatter-groups-value='[3,3]']"
  end

  def separators_in(doc)
    cells = doc.css("[data-input-formatter-target='cell']")
    cells[0].parent.children.reject { |node| node["data-input-formatter-target"] == "cell" }
  end

  def test_code_renders_no_separators_by_default
    assert_empty separators_in(build_field(groups: [3, 3]))
  end

  def test_opting_into_a_separator_marks_the_group_breaks
    doc = build_field(groups: [3, 3], separator: "-")
    separator = separators_in(doc).first

    assert_equal 6, doc.css("[data-input-formatter-target='cell']").length
    assert_equal "-", separator.text
    assert_equal "true", separator["aria-hidden"]
  end

  # Rendered separators own the group breaks; leaving groups on the controller would
  # stamp data-group-end and add the themed gap on top of the separator.
  def test_separator_suppresses_the_controller_side_grouping
    doc = build_field(groups: [3, 3], separator: "-")

    assert_nil doc.at_css("[data-controller='input-formatter']")["data-input-formatter-groups-value"]
  end

  def test_alphanumeric_code_does_not_force_numeric_inputmode
    assert_nil build_field(charset: :alphanumeric).at_css("input[type='text']")["inputmode"]
  end

  def test_forwards_custom_input_attributes
    input = build_field(autocomplete: "off", inputmode: "text", data: { controller: "validator" }).at_css("input[type='text']")

    assert_equal "off", input["autocomplete"]
    assert_equal "text", input["inputmode"]
    assert_includes input["data-controller"], "validator"
  end

  def test_renders_error_state
    @form.errors.add(:verification_code, "is invalid")
    doc = build_field

    assert_css doc, "p[role='alert']"
    assert_equal "true", doc.at_css("input[type='text']")["aria-invalid"]
  end

  def test_rejects_groups_that_do_not_match_length
    assert_raises(ArgumentError, "groups must add up to length") { build_field(groups: [4, 4]) }
  end

  def test_rejects_floating_labels
    assert_raises(ArgumentError, "floating labels are not supported for code fields") { build_field(floating: :outlined) }
  end
end
