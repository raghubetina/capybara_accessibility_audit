module CapybaraAccessibilityAudit
  module AuditSystemTestExtensions
    extend ActiveSupport::Concern

    # Audit wrappers are defined on a MethodWrappers instance that's prepended
    # to the test case class, rather than directly on the class itself. If they
    # were defined directly on the class, any library that later re-defines the
    # same methods on the class (for example, turbo-rails re-defines #visit and
    # the #click_* methods on ActionDispatch::SystemTestCase after this Engine
    # loads) would overwrite them and silently disable auditing. A prepended
    # module precedes the class's own methods in the ancestor chain, so both
    # definitions run regardless of load order.
    class MethodWrappers < Module
    end

    MODAL_METHODS =
      if defined?(Capybara::Session::MODAL_METHODS)
        Capybara::Session::MODAL_METHODS
      else
        %i[accept_alert accept_confirm accept_prompt dismiss_confirm dismiss_prompt]
      end

    included do
      class_attribute :accessibility_audit_after_methods, default: Set.new
      class_attribute :accessibility_audit_enabled, default: true
      class_attribute :accessibility_audit_options, default: ActiveSupport::OrderedOptions.new
      class_attribute :accessibility_audit_reporter, default: :raise

      attr_accessor :accessibility_audit_auditor

      MODAL_METHODS.each do |method|
        accessibility_audit_method_wrappers.define_method method do |*arguments, **options, &block|
          result = super(*arguments, **options) { skip_accessibility_audits(&block) }
          result.tap { Adapter.new(self).audit!(method) }
        end
      end
    end

    class_methods do
      def inherited(descendant)
        super

        descendant.accessibility_audit_options = accessibility_audit_options.deep_dup
        descendant.accessibility_audit_after_methods = accessibility_audit_after_methods.dup
      end

      def accessibility_audit_after(*methods)
        (methods.flatten.to_set - accessibility_audit_after_methods).each do |method|
          accessibility_audit_method_wrappers.define_method method do |*arguments, **options, &block|
            super(*arguments, **options, &block).tap { Adapter.new(self).audit!(method) }
          end

          accessibility_audit_after_methods << method
        end
      end

      def skip_accessibility_audit_after(*methods)
        methods.each { |method| accessibility_audit_after_methods.delete(method) }
      end

      private

      def accessibility_audit_method_wrappers
        @accessibility_audit_method_wrappers ||= MethodWrappers.new.tap { |wrappers| prepend wrappers }
      end
    end

    delegate :accessibility_audit_after, :skip_accessibility_audit_after, to: :class

    def with_accessibility_audits(**options, &block)
      accessibility_audit_enabled = self.accessibility_audit_enabled
      self.accessibility_audit_enabled = true

      if options.present?
        with_accessibility_audit_options(**options, &block)
      else
        block.call
      end
    ensure
      self.accessibility_audit_enabled = accessibility_audit_enabled
    end

    def with_accessibility_audit_options(**options, &block)
      accessibility_audit_options = self.accessibility_audit_options
      self.accessibility_audit_options = accessibility_audit_options.merge(options)

      block.call
    ensure
      self.accessibility_audit_options = accessibility_audit_options
    end

    def skip_accessibility_audits(&block)
      accessibility_audit_enabled = self.accessibility_audit_enabled
      self.accessibility_audit_enabled = false

      block.call
    ensure
      self.accessibility_audit_enabled = accessibility_audit_enabled
    end

    def skip_accessibility_violations(value, &block)
      skipping = accessibility_audit_options.skipping
      accessibility_audit_options.skipping = Array(value)

      block.call
    ensure
      accessibility_audit_options.skipping = skipping
    end

    def assert_no_accessibility_violations(auditor: accessibility_audit_auditor, **options)
      options.assert_valid_keys(
        :according_to,
        :checking,
        :checking_only,
        :excluding,
        :skipping,
        :within
      )
      options.compact_blank!

      auditor.audit(**options)
    end
  end
end
