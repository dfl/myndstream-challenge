class Ahoy::Event < ApplicationRecord
  include Ahoy::QueryMethods

  self.table_name = "ahoy_events"

  belongs_to :user
  belongs_to :song

  serialize :properties, coder: JSON
end
