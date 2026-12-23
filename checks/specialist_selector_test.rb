require "minitest/autorun"
require_relative "../lib/specialist_selector"

class SpecialistSelectorTest < Minitest::Test
  def requirements
    {
      api_design: true,
      database_design: true,
      code_review: true,
      requirements_unclear: false
    }
  end

  def test_selects_only_needed_specialists
    result = SpecialistSelector.call(requirements)
    assert_equal "Software Architect", result.fetch(:coordinator).fetch(:name)
    assert_equal ["Backend Architect", "Database Optimizer", "Code Reviewer"],
                 result.fetch(:specialists).map { |role| role.fetch(:name) }
    assert result.fetch(:specialists).all? { |role| !role.fetch(:reason).empty? }
  end

  def test_unclear_requirements_select_product_manager
    result = SpecialistSelector.call(requirements.merge(requirements_unclear: true))
    assert_includes result.fetch(:specialists).map { |role| role.fetch(:name) }, "Product Manager"
  end

  def test_no_specialists_when_all_flags_are_false
    flags = requirements.transform_values { false }
    assert_empty SpecialistSelector.call(flags).fetch(:specialists)
  end

  def test_missing_or_unknown_flags_require_clarification
    assert_raises(ArgumentError) { SpecialistSelector.call(requirements.except(:code_review)) }
    assert_raises(ArgumentError) { SpecialistSelector.call(requirements.merge(code_review: nil)) }
    assert_raises(ArgumentError) { SpecialistSelector.call(requirements.merge(extra: true)) }
  end
end
