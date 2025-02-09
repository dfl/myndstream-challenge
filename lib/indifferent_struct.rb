require "delegate"
require "active_support/hash_with_indifferent_access"

class IndifferentStruct < SimpleDelegator
  def initialize(hash = {})
    super(hash.with_indifferent_access)
  end

  def method_missing(method_name, *args, &block)
    if __getobj__.key?(method_name)
      __getobj__[method_name]
    else
      super
    end
  end

  def respond_to_missing?(method_name, include_private = false)
    __getobj__.key?(method_name.to_s) || super
  end
end
