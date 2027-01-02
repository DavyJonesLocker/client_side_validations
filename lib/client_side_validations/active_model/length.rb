# frozen_string_literal: true

module ClientSideValidations
  module ActiveModel
    module Length
      def client_side_hash(model, attribute, force = nil)
        options = self.options.dup
        hash    = options_hash(options)

        self.class::MESSAGES.each do |option, message_type|
          count = options[option]
          next unless count

          if count.respond_to?(:call)
            next unless force

            count = resolve_proc(count, model)
          end

          message = options[message_type].presence || options[:message]
          hash[:messages][option] = model.errors.generate_message(attribute, message_type, options.merge(count: count, message: message))
          hash[option] = count
        end

        copy_conditional_attributes(hash, options)

        hash
      end

      private

      def options_hash(options)
        hash = { messages: {} }
        hash[:allow_blank] = true if options[:allow_nil] || options[:allow_blank]
        hash
      end
    end
  end
end
