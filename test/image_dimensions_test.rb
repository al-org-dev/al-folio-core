# frozen_string_literal: true

require_relative "test_helper"
require "liquid"

class ImageDimensionsTest < Minitest::Test
  ABOUT = ROOT.join("_layouts/about.liquid").read
  FIGURE = ROOT.join("_includes/figure.liquid").read
  PROFILES = ROOT.join("_layouts/profiles.liquid").read

  module StubUrlFilters
    def relative_url(input)
      input
    end
  end

  def test_about_layout_forwards_profile_image_dimensions
    assert_includes ABOUT, "if page.profile.image_width and page.profile.image_height"
    assert_includes ABOUT, "assign profile_image_width = page.profile.image_width"
    assert_includes ABOUT, "height=profile_image_height"
    assert_includes ABOUT, "loading=\"eager\""
    assert_includes ABOUT, "fetchpriority=high"
  end

  def test_profiles_layout_forwards_profile_image_dimensions
    assert_includes PROFILES, "if profile.image_width and profile.image_height"
    assert_includes PROFILES, "assign profile_image_width = profile.image_width"
    assert_includes PROFILES, "width=profile_image_width"
    assert_includes PROFILES, "height=profile_image_height"
  end

  def test_figure_emits_numeric_dimensions_when_provided
    output = render_figure("width" => 800, "height" => 600)

    assert_includes output, 'width="800"'
    assert_includes output, 'height="600"'
  end

  def test_figure_emits_fetchpriority_when_provided
    output = render_figure("fetchpriority" => "high")

    assert_includes output, 'fetchpriority="high"'
  end

  def test_figure_preserves_responsive_defaults_without_dimensions
    output = render_figure

    assert_includes output, 'width="100%"'
    assert_includes output, 'height="auto"'
    refute_includes output, "fetchpriority="
  end

  private

  def render_figure(dimensions = {})
    include_params = { "path" => "assets/img/example.png" }.merge(dimensions)
    Liquid::Template.parse(FIGURE).render({ "include" => include_params }, filters: [StubUrlFilters])
  end
end
