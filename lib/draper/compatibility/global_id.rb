module Draper
  module Compatibility
    # [Active Job](http://edgeguides.rubyonrails.org/active_job_basics.html) allows you to pass
    # ActiveRecord objects to background tasks directly and performs the necessary serialization
    # and deserialization. In order to do this, arguments to a background job must implement
    # [Global ID](https://github.com/rails/globalid).
    #
    # This compatibility patch implements Global ID for decorated objects by defining `.find(id)`
    # class method that uses the original one and decorates the result. It also decorates the
    # `.where(primary_key => ids)` lookup that Global ID uses, and leaves other queries alone.
    # This means you can pass decorated objects to background jobs and they will be decorated when
    # deserialized.
    module GlobalID
      extend ActiveSupport::Concern

      included do
        include ::GlobalID::Identification

        # NOTE: Ensure turbo stream names are generated based on decorated object
        delegate :to_gid_param, :to_sgid_param, to: :object
      end

      class_methods do
        def find(*args)
          object_class.find(*args).decorate
        end

        def where(*args, **conditions)
          return super unless args.empty? && conditions.keys == [primary_key] && conditions[primary_key].is_a?(Array)
          return find(conditions[primary_key]) unless object_class? && object_class.respond_to?(:where)

          Draper::CollectionDecorator.new(object_class.where(**conditions), with: (self if is_a?(Draper::Finders)))
        end

        def primary_key
          object_class? && object_class.respond_to?(:primary_key) ? object_class.primary_key : :id
        end
      end
    end
  end
end
