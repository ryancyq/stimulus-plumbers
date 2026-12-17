# frozen_string_literal: true

module StimulusPlumbers
  module Components
    class Calendar
      class Turbo
        # One period's grid; subclasses supply rows of dates, the heading, and the step.
        class Grid < Plumber::Base
          attr_reader :configuration, :url_builder

          def initialize(template, configuration, url_builder)
            super(template)
            @configuration = configuration
            @url_builder   = url_builder
          end

          def render
            template.content_tag(:table, **grid_attrs) do
              template.safe_join([render_head, template.content_tag(:tbody) { render_rows }].compact)
            end
          end

          # Selected, then today, then the displayed date, then the first enabled cell.
          def focus_date
            enabled = rows.flatten.select { |date| navigable?(date) && !disabled?(date) }
            candidates.find { |date| enabled.include?(date) } || enabled.first
          end

          def heading_id
            configuration.heading_id
          end

          def zoom_out
          end

          # The adjacent period, or nil outside 0001–9999.
          def neighbour(direction)
            date = step(direction)
            date if (1..9999).cover?(date.year)
          end

          private

          def candidates
            [configuration.selected, configuration.today, configuration.displayed].compact.map { |date| cell(date) }
          end

          def grid_attrs
            merge_html_options(
              theme.resolve(:calendar_grid),
              {
                role: "grid",
                aria: { labelledby: heading_id },
                data: {
                  "#{STIMULUS_CONTROLLER}-target" => "grid",
                  action:                           "keydown->#{STIMULUS_CONTROLLER}#onKeydown",
                  displayed:                        configuration.displayed.iso8601,
                  view:                             view_name
                }
              }
            )
          end

          def render_head
          end

          def render_rows
            focus = focus_date
            template.safe_join(
              rows.map do |row|
                template.content_tag(:tr) { template.safe_join(row.map { |date| render_cell(date, focus) }) }
              end
            )
          end

          def render_cell(date, focus)
            theme_attrs = theme.resolve(:calendar_cell)
            return template.content_tag(:td, nil, **theme_attrs) unless navigable?(date)

            template.content_tag(:td, **merge_html_options(theme_attrs, cell_attrs(date))) do
              render_control(date, date == focus ? 0 : -1)
            end
          end

          def cell_attrs(_date)
            { role: "gridcell" }
          end

          def control_attrs(date, tabindex)
            merge_html_options(
              theme.resolve(:calendar_date),
              { tabindex: tabindex, aria: state_aria(date), data: control_data(date) }
            )
          end

          def state_aria(date)
            { label: label(date), current: current?(date) ? "date" : nil, disabled: disabled?(date) ? "true" : nil }
              .compact
          end

          def control_data(date)
            { "#{STIMULUS_CONTROLLER}-target" => target, date: date.iso8601, outside: outside?(date) ? "true" : nil }
              .merge(view: control_view).compact
          end

          # The view a cell's link opens.
          def control_view
          end

          def period_url(date)
            (@period_urls ||= {}).fetch(date) { |key| @period_urls[key] = url_builder.call(key, control_view) }
          end

          # Links to the period; a disabled one, or one without a URL, has no href.
          def period_control(text, date, tabindex)
            return template.content_tag(:a, text, role: "link", **control_attrs(date, tabindex)) if disabled?(date)

            template.link_to(text, period_url(date), **control_attrs(date, tabindex))
          end

          def current?(date)
            cell(configuration.today) == date
          end

          def navigable?(date)
            (1..9999).cover?(date.year)
          end

          def outside?(_date)
            false
          end

          def cell(date)
            date
          end
        end
      end
    end
  end
end
