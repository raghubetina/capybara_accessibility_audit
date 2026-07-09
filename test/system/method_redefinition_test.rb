require "application_system_test_case"

class MethodRedefinitionTest < ApplicationSystemTestCase
  # Simulates turbo-rails, which re-defines #visit (and the #click_* methods)
  # directly on ActionDispatch::SystemTestCase after this gem's Engine has
  # installed its audit wrappers:
  #
  #   https://github.com/hotwired/turbo-rails/blob/main/lib/turbo/system_test_helper.rb
  setup do
    ActionDispatch::SystemTestCase.class_eval <<~RUBY, __FILE__, __LINE__ + 1
      def visit(...)
        super.tap { @later_redefinition_ran = true }
      end
    RUBY
  end

  teardown do
    ActionDispatch::SystemTestCase.remove_method(:visit)
  end

  test "audits after #visit when another library later re-defines it on the class" do
    assert_rule_violation "label: Form elements must have labels" do
      visit violations_path(rules: %w[label])
    end

    assert @later_redefinition_ran, "expected the later re-definition of #visit to also run"
  end
end
